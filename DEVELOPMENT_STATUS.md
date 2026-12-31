# MineLinux Development Status

**Updated:** 2026-12-29  
**Repository:** `MineLinux/Mine-Linux`  
**Current implementation branch:** `archiso-integration`  
**Planning branch:** documentation/reference only; not intended to merge into main.

## Status definitions

Approved = accepted requirement. Pending = no verified implementation. In progress = implementation exists but acceptance evidence is incomplete. Implemented = integrated source/configuration exists. Tested = named test passed with evidence. Blocked = a concrete blocker is recorded.

## Repository and branch policy

- [x] Confirmed official target repository `MineLinux/Mine-Linux`.
- [x] Confirmed `desktop-qt6-qml` is the active desktop implementation branch.
- [x] Preserved `main`; no merge or main-branch changes were made during desktop work.
- [x] Kept planning documentation on the separate `planning` branch.
- [x] Maintained the GPL-3.0-or-later licensing baseline.

## Feature status

All requirements in `PROJECT_BLUEPRINT.md` remain approved. Documentation and partial frontend code do not imply full feature completion.

| Area | Status | Evidence / next gate |
|---|---|---|
| Arch base / Archiso | In progress | Pinned releng-derived profile builder and ISO workflow added; desktop greeter validation passed in runs #125 and #126; ISO build/QEMU run #30 is in progress after the source-epoch fix |
| systemd integration | Pending | Unit review, dependency ordering and boot tests |
| Wayland / labwc | In progress | Session/autostart source; headless labwc session and recovery smoke tests passed in CI #110; real display session pending |
| Qt 6/QML shell | In progress | Full-screen shell, launcher, first-run, settings, monitor and notes; CI #110 passed all build/smoke/package stages for 0.7.0 |
| SDDM | In progress | Original Qt 6 greeter, user/session selectors, live-session action and installed-package runtime smoke test passed in desktop CI run #125 |
| Java hotbar | In progress | Nine action slots exist; authentic licensed texture and full interaction still pending |
| Mine Welcome | In progress | Resumable local preferences; system locale/timezone/input/network/account integrations pending |
| Mine Settings | In progress | Wallpaper/date preferences work locally; system service backends pending |
| Mine Monitor | In progress | Live CPU, memory and uptime source; expanded GPU/storage/network/process metrics pending |
| Mine Notes | In progress | Local auto-save editor; cloud sync is not enabled |
| Mine Software | Pending | Arch package and Flatpak UI/backend |
| First-party applications | Pending | Launcher discovers installed desktop entries; remaining Mine apps pending |
| Mine Explorer / Ender Chest | Pending | File operations and consent-based provider integrations |
| Mine Terminal / developer tools | Pending | Terminal launch exists; SSH/SFTP and full terminal UI pending |
| Network / Audio / Display / Power / Bluetooth / Connect | In progress | NetworkManager, PipeWire, BlueZ and wlr-randr service controls exist; mocked tests pass; physical hardware validation pending |
| Security / Update / Recovery / Backup | Pending | Privileged actions, signed updates and restore tests |
| Mine Users / optional Mine Account | Pending | Local account UI and optional online account flows |
| Community / skins / achievements / marketplace | Pending | Opt-in services, privacy and moderation |
| Accessibility / Mine Language | Pending | Screen reader, keyboard, contrast, scaling, reduced motion and locale tests |
| Calamares / installer | Pending | Verified upstream package and safe deployment workflow |
| ISO qualification | Pending | UEFI boot, live desktop, install/reboot and full hardware/service matrix |

## Verified tests

