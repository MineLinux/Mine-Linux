# MineLinux ISO Source Stability Audit

**Audit target:** `archiso-integration`  
**Scope:** Archiso build script, profile construction, live-root overlay, SDDM/PAM handoff, package/repository setup, GitHub Actions pipeline and QEMU smoke test.  
**Audit type:** Static source review of the repository revision inspected on 2026-12-29. This is not a claim that an ISO was built or booted during this audit.

## Executive result

The ISO work has a substantially better structure than an untested hand-written image: it derives from a pinned upstream Archiso releng profile, separates the live rootfs overlay, records package/build manifests, checks the ISO checksum and El Torito catalog, and gates artifact publication on BIOS and UEFI QEMU jobs.

It is **not yet appropriate to call the ISO source fully stable or release-ready**. Several important validation gaps and maintainability hazards remain. The most important are:

1. The workflow does not run for pull requests, so a proposed ISO change can receive no CI validation before review.
2. The runtime pacman configuration is checked for a non-empty mirrorlist, but not for an active, usable server entry.
3. The build script advertises a configurable `ROOT` but embeds `/workspace/repo` in the generated local repository URL.
4. The Arch Linux container image is referenced by a mutable tag, and the archive snapshot is duplicated as a hard-coded value in two files.
5. The QEMU smoke test verifies the greeter and Mine Welcome screen only; it does not validate the networking, audio, graphics, update, or recovery claims listed in the release gates.
6. Build-time safety checks do not constrain the destructive cleanup paths derived from `ROOT`.

These are source-level findings. The full workflow and hardware behavior still need successful CI evidence.

## Findings

### ISO-01 — Pull-request CI is not configured
**Severity: High | Area: CI/release integrity**

`.github/workflows/archiso.yml` listens for pushes to `archiso-integration` and manual dispatch. There is no `pull_request` trigger. A push to a feature branch used as a PR head therefore does not run this pipeline automatically. The workflow can validate changes only after they are pushed to the target branch or manually dispatched.

**Risk:** ISO build, packaging, boot and security regressions can reach review without automated evidence attached to the PR.

**Recommended correction:** Add a `pull_request` trigger targeting `archiso-integration`, with the same relevant path filters. Ensure the workflow uses the PR merge/head SHA consistently for source download and manifests. Keep artifact publication disabled for untrusted fork PRs; validation artifacts can be retained without publishing a release artifact.

### ISO-02 — Runtime mirrorlist validation does not prove usable repositories
**Severity: High | Area: live update reliability**

`iso/build-iso.sh` verifies that the generated runtime `pacman.conf` includes `/etc/pacman.d/mirrorlist` for core, extra and multilib, and later checks only that the mirrorlist file is non-empty. It does not verify that the file contains at least one uncommented `Server = https://...` line.

**Risk:** The live system can pass image construction while pacman has no active mirror configured. In that state Mine Update and manual package operations can fail despite the repository-section checks passing.

**Recommended correction:** Before `mkarchiso`, validate at least one active, syntactically valid Server entry in the staged mirrorlist. Prefer a deterministic mirror-selection policy for the build artifact, and add a test that fails for an all-commented mirrorlist. In a disposable boot test, run a read-only repository connectivity/synchronization check without applying upgrades.

### ISO-03 — Configurable ROOT conflicts with a hard-coded local repository URL
**Severity: Medium | Area: build portability/correctness**

The script supports `ROOT=${ROOT:-/workspace}` and derives the profile, repository and output directories from it. However, the generated profile pacman configuration uses `Server = file:///workspace/repo` and later checks that same literal path.

**Risk:** Running the script with any supported non-default `ROOT` creates a local repository URL that points to the wrong location, causing package resolution to fail or making the validation misleading.

**Recommended correction:** Derive the local repository URL from the canonicalized ROOT/REPO_DIR path, or remove the public override and explicitly require `ROOT=/workspace`. Add a non-default-root test.

### ISO-04 — Destructive cleanup is not guarded
**Severity: Medium | Area: build safety**

At startup the build script recursively removes `$UPSTREAM_DIR`, `$PROFILE`, `$REPO_DIR`, `$OUT_DIR` and `$WORK_DIR`, all derived from `ROOT`. There is no check that ROOT is a dedicated build directory or that these resolved paths are safe descendants of it.

**Risk:** A malformed or unsafe ROOT override can delete unintended directories. The current CI uses a disposable workspace, but the script is also documented as a build entry point.

**Recommended correction:** Require an absolute, non-root, dedicated build directory; canonicalize it; reject empty paths, `/`, the repository checkout, and paths that overlap source directories. Print the exact cleanup targets before deletion and add negative tests for unsafe ROOT values.