- Baseline desktop CI run `52319228877` passed on 2026-12-28.
- GitHub Actions run `52488560566` (run #61) passed for commit `1bbdee7`: 31-step Ninja compile, all five QML components compiled, static source checks, five-second offscreen Qt/QML smoke test and unprivileged Arch package build (0.5.0-1).
- GitHub Actions run #110 / `52499543207` passed for exact commit `dae5e680d9afe9af068c2e0aa408a4faf9adf44ae50106cd3d7c4d855407f642` (desktop package 0.7.0):
  - CMake configured and all 36 Ninja compile/link steps passed.
  - Mocked service bridge integration tests and service command safety checks passed.
  - labwc 0.20.3 started in a headless Wayland session; MineLinux shell remained alive.
  - labwc autostart recovery tests and static source checks passed.
  - Five-second offscreen Qt shell smoke test passed.
  - Unprivileged Arch makepkg produced `minelinux-shell 0.7.0-1` and its debug package.
- No physical GPU/display/Bluetooth/network hardware test, Archiso build, UEFI ISO boot, SDDM test, Calamares installation, or full ISO qualification is claimed.

## Blockers and constraints

- The active desktop branch currently contains no Archiso profile, no ISO build workflow, and no installer integration. The desktop package is built successfully but is not yet installed into a live ISO.
- Authentic Minecraft Java hotbar/panorama assets are not bundled until redistribution rights are verified. Do not fabricate replacement textures.
- Mine Welcome and Mine Settings must not present local preference storage as system configuration; missing service backends remain clearly marked.
- The desktop shell is a client running under labwc. Do not add a second compositor or replace the approved architecture without a documented technical reason and approval.
- Preserve safe disk handling, signed updates, least privilege and user data.

## Next engineering gates

1. Create a dedicated Archiso integration/build branch from the verified desktop commit, preserving `desktop-qt6-qml` and `main`.
2. Inspect and pin the official Archiso profile/tooling; add the MineLinux derivative profile and CI ISO build with checksum and short-lived artifacts.
3. Integrate the 0.7.0 desktop package into the live profile, configure SDDM/labwc session startup and ensure Mine Welcome is the first-run entry point without a blank desktop.
4. Build the ISO in GitHub Actions and inspect its contents/checksum.
5. Boot the ISO in disposable UEFI QEMU, then test SDDM and live desktop.
6. Integrate a verified Calamares package/configuration and test only against disposable virtual disks.
7. Qualify install/reboot/login/network/audio/graphics/update/backup/recovery before calling an ISO release-ready.

## Custom desktop system integration (0.6.0)

- Source implemented on branch `desktop-qt6-qml`: asynchronous NetworkManager, PipeWire/WirePlumber, BlueZ and wlroots display status integration.
- Implemented controls: Wi-Fi radio on/off, default PipeWire output mute/unmute and volume setting, Bluetooth power on/off.
- Display output discovery is read-only; no risky output power switching is exposed.
- Desktop status indicators reflect whether each service tool query is available, not whether a network connection or peripheral is active.
- Added required Arch package dependencies and CI source checks.

## Custom desktop service integration (0.7.0)

- Source implementation on `desktop-qt6-qml`: structured NetworkManager, PipeWire, BlueZ and display state; saved-network activation; Bluetooth scan/pair/connect/disconnect; live audio volume and mute; per-output display mode/scale changes with automatic rollback unless confirmed.
- Added mocked service bridge integration tests and a headless labwc Wayland session smoke test to CI.
- Package version 0.7.0 is now tested by GitHub Actions run #110 as detailed above.
- Physical GPU, display, Bluetooth and network hardware validation has not been performed.

## 2026-12-29 — Desktop CI recovery

- Run #107 exposed a container execution restriction when directly executing labwc. The smoke test was changed to invoke the ELF interpreter without relaxing container security.
- Run #109 exposed a Wayland socket-name assumption; commit `dae5e680` now discovers the socket dynamically.
- Run #110 verified the correction and passed the entire desktop CI pipeline.
- See `BUILD_LOG.md` for run IDs, commit SHA and exact stage outcomes.


## 2026-12-29 — Custom SDDM greeter foundation (pending validation)

- Added an original Qt Quick SDDM theme under `desktop/sddm-theme/`.
- Updated the desktop Arch package to install the theme and select it through
  `/etc/sddm.conf.d/10-minelinux-theme.conf`; SDDM is the PAM authentication
  backend, not an intended stock greeter experience.
- The theme uses SDDM's authentication callback and does not store credentials.
- Updated desktop CI to install SDDM and run `qmllint` against the theme.
- GitHub Actions runs #111 (ID `52501385117`) and #112 (ID
  `52501410710`) were observed as in progress/pending at the time of this
  status update. No successful theme validation is claimed.
- Added `iso/README.md` recording the inspected Archiso releng source pin
  `8e3ead17e1e5cfde503534d23be918b8787d3dd3`, provenance, reproducibility
  limits, live boot requirements and ISO release gates.
- No Archiso profile, ISO workflow, installer, or bootable ISO has been added.
- No default SDDM greeter, passwordless root graphical login, or Install menu
  option is approved. The installer must exist and pass disposable-VM testing
  before an Install option is shown.

## Current next gates

1. Resolve any failures from SDDM theme lint/package CI and verify the greeter
   using the target SDDM/Qt runtime.
2. Complete the MineLinux login/first-run handoff without exposing a stock
   greeter or allowing a blank screen.
3. Add the pinned Archiso-derived profile and reproducible build workflow.
4. Add a real installer before enabling any Install option.


## 2026-12-29 — Archiso integration and custom SDDM greeter (in progress)

- Current branch: `archiso-integration`, based on the verified desktop 0.7.0 checkpoint. `main` and `desktop-qt6-qml` remain untouched.
- Added an original Qt Quick SDDM greeter theme with explicit `QtVersion=6`, user selection, session selection, username/password authentication through SDDM/PAM, and an explicit `Try MineLinux (Live)` action.
- Added an Xvfb-backed SDDM Qt 6 greeter runtime smoke test and QML lint to desktop CI. The test installs the actual MineLinux package before launching `sddm-greeter-qt6`.
- Added an ephemeral live account `mine-live` (UID 1000), not root, not in wheel, and with no sudo rights. Only this exact account bypasses password authentication for the live session; the user must explicitly select the live-session action.
- Corrected Archiso overlay ordering: the custom SDDM PAM policy is staged separately and copied over the package-provided PAM file by an SDDM `ExecStartPre` drop-in, after package installation.
- Added a pinned Archiso releng profile builder using upstream commit `8e3ead17e1e5cfde503534d23be918b8787d3dd3`, a local CI package repository for `minelinux-shell`, systemd startup overlays, NetworkManager, Bluetooth and PipeWire/WirePlumber.
- The profile removes `archinstall`; only the MineLinux Live Environment boot entry is retained. No Install option or installer package is included.
- Added `.github/workflows/archiso.yml` with ISO SHA-256 verification, El Torito validation, package manifest and one-day artifact retention.
- CI runs #111/#112 failed because the workflow invoked `qmllint` by an unqualified command name; Arch installs it at `/usr/lib/qt6/bin/qmllint` through `qt6-declarative`. The workflow now uses the correct executable path.
- Later runs #113/#115 repeated the same pre-fix command and failed for the same reason; these do not represent greeter runtime failures.
- Latest desktop package validation run #125 and ISO build run #20 were in progress when this update was written. No greeter pass or ISO build success is claimed yet.
- The ISO build now pins both the Archiso 92-1 tool and the ISO package set to the immutable Arch Linux Archive snapshot dated from the MineLinux source commit. Bit-for-bit reproducibility is still not claimed until two independent builds are compared.
- No Calamares installer is integrated. The Install option must remain absent until the real installer and safe disk workflow are implemented and tested.