### ISO-05 — Toolchain and snapshot pinning can drift
**Severity: Medium | Area: repeatability/supply chain**

The workflow uses `archlinux:base-devel` without an image digest. The package snapshot `2026/12/27` is separately hard-coded in the workflow and `iso/build-iso.sh`. The Archiso source commit and package version are pinned, which is good, but the container base itself can change and the duplicated snapshot values can diverge.

**Risk:** Re-running the same source commit later may use a different container base or fail because the two snapshot declarations drift. This weakens repeatability and complicates failure reproduction.

**Recommended correction:** Pin the container image by digest (or record and verify its resolved digest), define the snapshot once in a version-controlled input consumed by both stages, and fail early if the build toolchain does not match the declared inputs. Continue to avoid claiming bit-for-bit reproducibility until independent builds are compared.

### ISO-06 — SOURCE_DATE_EPOCH is not stable for manual dispatch
**Severity: Medium | Area: build reproducibility**

The workflow derives the epoch from `github.event.head_commit.timestamp`, but that event field is not present for a manual `workflow_dispatch`. The fallback is the current time. The build script also independently falls back to the current time if the variable is missing or malformed.

**Risk:** The same commit can produce different ISO version/volume-label metadata depending on how the workflow was started.

**Recommended correction:** Resolve the source commit timestamp through Git for the exact checked-out SHA (or require an explicit validated input) for every event type. Keep a single source of truth and test push, pull-request and manual-dispatch event handling.

### ISO-07 — QEMU smoke coverage is narrower than the release claims
**Severity: High | Area: validation coverage**

`iso/qemu-smoke.sh` starts the ISO in BIOS or UEFI mode, uses OCR to detect the MineLinux SDDM greeter, sends Enter, and detects Mine Welcome. It does not check:
- NetworkManager service state or an available network interface;
- PipeWire/WirePlumber startup or an audio sink;
- labwc/Qt shell process health beyond the Welcome screen;
- graphics/Vulkan device availability or a software-rendering fallback;
- Mine Update repository discovery and authorization behavior;
- recovery-terminal behavior or useful failure logs.

The README release gates mention networking, audio, graphics and recovery, but the current QEMU job does not exercise them.

**Risk:** Both QEMU jobs can pass while important live-session features are broken.

**Recommended correction:** Add bounded, machine-readable checks using a QEMU serial/guest-agent/test channel where possible. Separate required boot-critical checks from optional hardware-dependent checks. Test the update command without applying a transaction; test authorization and cancellation paths in a disposable guest. Keep OCR as a visual smoke signal, not the only proof of login state.

### ISO-08 — OCR checks are not a robust sole source of truth
**Severity: Medium | Area: test reliability**

The QEMU smoke test infers greeter and first-run success from OCR text in screenshots. This is useful for catching a black screen, but it is sensitive to font rendering, resolution, language, scaling and OCR package changes. The script does not pair OCR with a structured guest-side readiness signal.

**Risk:** False failures or false confidence if text appears on a stale/incorrect screen.

**Recommended correction:** Add a deterministic readiness signal from the live guest (for example, a test-only systemd unit or bounded serial marker emitted after the shell/welcome is ready). Keep screenshot/OCR assertions as a separate visual check. Ensure each capture is fresh and that a failed QEMU monitor command cannot reuse a previous screenshot as a pass.

### ISO-09 — Build script does not verify staged package provenance beyond package presence
**Severity: Medium | Area: package integrity**

The local package repository uses `SigLevel = Optional TrustAll`. The comment correctly limits this to the ephemeral local repository, while official Arch repositories remain signed. However, the script does not record a checksum or package build metadata for the locally built MineLinux package in the build manifest, nor does it assert that exactly one intended shell package was copied.

**Risk:** A stale or unintended matching package can be included if the workspace contains multiple package artifacts.

**Recommended correction:** Require exactly one expected package artifact, record its filename, version-release and SHA-256 in the build manifest, and verify the installed package version against that exact artifact. Keep TrustAll strictly scoped to the temporary local repository and never propagate that repository into the live image.

### ISO-10 — Release workflow currently validates image generation, not installed-system readiness
**Severity: Medium | Area: product/release scope**

The ISO intentionally removes `archinstall` and has no Calamares installer. This is the correct safety decision until a real installer exists. The current QEMU test has no disposable installation target and cannot validate partitioning, encryption, dual boot, installed bootloader, reboot or first installed login.

**Risk:** The live ISO could be mistaken for a complete installable distribution if release messaging is not explicit.

**Recommended correction:** Continue labelling this artifact as a live environment/pre-installer image. Do not add an Install menu action or call it install-ready until a real installer passes destructive-operation safeguards and disposable-disk UEFI/BIOS tests.