## CI update — 2026-12-29

- Desktop CI run #125 (ID `52502950819`) passed for commit
  `cbe4972e8b6ded5e4b6bc36d6cf8919d28fce5ebc064b9008d3004f391958b79`.
  It built `minelinux-shell 0.7.0-3`, installed the package, verified the
  SDDM theme configuration and Wayland session entry, and successfully loaded
  `sddm-greeter-qt6` in the Xvfb test-mode smoke test. Existing desktop
  integration checks passed. QML lint emitted only the expected unqualified
  access warnings for SDDM-injected context properties.
- Archiso run #20 (ID `52503003456`) and its pre-fix repeat #23 failed inside
  mkarchiso with `printf: : invalid number`. The workflow had passed an empty
  `SOURCE_DATE_EPOCH`. Both the build script and workflow now guarantee a
  numeric source epoch; the next current run is #27.
- The current ISO workflow also adds BIOS and UEFI QEMU tests. It checks the
  custom SDDM greeter, explicitly selects the live session and checks that
  Mine Welcome appears. QEMU execution has not yet passed.


## CI update — 2026-12-29 (latest)

- Desktop CI run #126 (ID `52503754664`) passed for the selected-session
  login fix. It rebuilt `minelinux-shell 0.7.0-3`, installed the package,
  and successfully loaded the Qt 6 SDDM theme in test mode under Xvfb.
- Run #25 (ID `52503533690`) repeated the already-diagnosed empty
  `SOURCE_DATE_EPOCH` failure because it used the pre-fix workflow revision.
  It is not evidence of a new profile/package defect.
- ISO workflow run #53 (ID `52505393894`) is currently building the final
  snapshot-pinned profile and running BIOS/UEFI QEMU validation. The older
  run #30 was cancelled when the newer validation workflow superseded it. No
  ISO or QEMU pass is claimed until run #53 completes successfully.
- The QEMU smoke workflow now retains screen captures, OCR text and serial
  diagnostics for one day on failure; the ISO artifact is uploaded only after
  the complete validation job succeeds.


## Reproducible-input hardening — 2026-12-29

- The upstream Archiso source commit `8e3ead17e1e5cfde503534d23be918b8787d3dd3`
  is the revision for Archiso package `92-1` (built 2026-10-31). The workflow
  now asserts the exact tool package version before building.
- The build derives `SOURCE_DATE_EPOCH` from the MineLinux source commit and
  pins both the container toolchain and live ISO package set to Arch Linux
  Archive snapshot `2026/12/27`.
- The profile pacman configuration points directly to that immutable snapshot.
  The installed package manifest and snapshot date are recorded.
- The ISO version and volume label now derive from the source epoch. Two
  independent builds still need to be compared before claiming bit-for-bit
  reproducibility.


## Latest ISO validation run — 2026-12-29

- ISO workflow run #53 (ID `52505393894`) is currently executing the
  snapshot-pinned Archiso build and BIOS/UEFI QEMU smoke tests.
- Run #30 (ID `52503927322`) was cancelled after the final workflow revision
  superseded it; it is not counted as a build or boot result.
- The active run asserts Archiso package `92-1`, pins build and ISO packages
  to the commit-date Arch Linux Archive snapshot, and includes live-session
  PAM/root-denial checks and QEMU first-run validation.


## ALA snapshot correction — 2026-12-29

- ISO run #53 failed before package installation because the ALA snapshot
  derived from the source commit date (2026/12/29) was not yet published; the
  archive returned HTTP 404 for `core.db` and `extra.db`.
- The archive index showed the latest available repository snapshot was
  `2026/12/27`. Both the container mirrorlist and generated profile are now
  pinned to that exact snapshot. The next workflow run will validate it.


## Latest workflow correction — 2026-12-29

- Run #58 confirmed the 2026/12/27 ALA snapshot was reachable and downloaded
  Archiso `92-1`, but the workflow then hit a nested single-quote parsing
  error in its version assertion.
- Replaced the nested `awk` expression with a direct
  `pacman -Q archiso | grep -qx "archiso 92-1"` assertion.
- Run #59 was superseded by the clean workflow rewrite. Run #60 is executing
  the previous revision; run #61 is queued with the duplicate artifact steps
  removed. The clean workflow has one failure-diagnostics upload and one
  success-only ISO upload.


## Current clean ISO workflow — 2026-12-29

- Run #61 (ID `52506240561`) is executing the rewritten workflow. Its
  job graph now contains exactly one QEMU-diagnostics upload and one
  success-only ISO artifact upload.
- The fixed 2026/12/27 Arch Linux Archive snapshot, Archiso 92-1 assertion,
  SDDM greeter/package test, live-user PAM policy, BIOS/UEFI QEMU checks and
  one-day artifact retention are all included in this run.
- Result is pending; no ISO build or boot success is claimed.


## Live graphics stack — 2026-12-29

- Added Mesa OpenGL and Vulkan drivers to the ISO package profile:
  AMD Radeon, Intel, Nouveau, Virtio-GPU and software Vulkan.
- This supplies the graphics stack needed for labwc/Qt Quick and the QEMU
  Virtio-GPU boot test, and provides an open-source baseline for gaming.
- ISO workflow run #62 includes this package-set change; build and QEMU
  results are pending.


## QEMU monitor hardening — 2026-12-29

- Tightened the QEMU greeter OCR gate to require the unique MineLinux strings
  `Try MineLinux` or `Enter world`; generic password fields can no longer
  satisfy the greeter check.
- Corrected the keyboard-input monitor command to use unidirectional `socat`
  as well, preventing the monitor's persistent socket from holding the smoke
  test open.
- ISO run #62 was superseded; run #63 includes the corrected QEMU script.