### ISO-11 — Workflow package version glob is coupled to a specific pkgrel
**Severity: Low | Area: maintenance**

The workflow searches for `minelinux-shell-0.7.0-6-*.pkg.tar.*`. A package release increment requires a matching workflow edit.

**Risk:** A valid package build can fail at artifact discovery after a routine pkgrel change.

**Recommended correction:** Read the package name/version-release from the built package metadata, validate it against the PKGBUILD, and select the exact generated package rather than duplicating a literal pkgrel in YAML.

### ISO-12 — Workflow uses privileged Docker without a documented minimum capability analysis
**Severity: Medium | Area: CI isolation**

The Arch build container runs with `docker run --privileged`. Archiso commonly needs mount/chroot capabilities, but the workflow does not document why full privilege is required or constrain the container further.

**Risk:** A compromised build step has a broad runner/container capability surface.

**Recommended correction:** Document the Archiso operations that require privilege and evaluate a reduced capability set with only required mounts/devices. If full privilege remains necessary, keep the job isolated, use trusted source only, avoid running untrusted fork code with secrets or write permissions, and retain the current read-only contents permission.

## Positive controls observed

- Uses a pinned upstream Archiso source commit and checks the installed Archiso package version.
- Builds from the upstream `configs/releng` profile rather than reimplementing the boot/initramfs stack.
- Keeps the installer absent and checks package/menu entries instead of advertising an unimplemented install path.
- Uses a dedicated `mine-live` user rather than root for the explicit live-session action.
- PAM policy explicitly rejects root and scopes the passwordless path to the named live account.
- Stages the SDDM PAM override through a service drop-in after package installation.
- Stages runtime pacman configuration before `mkarchiso` snapshots the rootfs and compares the generated rootfs configuration afterward.
- Keeps the CI-local package repository out of the final runtime configuration.
- Records build and package manifests, verifies SHA-256 and inspects the El Torito boot catalog.
- Runs BIOS and UEFI QEMU tests independently and gates the final artifact job on both.
- Does not claim bit-for-bit reproducibility or an installable ISO.

## Recommended remediation order

1. **Before treating PR CI as reliable:** add pull-request workflow triggers and safe event/SHA handling (ISO-01, ISO-06).
2. **Before relying on live updates:** verify active mirror entries and test repository reachability (ISO-02).
3. **Before broadening build usage:** guard cleanup paths and fix ROOT/local-repository consistency (ISO-03, ISO-04).
4. **Before calling the pipeline stable:** pin/centralize toolchain inputs and harden local package selection/provenance (ISO-05, ISO-09, ISO-11).
5. **Before release qualification:** expand guest-side checks beyond OCR and cover network/audio/graphics/recovery/update behavior (ISO-07, ISO-08).
6. **Before any installable release:** implement and test a real installer against disposable virtual disks (ISO-10).
7. **Reduce CI exposure:** document and minimize privileged-container requirements (ISO-12).

## Validation evidence and limitations

This review inspected source files and workflow definitions only. It did not execute `mkarchiso`, install packages in an Arch container, boot the ISO, run QEMU, test a physical GPU/network/audio device, or test installation to a virtual disk. The repository build log records multiple historical failures and a later queued validation attempt; those historical notes are not a substitute for checking the current workflow run result.

**Status:** Source audit complete; stability not signed off. All high-severity findings should be fixed or explicitly accepted with evidence before the ISO is called stable. A successful end-to-end workflow and repeatable independent build comparison remain separate release gates.


## Follow-up remediation implementation (2026-12-30)

The following changes have since been committed to `archiso-integration`. They are
implementation changes, not a release sign-off; the latest CI and QEMU results
must still pass before any item is marked tested.

| Original finding | Implementation status |
|---|---|
| ISO-01 PR validation | Fixed: pull-request triggers now validate the integration branch. |
| ISO-02 runtime mirror | Fixed in source: an active HTTPS Arch geo-mirror is staged, checked for a valid template and probed for repository reachability during the build. |
| ISO-03 configurable ROOT | Fixed: `SOURCE_ROOT` is independent from `ROOT`; local repository URLs are derived from the actual repository directory. |
| ISO-04 cleanup safety | Fixed: cleanup is confined to the dedicated `.minelinux-build/` directory; source directories are not cleanup targets, and root/home paths are rejected. |
| ISO-05 toolchain inputs | Fixed in source: snapshot, Archiso commit, package version and the verified immutable Arch container digest are pinned in `build-inputs.env`. Independent reproducibility comparison remains open. |
| ISO-06 source epoch | Fixed: the workflow obtains the timestamp for the exact GitHub commit SHA, including manual dispatch. |
| ISO-07 guest coverage | Expanded: a QEMU-only health unit checks NetworkManager connectivity, PipeWire/WirePlumber user units and Mine Update's read-only repository transaction. Desktop recovery is covered by the autostart regression test. |
| ISO-08 OCR reliance | Improved: OCR remains a visual boot check, while the QEMU guest emits a machine-readable COM1 health marker required by the smoke test. |
| ISO-09 package provenance | Fixed in source: exactly one non-debug shell package is accepted; its SHA-256 and package identity are recorded. |
| ISO-10 installer readiness | Intentionally unresolved: no installer is advertised or included until a real installer passes disposable-disk safety tests. |
| ISO-11 package version glob | Fixed: package discovery no longer hardcodes the current pkgrel. |
| ISO-12 privileged container | Not changed: Archiso's mount/chroot/loop operations still run in an isolated disposable GitHub-hosted job with read-only repository permissions. A reduced capability experiment remains future work. |