## Active validation attempt — 2026-12-29

- ISO workflow run #64 (ID `52507668271`) is now running with the expanded
  Mesa/Vulkan package set and the corrected QEMU monitor script. Run #63 was
  superseded by the final QEMU newline/continuation correction.
- The QEMU test requires MineLinux-specific greeter text, sends the live-session
  keyboard action without blocking on the monitor socket, and checks Mine
  Welcome after login.
- Build, checksum, BIOS/UEFI boot and first-run results remain pending.


## Current ISO validation — 2026-12-29

- Run #64 (ID `52507668271`) is still executing the complete ISO build and
  BIOS/UEFI QEMU smoke test. No success is claimed while the job is active.
- Runs #61 and #62 were cancelled when subsequent fixes were committed;
  they are not build or boot results.
- The current source includes the corrected QEMU monitor command escaping,
  Mesa and Vulkan drivers, pinned Archiso 92-1 and the 2026/12/27 ALA
  snapshot. The workflow retains the ISO only after all validation steps pass.


## QEMU monitor timeout hardening — 2026-12-29

- Added a five-second timeout to each QEMU monitor socket command. The boot
  polling loops are already bounded; this also prevents a stalled monitor
  connection from holding the CI job indefinitely.
- Run #64 was superseded; run #65 includes this bounded monitor interaction.


## Active ISO run — 2026-12-29

- Run #65 (ID `52509120970`) is executing the full profile build with
  five-second QEMU monitor command bounds. The run is pending final build,
  checksum, BIOS/UEFI and first-run results.


### Current ISO validation correction
- Runs #65 and #66 exposed two separate CI issues: an over-broad installer guard falsely rejected upstream boot config text after a valid ISO/checksum build (#65), and a malformed shell edit broke iso/build-iso.sh syntax before ISO generation (#66).
- Replaced the guard with exact installer package checks and explicit boot-menu action checks. Local shell syntax and positive/negative guard tests passed.
- Run #68 (commit e1a3a38) is the current end-to-end retry. ISO/QEMU status remains pending until GitHub Actions completes.


## 2026-12-29 — Current Archiso follow-up

**Latest verified failure:** workflow #68 (52513200691) produced the ISO and passed checksum validation, but its BIOS QEMU smoke test remained on the SDDM greeter after the automated keyboard sequence. The captured screen confirms the live-session action was not activated. This is the current boot-validation blocker.

**Implemented, awaiting CI verification:**
- SDDM greeter focuses the safe Try MineLinux (Live) action.
- QEMU smoke test uses a distinct held Enter event rather than tab-order assumptions.
- Added the preinstalled mine-update command with polkit authorization, package-manager lock protection, pacman signature verification, normal transaction confirmation and persistent logs.
- Enabled core, extra and multilib; the build uses the pinned Arch Linux Archive snapshot, while the finalized live system uses the standard mirrorlist for rolling updates.
- Removed the temporary CI-local repository from the booted image; it is only used to install the MineLinux shell during image construction.
- Added repository/command checks and CI syntax/help validation.

**Not yet verified:** a successful follow-up workflow, BIOS and UEFI live login, Mine Welcome visibility, networking/audio/graphics, and installed-system update authorization. The ISO artifact remains withheld until the complete workflow passes.

- Mine Update is packaged by minelinux-shell 0.7.0-6, so the command is present in both the live image and future installed systems using this package.


## 2026-12-29 — CI and rolling repository corrections

- Fixed multilib enablement in the Arch build container after two runs failed on the quoted sed expression. The workflow now appends the multilib section using printf and verifies core, extra and multilib.
- Build-time package sources remain pinned to the archive snapshot, while the finalized live pacman.conf uses the standard mirrorlist for all three repositories so Mine Update follows Arch rolling releases. The temporary CI-local package repository is removed before finalization.
- Removed the upstream boot-menu help text claiming MineLinux could be installed. The current pre-installer image advertises only trying the live environment and checks for any remaining Install MineLinux wording.
- Desktop CI run 52519938305 built package 0.7.0-6 but failed because the CI package-discovery glob was stale at pkgrel 3. Updated the glob and added a post-install check for /usr/bin/mine-update.
- Archiso run 52520354432 is currently in progress. ISO completion and BIOS/UEFI validation are not yet verified.


## 2026-12-29 — Archive transfer reliability

- Workflow #52520354432 failed because the pinned archive host throttled several package downloads below pacman's default low-speed threshold. No ISO was retained.
- Build-only pacman configuration now disables the low-speed cutoff and limits parallel transfers to two for both the build container and Archiso package installation. These settings are stripped from the final live pacman.conf.
- A local transformation test passed: the final live config uses the standard mirrorlist for core, extra and multilib, and has no build snapshot pin or CI-local repository.
- Workflow #52520769869 is in progress. The ISO remains unqualified pending checksum, BIOS/UEFI, greeter and Mine Welcome validation.

- Desktop CI run 52520533453 passed: Qt build, source/session/greeter smoke checks, Arch package build/install and packaged mine-update presence/help validation.

- Workflow #52520769869 failed on a duplicated ISO-script tail fragment (syntax error at line 261). The complete tail was replaced with one validated block; the final build also checks the runtime mirrorlist file exists and is non-empty. Run #52521291542 is in progress.


## 2026-12-29 — ISO build rework

- Corrected the failure in run #52521291542: duplicated script fragments caused a Bash syntax error. Replaced the entire validation tail.
- Corrected the underlying image-integrity issue: runtime pacman.conf is now installed into the Archiso airootfs overlay before mkarchiso creates the ISO. Post-build checks no longer mutate the staged rootfs.
- Build uses pinned Arch Linux Archive package inputs; the live image enables core, extra and multilib through /etc/pacman.d/mirrorlist. Added pacman-mirrorlist to the ISO package list.
- Mine Update remains included and is checked in the generated live rootfs. Desktop package CI #52520533453 passed.
- Pending: latest ISO build, checksum, BIOS/UEFI QEMU boot and Mine Welcome first-run validation.


## 2026-12-29 — ISO syntax failure corrected

- Latest failed ISO workflow #52530937813 reached the Archiso build stage but stopped at `iso/build-iso.sh:215` due to three malformed `if` block terminators (`}` used instead of `fi`).
- All three corrected in commit `0597e50cc85301cb9659a8e4ef180171d202ebec0481e4ae34f377919dc6d689`.
- Retry #52533784560 is queued. ISO build, checksum, BIOS/UEFI boot and Mine Welcome validation are still pending.


## 2026-12-29 — Boot menu rebranding and installer guard

- Root cause of workflow #52533784560: the no-installer check matched upstream Archiso help text mentioning "install MineLinux"; it was not an actual installer entry. The inherited boot menu still said "Arch Linux install medium", so the product-facing boot experience also needed correction.
- Rebranded syslinux/BIOS menu labels and help text, plus UEFI boot entry titles, as "MineLinux Live Environment".
- Narrowed validation to real boot-menu directive lines; installer package and explicit installer entry checks remain in place.
- Latest workflow #52537447442 is running. ISO artifact publication is gated on successful validation; no release is declared yet.


## 2026-12-29 — Modular ISO workflow architecture

- Implemented five workflow modules: source-check, build-iso, qemu-bios, qemu-uefi and publish-validated.
- BIOS and UEFI tests run in parallel from the same one-day ISO checkpoint artifact. Failed QEMU jobs can be rerun independently without repeating desktop compilation or ISO generation.
- Source checks are a fast gate. Build and packaging remain consolidated in one heavyweight job to minimize runner startup, Arch container setup and package transfer overhead.
- ISO checksum manifest now uses relative filenames, making verification portable across jobs.
- Pending: workflow YAML validation and live execution. ISO remains unapproved until both boot tests and first-boot checks pass.


## 2026-12-29 — Boot test and repository follow-up

- QEMU BIOS diagnostics showed a successful MineLinux BIOS boot-menu selection and kernel/initramfs loading, but the VNC screenshot remained black with virtio VGA. Smoke tests now use standard VGA.
- UEFI OVMF discovery now supports Ubuntu's `/usr/share/OVMF` and other common firmware locations.
- Workflow-level concurrency cancellation has been removed entirely; active and queued runs are not automatically cancelled by a newer push.
- Live image repository validation now requires `core`, `extra`, and `multilib`, plus the `pacman-mirrorlist` package. Runtime repo configuration uses the mirrorlist include for all three.
- Latest run #52543875020 queued; validation is pending.


## 2026-12-29 — Live login path correction

- Root cause confirmed from captured BIOS framebuffer: the test remained on the custom SDDM greeter. The prior test accepted a weak OCR match and sent Enter without confirming the live button was activated.
- Smoke test now requires all key greeter labels and clicks the actual live-session button before waiting for Mine Welcome.
- The live account's home directory is now created during sysusers setup and checked/created in SDDM ExecStartPre before the login UI starts.
- Latest workflow #52549233158 passed source validation; ISO build queued. Final BIOS/UEFI verification pending.


## Engineering update — 2026-12-30

**Active integration branch:** `archiso-integration` in `MineLinux/Mine-Linux`.
**Package recipe/release repository:** `MineLinux/MineLinux-Repository`.

### Implemented in source

- Both desktop and ISO CI install the declared MineDE runtime dependencies, including `kbd`; package discovery no longer hardcodes `pkgrel`.
- The desktop suite now covers service bridge parsing/commands, headless labwc, offscreen QML, source validation, autostart recovery, Mine Welcome settings validation, QML lint, package build/install and SDDM greeter smoke.
- Mine Settings synchronizes network, Bluetooth and display selections after asynchronous model updates; the audio slider retains a reactive backend binding when not being dragged.
- Mine Welcome applies a validated locale, console keymap, Wayland XKB layout/variant and timezone through a narrowly scoped PolicyKit helper. Locale and keyboard changes take effect on the next login; timezone changes immediately.
- ISO build inputs are centralized in `iso/build-inputs.env`, including a pinned Arch container image digest. The build script separates `SOURCE_ROOT` and `ROOT`, confines cleanup to `.minelinux-build/`, validates the active runtime mirror, records the exact MineLinux package SHA-256 and checks the installed package identity.
- BIOS and UEFI QEMU jobs are required on branch pushes and pull requests. The QEMU-only guest health unit checks NetworkManager connectivity, PipeWire/WirePlumber, the read-only Mine Update transaction and the Mine Welcome PolicyKit path. Recovery remains covered by the autostart regression test.
- Official Minecraft textures, screenshots and panorama assets are not bundled. Asset paths now explicitly reserve space for original MineLinux artwork or assets with redistribution rights.

### Verified results