### Desktop integration changes

- Both desktop and ISO workflows now install the runtime dependencies declared by the
  MineDE package, including the keyboard map data package.
- The desktop suite is run in both workflows: service bridge integration, headless
  labwc, offscreen QML, source checks, autostart recovery, Mine Welcome allowlist
  validation, QML lint, package installation and SDDM greeter smoke.
- Mine Settings now re-synchronizes network, Bluetooth and display selections when
  asynchronous service models change. The audio slider uses a conditional binding so
  backend refreshes can update it after the user releases the control.
- Mine Welcome applies an allowlisted system locale, console/Wayland keyboard layout
  and timezone through a PolicyKit-authorized helper. The helper validates every
  value and the requesting user's home before changing system settings.
- No Minecraft/Mojang assets were added. The Java hotbar texture and panorama remain
  blocked on explicit redistribution rights or replacement with original artwork.

### Remaining validation gates

1. Confirm the latest desktop CI run passes all compile, test, QML and packaging steps.
2. Confirm the ISO build completes with package and mirror provenance checks.
3. Confirm BIOS and UEFI QEMU boots both emit the required live-health marker.
4. Compare two independent builds before claiming bit-for-bit reproducibility.
5. Keep installer, physical GPU and hardware-specific release qualification open.


## Follow-up status — 2026-12-30

| Finding | Status | Evidence / remaining work |
|---|---|---|
| ISO-01 PR workflow trigger | Fixed | `.github/workflows/archiso.yml` now includes `pull_request` for `archiso-integration`. |
| ISO-02 active HTTPS mirror validation | Fixed | Build checks active HTTPS `Server =` entries, validates the Arch `$repo/os/$arch` template, and probes the configured geo mirror endpoint. |
| ISO-03 configurable local repository URL | Fixed | Local repository URL is derived from the configured build root; live pacman config is checked to ensure build-only URLs do not leak. |
| ISO-04 cleanup path safety | Fixed, regression-tested | Custom roots nested inside the source tree are rejected; desktop CI #269 passed `check-iso-build-paths.sh`. |
| ISO-05 pinned toolchain/snapshot | Fixed | Arch container digest, Archiso source commit/package version and ALA snapshot are pinned in build inputs. |
| ISO-06 reproducible timestamp | Fixed | `SOURCE_DATE_EPOCH` must be supplied from the exact source commit; no current-time fallback is accepted. |
| ISO-07 guest service/recovery/update coverage | Implemented; ISO run pending | QEMU guest health checks cover SDDM, NetworkManager, Bluetooth, PipeWire/WirePlumber, Mine Update read-only transaction, Mine Welcome PolicyKit application, installed assets and the recovery terminal. |
| ISO-08 structured readiness signal | Fixed | Guest health check emits a structured PASS/FAIL marker over the serial console; OCR remains only for visual greeter/Welcome detection. |
| ISO-09 package provenance | Fixed | Exact single package artifact, package identity and SHA-256 are checked; build and package manifests record provenance. |
| ISO-10 installer/install validation | Open blocker | No real installer is present. The ISO must not expose an install option until a safe installer exists and disk installation/reboot tests pass. |
| ISO-11 package artifact glob | Fixed | Package discovery matches the versioned x86_64 package rather than a hard-coded release number. |
| ISO-12 privileged container | Needs documented least-privilege review | Archiso currently runs in a privileged container for loop/mount operations. Do not weaken this blindly; document the exact required capabilities or replace with a tested narrower configuration. |

The desktop CI test suite passed in run #269, including the path-safety and original SVG asset checks. The MLR package workflow passed in run #33 for `minelinux-shell 0.7.0-12`, with SHA-256 and both SVG package paths verified. ISO run #267 is currently running the corrected sysusers fixture and full ISO pipeline. The BIOS/UEFI QEMU validation result is not yet available; no release ISO is declared validated.