- Desktop CI run [#233](https://github.com/MineLinux/Mine-Linux/actions/runs/52768454134): **success**. Compilation, service tests, headless/offscreen tests, QML checks, package build/install, helper/policy installation and SDDM smoke all passed.
- MLR package build run [#27](https://github.com/MineLinux/MineLinux-Repository/actions/runs/52768469847): **success**. Built and validated `minelinux-shell 0.7.0-8`; SHA-256 verification passed; artifact promotion succeeded. The artifact expires after one day. It is not yet signed or published to the pacman development repository.
- ISO run [#214](https://github.com/MineLinux/Mine-Linux/actions/runs/52768454141): source/shell validation passed; Arch ISO build is still running. BIOS/UEFI QEMU validation and final ISO artifact promotion are not yet verified.

### Remaining blockers / release gates

- Wait for the latest Archiso build and BIOS/UEFI QEMU health checks to pass; fix any errors from actual logs.
- Original hotbar and panorama artwork still needs to be created and reviewed; do not redistribute Minecraft game assets without explicit permission.
- No real installer is integrated. Do not advertise an Install option or an installable/release-ready ISO.
- Physical GPU acceleration, hardware-specific audio/network devices, installation, reboot, backup and recovery qualification remain outstanding.
- Signed pacman development-channel publication and disposable Arch VM install/update testing remain separate gates; the repository signing passphrase must be available as a GitHub Actions secret before dispatch.


### Latest package and greeter verification — 2026-12-30

- The MineDE package is now `0.7.0-11` in both source and MLR recipes.
- MLR package build run [#30](https://github.com/MineLinux/MineLinux-Repository/actions/runs/52769962193): **success**. The package includes the Welcome helper and PolicyKit action; package SHA-256 and artifact promotion passed. Artifact `minde-arch-package` ID `18247534601`, expires 2026-12-31 14:29:45 UTC, GitHub artifact digest `sha256:e568495f4a16b38ab61ef5d0309cd4dd5f89bef03a5965b21cd4199bc48bc296`.
- SDDM greeter context references were qualified to remove the remaining QML lint warnings. Desktop CI run [#239](https://github.com/MineLinux/Mine-Linux/actions/runs/52769943007): **success**, with no remaining SDDM QML lint warnings; package build/install and greeter smoke passed.
- ISO/BIOS/UEFI validation remains pending; do not treat the package artifact as a published or signed pacman repository package.


### ISO boot gate update — 2026-12-30

- ISO run #214 built the ISO successfully, but BIOS QEMU validation **failed**: SDDM did not start and the greeter was not detected. The UEFI job was skipped because of an incorrect workflow condition; that condition is fixed for pushes and pull requests.
- The next diagnostic image emits the SDDM journal to the QEMU serial log when the display manager is inactive. The health-check service no longer blocks the graphical target.
- Root cause of SDDM startup failure remains unverified. Latest diagnostic build #226 and full BIOS/UEFI pipeline #227 are running. ISO release status remains **blocked** until SDDM starts and both BIOS and UEFI QEMU tests pass.


## 2026-12-30 — CI and ISO hardening follow-up

- Existing baseline already includes complete Arch package dependencies in both CI build environments, mirror-template and HTTPS endpoint validation, exact package SHA-256/provenance recording, commit-derived `SOURCE_DATE_EPOCH`, pinned Archiso/container inputs, and asynchronous Mine Settings/Welcome system integration.
- Hardened custom ISO build roots: non-default roots inside the source tree are rejected before `.minelinux-build` cleanup; the default source-root build location remains supported.
- Expanded desktop CI to run `check-autostart.sh` and `check-welcome-settings.sh` alongside service, Wayland, source, QML and package checks.
- Removed the SDDM ordering dependency from the QEMU health-check unit so a failed/restarting SDDM cannot prevent the diagnostic service from running and reporting the actual SDDM journal.
- Removed a duplicated stale 405-line tail from `.github/workflows/archiso.yml` that made the workflow invalid YAML. A new CI run is required to verify the repaired workflow and rerun BIOS/UEFI tests.
- Pending: inspect the new SDDM journal diagnostics; fix the actual SDDM startup cause; rerun full ISO build, BIOS and UEFI tests. No ISO validation is claimed yet.
- Visual assets remain blocked on original/appropriately licensed artwork; no Minecraft assets were added.


## 2026-12-30 — Original artwork and full regression coverage

- Added original MineLinux vector artwork: `desktop/assets/mine-panorama.svg` and `desktop/assets/mine-hotbar.svg`. These are project-created assets and do not contain Mojang/Microsoft game artwork.
- Updated the shell to load the SVG assets and the package to install them. Added `qt6-svg` as a runtime dependency and updated both CI build environments to install it.
- Added `desktop/tests/check-assets.sh` to parse the SVG files and verify the QML/package references. Desktop and ISO CI now verify the installed asset paths; QEMU guest health checks verify the assets exist in the live image.
- Bumped the MineDE package to `0.7.0-12` in the source and MLR recipes.
- Expanded QEMU guest checks to exercise the actual labwc recovery script using temporary fake commands, in addition to services, NetworkManager, PipeWire/WirePlumber, Mine Welcome authorization and the read-only Mine Update check.
- Latest ISO workflow #259 and desktop CI #262 are pending. MLR package build #31 is in progress. No final test pass or BIOS/UEFI validation is claimed yet.


### Original visual assets and package release — 2026-12-30

- Added original, project-owned SVG artwork: `desktop/assets/mine-hotbar.svg` and `desktop/assets/mine-panorama.svg`. Both are packaged under the expected system paths; no Minecraft game files, textures, fonts, sounds or screenshots are bundled.
- Asset XML validation, no-external-reference checks, source/package path checks and installed-file checks passed in desktop CI run #262.
- MLR package build run [#31](https://github.com/MineLinux/MineLinux-Repository/actions/runs/52774887720): **success** for `minelinux-shell 0.7.0-12`; SHA-256 verification and package content validation passed; artifact promotion succeeded. Artifact ID `18250459971`, digest `sha256:2cfe8270a83dcc81e3a04f2fe9546fdfb5b8008c2f719e44e99fe3a2421a35ae`, one-day retention.
- Desktop CI run [#262](https://github.com/MineLinux/Mine-Linux/actions/runs/52774976726): **success**, including workflow YAML parsing, complete desktop regression tests, asset validation, package build/install and SDDM greeter smoke.
- ISO run [#262](https://github.com/MineLinux/Mine-Linux/actions/runs/52775213582): source validation passed; Arch ISO build is running. The previous BIOS run found SDDM startup failure; the latest image includes the independent health-check/journal diagnostic path, regular live-session account configuration and both BIOS/UEFI jobs. No boot pass is claimed until the current run completes.


## 2026-12-30 — CI verification update

- Desktop CI run #269 passed, including workflow YAML validation, service bridge and command-safety tests, headless labwc, recovery behavior, Mine Welcome allowlist, SVG asset parsing, configurable ISO path safety, offscreen shell startup, package build/install and SDDM greeter smoke test.
- MLR package workflow run #33 passed. It built `minelinux-shell 0.7.0-12`, verified the package SHA-256, and confirmed both original SVG assets are included in the package manifest. Promoted build artifact `minde-arch-package` is retained for one day.
- ISO run #265 passed source checks and desktop compilation but failed at the isolated sysusers test because the explicit config path was resolved against the host root. Fixed by invoking `systemd-sysusers --root="$sysusers_root"` so it discovers the copied configuration within the test root. Latest ISO run #267 is now running; BIOS/UEFI validation is still pending.


## 2026-12-30 — Asynchronous settings state follow-up

- Updated Mine Settings so deferred ComboBox/index synchronization reads the latest bridge models at callback execution time, rather than using captured lists that may have become stale after asynchronous service replies.
- Added optimistic audio-volume state: the slider retains the user's requested value until the backend reports the matching value or an unavailable/error state, avoiding the stale-binding reset after release.
- Bumped MineDE package release to `0.7.0-13` in the source and MLR recipes so the latest settings synchronization changes are included in the next package build.
- Desktop CI run #274 and MLR package build run #34 are in progress. Latest ISO run #267 is still in the Archiso build stage; full BIOS/UEFI QEMU results remain pending.


## 2026-12-30 — Latest desktop and package verification

- Desktop CI run #274 passed after the Mine Settings asynchronous-state repair. Logs confirm the service bridge, recovery, Welcome settings, original SVG assets, configurable ISO path safety, offscreen shell and SDDM greeter tests passed.
- MLR package workflow run #34 passed for `minelinux-shell 0.7.0-13`. Package SHA-256 and both visual asset paths passed validation; artifact `minde-arch-package` has one-day retention.
- ISO run #267 is still in its build stage. The next full ISO workflow run (#271) is queued with package release 13 and includes the corrected sysusers test. BIOS/UEFI QEMU results remain pending.


## 2026-12-30 — Final desktop package CI checkpoint

- Desktop CI run #275 passed on the package-release-13 source commit. It includes the asynchronous settings repair and confirms the shell/package build, service bridge, recovery, Welcome, SVG assets, ISO path-safety test, offscreen startup and SDDM greeter smoke test.
- MLR package build #34 also passed for `0.7.0-13`; both original SVG assets are present in the package manifest and SHA-256 verification passed.
- Full ISO run #267 is still in the Archiso build stage. The newer full ISO run #271 is queued with package release 13. BIOS/UEFI QEMU validation remains the only major verification gate outstanding.


## 2026-12-31 — BIOS/UEFI graphical boot diagnosis and repair

- Retrieved and inspected both QEMU diagnostic artifacts from ISO build #277: BIOS artifact 18267989234 and UEFI artifact 18268477478. Both confirmed the ISO SHA-256 check passed and the customized SDDM greeter rendered, but the live-session transition did not complete.
- Both serial logs showed SDDM stuck in start-pre with /usr/bin/ln -sfnT /etc/minelinux/os-release /etc/os-release still running. This runtime mutation was redundant because the image already ships MineLinux identity at /usr/lib/os-release and Arch's /etc/os-release resolves to that path.
- A later ISO run #281 exposed a second source regression: the SDDM live-session drop-in referenced by the validation workflow was absent from the overlay. Restored the drop-in without the blocking ln step, retaining only live-account preparation and live PAM policy installation.
- Added workflow regression checks to verify both os-release identity files and reject reintroduction of the runtime symlink mutation.
- Commits: 43d089e (restore safe SDDM drop-in) and 01d9448 (workflow regression checks). Fresh ISO build should trigger on push; BIOS and UEFI results are pending and no boot pass is claimed yet.

## 2026-12-31 engineering update

### Draft PR #11 — MineDE frontend/backend modularization
- Branch: `minede-frontend-foundation`, based on `archiso-integration`.
- Extracted the nine-slot QML hotbar to `MineHotbar.qml` and introduced `MineTheme.qml` design tokens.
- Extracted freedesktop application discovery from `ShellBridge` into the C++20 `ApplicationCatalog` component.
- Added regression coverage for user-over-system precedence, hidden and NoDisplay entries, non-application entries and display-name sorting.
- GitHub Actions run #52892312772 passed: CMake/Ninja build, service bridge integration tests, application catalog tests and desktop static source checks.
- This is an incremental foundation; the broader system-service adapter, session supervisor, accessibility, multi-monitor and full app-suite work remains pending.

### Draft PR #12 — Arch filesystem os-release collision
- Branch: `fix/archiso-os-release-overlay`, based on `archiso-integration`.
- Removed the pre-package `/usr/lib/os-release` overlay that collided with Arch's `filesystem` package.
- Added a pacman post-transaction hook to replace the `/etc/os-release` symlink with the MineLinux release override after the filesystem package transaction.
- Added source checks and a generated-live-rootfs assertion.
- Source validation passed in run #52894248528; its Archiso build is still running. The older PR #11 ISO build #52894399179 failed at package installation because the base integration branch still contains the conflicting `/usr/lib/os-release` overlay; that is the issue being repaired in PR #12. The same-repository PR workflow now dispatches BIOS/UEFI validation after a successful artifact upload.
- No ISO build, BIOS/UEFI boot, installation or release qualification is claimed yet.

### Architecture boundary
- Production MineLinux remains Qt 6/QML + C++20 with the approved Wayland/labwc stack.
- Rust is not introduced into the production repository.
- Blood work is isolated in `MineLinux/ML-Experimental`; no Blood dependency is added to the production OS.

## 2026-12-31 — Application catalog hardening

- Added the same conservative desktop-entry ID allowlist to the C++20 ApplicationCatalog that is being evaluated separately in ML-Experimental/Blood.
- Invalid whitespace, command-like and overlong IDs are rejected before reaching QML.
- Added regression fixtures for hidden user overrides masking system entries, nameless entries and invalid IDs.
- Synced minede-frontend-foundation with the latest archiso-integration documentation changes using a two-parent merge commit; PR #11 is now conflict-free. No history was rewritten and the PR remains draft.
- Fresh desktop CI run #52893973614 passed: CMake/Ninja build, service bridge and command-safety tests, application catalog tests (including the new unsafe-ID and hidden-override cases), labwc recovery, Mine Welcome, asset checks, ISO path safety, offscreen shell, package build/install and SDDM greeter smoke all passed.
- No Rust or Blood code has been added to the production repository.

### PR #11 / PR #12 integration and live boot repair — 2026-12-31
- PR #12's Arch filesystem/os-release fix is now integrated into the PR #11 frontend branch, preserving the ApplicationCatalog build/test step.
- The old PR #12 BIOS and UEFI checks (#52896267062 and #52896269184) reached the greeter and passed ISO SHA-256 verification, but did not enter Mine Welcome; both are failed validation, not passes.
- Evidence-based corrections applied: route Enter from the selected `mine-live` account to the dedicated live-session button; defer initial live-button focus with `Qt.callLater`; order the live health-check service after SDDM startup.
- New desktop CI #52897455393 and combined ISO build #52897455399 are in progress. BIOS and UEFI must be rerun from the new combined ISO before advancing to Calamares.

### CI cache archive and UEFI boot failures — 2026-12-31
- Root cause of `/usr/bin/tar` exit code 2 in ISO run #52897615896: root-owned/inaccessible pacman cache files on a host bind mount. Fixed by restoring runner UID/GID ownership via a container EXIT trap (commit `011c52338148e472d51c58f41195ba0da9d8dd62ac5d5bc2c3f1107ecef293f6`). Awaiting a fresh run to verify cache save.
- UEFI validation #52899661664 failed after SHA-256 verification because no graphical greeter appeared within five minutes. Captured framebuffer is black; firmware boot menu appeared and then no further serial output. Not a pass.
- UEFI diagnostics artifact uploaded successfully. QEMU SIGTERM is cleanup after the smoke test aborts.
- BIOS validation #52899659585 had not completed at documentation time.


## 2026-12-31 — Boot-test and CI cache remediation in progress

- Confirmed BIOS run [#52899659585](https://github.com/MineLinux/Mine-Linux/actions/runs/52899659585) failed after reaching SDDM; captured screenshots proved the live-session action had not been activated. QEMU smoke test now explicitly selects **Try MineLinux (Live)** with Shift+Tab + Enter and removes stale screenshot/OCR outputs before checking Mine Welcome.
- Added runner-ownership restoration for the pacman cache after the root-run Arch build container, to prevent the Actions cache post-job tar step from failing on root-owned cache paths.
- Commits: `1a166dc` (QEMU live-session selection), `eea3331` (cache ownership restoration). Revalidation is queued; do not mark BIOS/UEFI or cache-save checks passed until fresh workflow results confirm them.


## 2026-12-31 — UEFI health-check correction pending revalidation

- UEFI diagnostics from run [#52904163382](https://github.com/MineLinux/Mine-Linux/actions/runs/52904163382) prove the live session and Mine Welcome screen appeared. Guest health still failed on BlueZ service state and a PolicyKit test launched outside the active logind session.
- Health-check now starts/waits for BlueZ and records detailed service diagnostics on failure. It validates Mine Welcome helper arguments and installed PolicyKit action without incorrectly invoking `pkexec` from an inactive system-service context. GUI-originated PolicyKit authorization is still not qualified.
- Commits `ffeb51f` and `72df96c`. Combined ISO workflow #52905103972 is queued. Do not mark BIOS/UEFI or cache archive checks passed until fresh runs finish.


## 2026-12-31 — QEMU Bluetooth capability-aware health gate

- BIOS QEMU run #52906972964 (job 163795014460) verified the ISO SHA-256 and reached the live-boot health check, but reported bluetooth.service inactive.
- Serial diagnostics identify the exact cause: Arch's BlueZ unit has ConditionPathIsDirectory=/sys/class/bluetooth; the QEMU guest exposes no Bluetooth controller, so systemd correctly skips bluetoothd. The unit reported inactive (dead), Result=success, ExecMainStatus=0. This is not a BlueZ daemon crash.
- Updated the health gate to distinguish controller absence from service failure. Without a controller, it verifies that /usr/lib/bluetooth/bluetoothd exists and bluetooth.service is enabled, then records an explicit no-controller skip. When /sys/class/bluetooth exists, the check still starts BlueZ and requires it to become active; failure emits unit/journal diagnostics and fails the gate.
- Added source assertions to the desktop static check for both paths. Shell syntax and CI validation remain pending on the new commit.
- This QEMU case does not validate Bluetooth radio operation or pairing; physical hardware or a VM exposing a Bluetooth controller is still required for that qualification.
