# MineLinux Build Log

Append chronological entries. Record exact commands, environment, exit status, relevant log excerpts, commit/artifact identifiers. Never record credentials or private user data.

## 2026-12-28 — Documentation baseline
- Repository: MineLinux/Mine-Linux
- Branch: planning
- Change: project blueprint, architecture, feature specs, build/release, security, testing, status and licensing docs.
- License reference: previous repository README declares GPL-3.0-or-later; its LICENSE contains GNU GPL v3 text. The same license text is copied here.
- Build/test: no OS build was run; documentation-only change.
- Result: GitHub recursive tree verification passed; all 17 expected Markdown/documentation/license paths exist. LICENSE length matches the previous repository's 35,129-byte file. No OS build was run.

## 2026-12-28 — Desktop strategy and Archiso plan
- Added the user's OS UI development guide as documentation/design/HOW_TO_DEVELOP_AN_OS_UI.md.
- Added approved custom Qt 6/QML + Wayland + labwc desktop strategy; KDE libraries may be selectively reused, but Plasma is not the desktop.
- Added an Archiso-source-based ISO build plan with careful user-facing MineLinux rebranding while preserving upstream attribution and technical provenance.
- Clarified planning is a reference-only branch and is not intended to merge. No additional branch was created. No Archiso build was started.

## 2026-12-28 — Custom desktop first build
- Added the first Qt 6/QML desktop shell client for labwc, including a full-screen surface, bottom nine-slot launcher bar, hover labels, basic app launcher/search, and validated gtk-launch calls.
- GitHub Actions run 52317704849 passed: CMake configure, all 23 Ninja build steps, executable link, and static source checks.
- Qt emitted non-fatal QTP0001/QTP0004 policy warnings.
- ISO integration identified and fixed a PKGBUILD source-directory overlap; package integration awaits a successful ISO build.
- No live Wayland/labwc session test has been performed. Authentic Minecraft texture assets are still not included pending verified redistribution rights.

## 2026-12-28 — QML runtime smoke and package build passed
- GitHub Actions run 52319228877 passed in Arch Linux.
- CMake configured cleanly; all 23 Ninja build steps completed.
- Static source checks passed.
- The executable started and remained alive for the five-second Qt offscreen/software-renderer smoke test.
- makepkg successfully produced minelinux-shell and its automatically generated debug package as an unprivileged user.
- This validates compilation, QML module loading in offscreen mode, and package creation; it does not validate a real labwc/Wayland session or visual behavior.

## 2026-12-29 — Desktop frontend expansion
- Added MineWelcome.qml: first-run language, keyboard and timezone preference selection with saved progress and a persistent completion gate.
- Added MineSettings.qml: searchable categories and shared, locally persisted wallpaper/date preferences applied immediately by the shell.
- Reworked Main.qml to integrate the wizard/settings hub, launcher actions, installed-app discovery, local clock and visible launch-failure feedback.
- Added ShellBridge discovery of installed .desktop entries, normalized desktop-file IDs for gtk-launch, and respected hidden per-user overrides.
- Added MineMonitor.qml and read-only live CPU utilisation, logical core count, physical memory usage and uptime from Linux /proc files.
- Added MineNotes.qml with local automatic persistence; cloud sync is not enabled.
- Added labwc autostart recovery terminal behavior if the shell exits or cannot start.
- Registered monitor and notes components in CMake, set QTP0001 explicitly and bumped the Arch package to 0.5.1.
- GitHub Actions run #61 / 52488560566 passed commit 1bbdee7 (package 0.5.0): CMake generated and compiled 31 Ninja steps; all five QML components compiled; static source checks passed; five-second offscreen Qt/QML smoke test passed; makepkg produced minelinux-shell and debug packages successfully.
- Recovery startup, QTP0001 policy and package 0.5.1 were committed after run #61; their CI result is pending.
- No live Wayland/labwc visual session test has been performed.

## 2026-12-29 — Real desktop system service integration (0.6.0)
- Added an asynchronous QProcess-backed system service layer to ShellBridge with bounded command execution and explicit unavailable/error reporting.
- Integrated NetworkManager status and Wi-Fi radio enable/disable controls using nmcli.
- Integrated PipeWire/WirePlumber default output status, mute/unmute and volume setting using wpctl. Volume is applied after slider release to avoid spawning a process for every drag event.
- Integrated BlueZ controller status and Bluetooth power controls using bluetoothctl.
- Integrated read-only Wayland display output discovery using wlr-randr. Display power/resolution/scale controls are intentionally withheld until output-selection safeguards are implemented.
- Added compact command-availability indicators to the desktop status area and connected Mine Settings to the shared ShellBridge service state.
- Added runtime dependencies: networkmanager, pipewire, wireplumber, bluez-utils and wlr-randr. Bumped desktop package/CMake version to 0.6.0.
- Added CI source assertions for the service APIs, settings panels and dependencies. Corrected the NetworkManager field selection to supported WIFI,STATE general fields.
- Tests: pending fresh GitHub Actions run for this commit. No live hardware or Wayland service tests have been run.

## 2026-12-29 — Structured service integration and safe device/display controls (0.7.0)
- Replaced plain command-output service status with structured Qt state maps and dedicated properties for audio, saved network profiles, Bluetooth devices and display outputs.
- Added current PipeWire default-output volume/mute parsing and live slider initialization.
- Added saved NetworkManager profile listing and UUID-validated connection activation.
- Added BlueZ device discovery (bounded 15 seconds), pairing, connecting and disconnecting with strict MAC address validation.
- Added per-output wlr-randr mode/scale selection with a 15-second confirm-or-rollback safety window.
- Added a C++ integration test executable with mocked command tools and a shell harness checking structured parsing and command arguments.
- Added a headless labwc + Qt Wayland smoke test to the Arch CI workflow.
- Bumped package version to 0.7.0.
- Initial CI run #103 / 52493222469 failed during compilation: service test source included ShellBridge.h but its CMake target lacked the desktop/src include path. The main shell target compiled; downstream tests did not run.
- Corrective CMake change adds desktop/src to the service test target include directories. A fresh CI run is required; no successful validation is claimed yet.

## 2026-12-29 — Desktop CI compositor execution failure and corrective attempt
- GitHub Actions run #107 / `52498329775` tested commit `d93cdba` and failed in the headless labwc stage.
- Verified from the job log: Arch package installation completed; CMake configured; all 36 Ninja build steps compiled and linked; mocked service bridge integration passed; service command safety checks passed.
- First failing operation: executing `/usr/sbin/labwc` returned `Operation not permitted` (exit 126). Diagnostics showed a regular x86-64 ELF executable with mode 0755 on the container overlay filesystem; the mount options did not include `noexec`. The log does not establish a MineLinux compositor or QML defect.
- Corrective attempt: commit `d427921` updates the headless smoke script to invoke the installed labwc ELF through its declared dynamic loader, avoiding a direct execve of the labwc file without relaxing container security. Commit `f5846df` removes the earlier direct `labwc --version` diagnostic from the workflow so the test can exercise this path.
- Run #108 / `52498728094` tested the intermediate commit but still hit the old workflow's direct `labwc --version` diagnostic; it did not evaluate the loader workaround.
- Run #109 / `52498732751` successfully launched labwc through its ELF interpreter and initialized its headless output, but the smoke test expected a preselected socket name while labwc created `wayland-0`.
- Commit `dae5e680d9afe9af068c2e0aa408a4faf9adf44ae50106cd3d7c4d855407f642` unsets WAYLAND_DISPLAY before launching labwc and discovers the compositor-created `wayland-*` socket dynamically.

## 2026-12-29 — Desktop CI 0.7.0 fully passed
- Workflow run #110 / `52499543207`, tested exact commit `dae5e680d9afe9af068c2e0aa408a4faf9adf44ae50106cd3d7c4d855407f642`: **success**.
- Environment: GitHub Actions Ubuntu runner with an `archlinux:base-devel` container; installed current Arch Qt 6, labwc and supporting packages.
- CMake configured and all 36 Ninja build/link steps passed for `minelinux-shell` and `minelinux-service-bridge-test`.
- Mocked service bridge integration tests passed.
- Service command safety checks passed.
- labwc 0.20.3 started via its ELF interpreter, created `wayland-0`, and the MineLinux shell remained alive in the headless Wayland session.
- labwc autostart recovery tests passed.
- Desktop static source checks passed.
- Five-second offscreen Qt shell smoke test passed.
- Unprivileged Arch `makepkg` completed successfully and produced `minelinux-shell 0.7.0-1` and its debug package.
- This is verified desktop CI evidence only. It does not establish physical hardware compatibility, an Archiso build, UEFI boot, SDDM integration, Calamares installation, installed-system boot, or ISO release qualification.
- Main branch was not modified or merged.


## 2026-12-29 — Custom SDDM theme and ISO integration planning

- Added `desktop/sddm-theme/metadata.desktop`, `theme.conf`, `Main.qml` and
  a validation/readme document. The theme uses original geometric artwork and
  SDDM/PAM authentication; no Minecraft textures, fonts, logos or sounds are
  bundled.
- Updated `desktop/PKGBUILD` to package the theme and select it as the SDDM
  theme. Package release is now 0.7.0-2.
- Updated `.github/workflows/desktop-ci.yml` to run for
  `archiso-integration`, install SDDM and lint the greeter QML.
- Triggered CI runs #111 (`52501385117`) and #112 (`52501410710`). Both were
  still running/queued when this entry was written; no pass is claimed.
- Inspected the official Archiso releng profile at commit
  `8e3ead17e1e5cfde503534d23be918b8787d3dd3`. Confirmed the profile uses
  `profiledef.sh`, `packages.x86_64`, `pacman.conf`, airootfs overlays,
  syslinux and systemd-boot configurations. This upstream revision is
  documented in `iso/README.md`.
- The MineLinux Archiso profile and ISO workflow remain pending. No ISO was
  built. No installer is integrated and no Install boot option may be shown.


## 2026-12-29 — SDDM greeter validation and Archiso workflow (in progress)

- Initial CI runs #111 and #112 failed at the QML lint stage with
  `qmllint: command not found`. The build logs showed the desktop compile,
  mocked service tests, labwc session smoke, recovery checks and source checks
  completed before the missing command stopped the job.
- Runs #113 and #115 repeated that same pre-fix workflow and failure. The
  correct Arch Linux Qt 6 QML lint executable is
  `/usr/lib/qt6/bin/qmllint`, supplied by `qt6-declarative`; both desktop
  and ISO workflows now call it by absolute path.
- Added `QtVersion=6` to the SDDM theme metadata. SDDM otherwise can select its
  Qt 5 greeter binary even when the theme is intended for Qt 6.
- Added an Xvfb runtime test using `sddm-greeter-qt6 --test-mode`, and changed
  CI to install the built MineLinux package before previewing the installed
  theme. It verifies the theme config and Wayland session file as well.
- The theme now exposes user and session selectors and the explicit live
  session action. It delegates ordinary authentication to SDDM/PAM.
- Added a live-only `mine-live` account. It is non-root, not in wheel, and
  receives no sudo rights. A PAM rule bypasses password auth only for that
  exact account; all other accounts use Arch `system-login`.
- Corrected the PAM overlay installation order by using an SDDM systemd
  `ExecStartPre` drop-in to apply the staged policy after the SDDM package is
  installed.
- Added an Archiso profile build script and workflow pinned to upstream Archiso
  commit `8e3ead17e1e5cfde503534d23be918b8787d3dd3`. The workflow builds the
  desktop package, stages it in a temporary local pacman repository, builds
  the live ISO, verifies SHA-256 and El Torito metadata, and retains artifacts
  for one day.
- The profile removes `archinstall` and does not include Calamares. It has
  only a MineLinux Live Environment boot option; no Install option is exposed.
- Current workflow runs #125 (desktop package/greeter validation) and #20
  (Archiso ISO build) were still in progress at the time of this log entry.
  No successful SDDM runtime test or ISO build is claimed.


## 2026-12-29 — CI results and mkarchiso epoch fix

- Desktop CI run #125 passed. The installed `minelinux-shell 0.7.0-3`
  package selected the custom SDDM theme and installed the Wayland session
  entry. `sddm-greeter-qt6 --test-mode` loaded the installed theme under Xvfb.
  Service bridge, command safety, labwc recovery and static checks passed.
- QML lint reported expected unqualified-access warnings for SDDM context
  properties (`sddm`, `userModel`, `sessionModel`); no QML errors were
  reported and the test job succeeded.
- Archiso run #20 and the pre-fix run #23 reached mkarchiso but failed at
  `/usr/sbin/mkarchiso: line 1753: printf: : invalid number`. Root cause:
  GitHub Actions passed an empty `SOURCE_DATE_EPOCH` into the Arch container.
- Fixed both the reusable build script (numeric fallback) and workflow
  (commit timestamp for push builds, current epoch for manual dispatch).
- Added a QEMU smoke script for BIOS and UEFI. It checks the SDDM greeter,
  triggers the explicit live-session action and verifies Mine Welcome. The
  latest ISO workflow run #27 was pending when this log was updated; no ISO
  build or QEMU pass is claimed yet.


## 2026-12-29 — Follow-up CI and QEMU test integration

- Desktop CI run #126 passed after the normal login action was corrected to
  use the selected session index from the SDDM session selector. The installed
  package and Qt 6 greeter preview passed.
- Run #25 repeated the old `SOURCE_DATE_EPOCH` failure because it was queued
  from the pre-fix workflow revision. The reusable build script and workflow
  were updated afterward to always supply a numeric epoch.
- Added BIOS and UEFI QEMU smoke tests. The test polls screenshots until it
  detects the MineLinux SDDM greeter, sends keyboard input to choose the
  explicit live-session action, then checks for the Mine Welcome first-run
  screen. QEMU diagnostics are retained for one day if validation fails.
- Added English and orientation Tesseract data for OCR and enabled the
  PipeWire PulseAudio socket for compatibility with desktop applications.
- ISO workflow run #30 is in progress; no ISO build, checksum or QEMU success
  is claimed yet.


## 2026-12-29 — Pinned Archiso toolchain and package snapshot

- Confirmed the selected upstream Archiso source revision corresponds to
  package version `92-1`, built on 2026-10-31. The workflow now asserts
  `pacman -Q archiso` is exactly `92-1`.
- The workflow sets `SOURCE_DATE_EPOCH` from the source commit timestamp and
  pins the build-container mirrorlist and generated profile to the same ALA
  snapshot, `2026/12/27`.
- The generated profile's `pacman.conf` uses the same snapshot URL for core
  and extra, so the live ISO package set is not taken from a moving mirror.
- The ISO version and volume label are derived from the source epoch. The build
  manifest records the snapshot date and installed package manifest.
- This makes the package/tool inputs stable for a given commit; two independent
  builds still must be compared before claiming bit-for-bit reproducibility.


## 2026-12-29 — Current snapshot-pinned ISO validation

- Run #30 was cancelled when the newer workflow revision superseded it.
- Run #53 (`52505393894`) is the active end-to-end ISO attempt. It validates
  the pinned Archiso 92-1 tool package, commit-date ALA snapshot, ISO package
  manifest, SHA-256, El Torito metadata, BIOS and UEFI QEMU boot, custom SDDM
  greeter, explicit live login and Mine Welcome. Results are pending.


## 2026-12-29 — ALA snapshot availability fix

- ISO run #53 failed at pacman database synchronization with HTTP 404 for
  `core.db` and `extra.db`: the daily ALA snapshot for 2026/12/29 was not yet
  published.
- The ALA index showed the latest available repository snapshot was
  2026/12/27. The workflow now pins both the container and profile to that
  exact snapshot rather than deriving a not-yet-published date from the
  commit timestamp.
- `SOURCE_DATE_EPOCH` remains commit-derived for ISO metadata; package
  repository selection is now a separate explicit fixed input.


## 2026-12-29 — Workflow shell quoting and duplicate-step correction

- Run #58 successfully synchronized package databases from the pinned
  2026/12/27 ALA snapshot and downloaded/installed Archiso `92-1`.
- It then failed because an `awk '{print $2}'` expression was nested inside
  a single-quoted `bash -euc` command, terminating the outer command string.
  Replaced it with `pacman -Q archiso | grep -qx "archiso 92-1"`.
- The workflow file had also accumulated duplicated artifact steps during
  iterative edits. Rewrote the workflow from a clean, single copy and verified
  the resulting file has one diagnostics upload and one success-only ISO
  upload.
- Run #59 was cancelled by the workflow rewrite; run #60 was active and #61
  queued when this entry was recorded.


## 2026-12-29 — Live graphics and Vulkan packages

- Added `mesa`, `vulkan-icd-loader`, `vulkan-radeon`, `vulkan-intel`,
  `vulkan-nouveau`, `vulkan-virtio`, `vulkan-swrast` and
  `vulkan-mesa-implicit-layers` to the live ISO profile.
- The packages cover OpenGL, common open-source AMD/Intel/Nouveau Vulkan
  drivers, Virtio-GPU for QEMU, and software Vulkan fallback.
- ISO run #62 is validating the expanded package profile and the BIOS/UEFI
  live-session path.


## 2026-12-29 — QEMU monitor input correction

- Auditing the QEMU script found the screenshot commands used unidirectional
  `socat -u`, but the keyboard `sendkey` command still used bidirectional
  `socat`. A persistent QEMU monitor socket could therefore block the test.
- Corrected every monitor send to use `socat -u` and tightened greeter
  detection to unique MineLinux text (`Try MineLinux` or `Enter world`),
  excluding generic password prompts that could appear in a fallback theme.
- Run #62 was superseded; run #63 is queued with this correction.


## 2026-12-29 — QEMU monitor fix and latest ISO attempt

- Run #61 was superseded by the graphics-driver update; run #62 was
  superseded by QEMU smoke-test changes. Neither is counted as a validation
  result.
- Inspection of the QEMU test source found doubled backslashes in monitor
  commands and a line continuation. Corrected them so `printf` emits actual
  newline-delimited QEMU monitor commands and the keyboard command remains a
  single shell pipeline.
- Tightened greeter OCR detection to require the actual live-session or login
  text rather than the generic MineLinux product name.
- Run #64 (ID `52507668271`) is executing the current ISO build, checksum,
  El Torito, BIOS boot and UEFI boot checks. No ISO build or boot pass is
  claimed until the workflow finishes and the artifact is uploaded.


## 2026-12-29 — QEMU monitor command timeout

- Added `timeout 5s` around every unidirectional QEMU monitor socket send.
  This bounds connection and command delivery independently of the existing
  finite boot-screen polling loops.
- Run #64 (`52507668271`) was cancelled by the newer QEMU script revision.
  Run #65 (`52509120970`) was queued with the timeout fix.


## 2026-12-29 — Installer guard diagnosis and correction (runs #65–#68)

- Run #65 / 52509120970 completed the Archiso build, generated the 2026.12.29 x86_64 ISO and verified its SHA-256 checksum. It then failed the installer guard before QEMU. The previous recursive regular-expression scan was too broad for upstream releng boot configuration text and produced a false positive; the workflow did not reach BIOS/UEFI boot validation.
- Run #66 / 52512031053 did not reach ISO generation. bash -n failed on iso/build-iso.sh line 180 because the first corrective edit had malformed quoting/newline content and left duplicated fragments in the script tail.
- Replaced the complete script tail with a clean guard: exact whole-line package checks for archinstall and calamares, plus boot-menu directive checks for an explicit Install MineLinux action or Calamares. The upstream generic “install medium” wording is not treated as an installer selection.
- Local bash -n and positive/negative guard tests passed: a normal MineLinux Live Environment label is accepted; an explicit Install MineLinux menu label is rejected.
- Commit e1a3a3890218102009cee073e75c0d05d6feb5f17f1230691c51cd109dd0409c triggered run #68 / 52513200691. It was in progress when this entry was written. No BIOS/UEFI QEMU or ISO release validation is claimed yet.


## 2026-12-29 — Archiso workflow #68 diagnosis and follow-up fixes

- Workflow run #68 (52513200691) built the ISO and passed SHA-256 verification, but BIOS QEMU validation failed after the greeter because the live-session action was not activated. The saved QEMU desktop capture was still the SDDM greeter; this was an input/focus failure, not evidence that Mine Welcome itself crashed.
- The SDDM theme now focuses the explicit, unprivileged Try MineLinux (Live) action on completion. The QEMU smoke test sends a separate held Enter event instead of relying on a brittle three-Tab sequence.
- Added desktop/scripts/mine-update and install it as executable /usr/bin/mine-update in the live root filesystem. The command separates update checking from applying, requests polkit authorization, respects pacman's lock, serializes Mine Update operations, preserves package signature verification and pacman's interactive transaction confirmation, and logs to /var/log/mine-update.log.
- The generated live pacman configuration explicitly enables core, extra and multilib, all against the pinned archive snapshot. The CI-only minelinux-local repository is removed from the live system after installing the MineLinux shell package.
- Added build-time checks for the live repositories and preinstalled command; CI now runs bash -n and the Mine Update help smoke check.
- These changes are committed on archiso-integration; the next Actions run must still pass BIOS and UEFI QEMU before an ISO artifact can be accepted. No ISO is declared complete yet.

- Follow-up packaging refinement: Mine Update is now the canonical desktop package payload at desktop/scripts/mine-update, installed by minelinux-shell 0.7.0-6. This makes it part of both the live ISO and the eventual installed system instead of being a live-image-only overlay command.


## 2026-12-29 — Follow-up CI corrections

- Runs 52519242644 and 52519537855 exposed a malformed multilib-enablement sed expression in the outer quoted Arch container command. Replaced it with a guarded printf append of the multilib repository section, then corrected newline escaping. The workflow now verifies core, extra and multilib are enabled in the build container.
- The build profile uses the pinned Arch Linux Archive snapshot, but the finalized live pacman.conf is restored to /etc/pacman.d/mirrorlist for core, extra and multilib. This keeps Mine Update on Arch's rolling stream rather than freezing the installed/live system at the build snapshot. The temporary local repository is removed from the live config.
- Removed upstream boot help text that incorrectly said MineLinux could be installed; the pre-installer ISO now describes trying the live session and has an explicit check against advertising an unavailable installer.
- Desktop CI run 52519938305 successfully compiled the shell and created package 0.7.0-6, but its package-discovery check still searched for 0.7.0-3. Updated desktop CI to expect 0.7.0-6 and to verify that /usr/bin/mine-update is present and its help command runs.
- Follow-up Archiso run 52520354432 is in progress. The full QEMU BIOS/UEFI and Mine Welcome checks remain pending; no release ISO is declared complete.


## 2026-12-29 — Archive transfer timeout diagnosis

- Workflow #52520354432 progressed through source/package checks but failed while downloading pinned Arch packages: archive.archlinux.org reported transfers below 1 byte/sec for 10 seconds. The package transaction then aborted; this was a network low-speed timeout, not a missing package or build-script error.
- Added build-only pacman settings to both the container and Archiso profile: DisableDownloadTimeout and ParallelDownloads = 2. The settings are removed from the finalized live system so users retain normal runtime transfer behavior.
- Added a local transformation test proving the finalized pacman.conf has core, extra and multilib using /etc/pacman.d/mirrorlist, and contains neither the CI local repository nor the build snapshot pin.
- Workflow #52520769869 is running with these changes. BIOS/UEFI and Mine Welcome remain unverified until it completes.

- Desktop CI run 52520533453 passed after updating its package glob to 0.7.0-6. It compiled the Qt shell, ran source/session/greeter smoke checks, built the Arch package, installed it in the CI container and verified the packaged /usr/bin/mine-update help command.

- Workflow #52520769869 then exposed leftover duplicate fragments in the ISO script tail (Bash syntax error at line 261). Replaced the complete tail from AIROOTFS validation through final checksum/installer checks, rather than patching individual fragments. The new block also verifies that the final standard mirrorlist file exists and is non-empty.
- Workflow #52521291542 has started against the clean tail and mirrorlist check; it is currently in progress.


## 2026-12-29 — ISO repository configuration rework

- Run #52521291542 failed at Bash parsing (line 245) because earlier edits had left duplicated fragments in the validation tail. The immediate syntax error was corrected by replacing the complete tail, not layering further partial edits.
- Review then found a more important correctness defect: the previous script changed the staged live rootfs pacman.conf after mkarchiso had already created the ISO. That could make checks pass without changing the actual ISO. The build now generates the runtime pacman.conf in the Archiso airootfs overlay BEFORE mkarchiso runs, and post-build logic only validates the result.
- Build-time package downloads remain pinned to Arch Linux Archive snapshot 2026/12/27. Runtime core, extra and multilib use /etc/pacman.d/mirrorlist. Added pacman-mirrorlist to the live package manifest.
- Added validation that all three runtime repository sections include the mirrorlist, that build snapshot/local repository URLs are absent, and that the generated live config matches the approved overlay.
- Confirmed the Mine Update script at desktop/scripts/mine-update: it checks core/extra/multilib, uses pkexec for privileged operations, pacman signature checks and transaction confirmation, a separate flock lock, respects /var/lib/pacman/db.lck, and logs to /var/log/mine-update.log. Desktop CI run #52520533453 passed package build/install and the packaged mine-update --help check.
- The reworked ISO workflow has not yet completed. No ISO is declared complete until its checksum, BIOS/UEFI QEMU boot and Mine Welcome checks pass.


## 2026-12-29 — ISO workflow #52530937813 failure and fix

- The ISO build failed after desktop package compilation at `iso/build-iso.sh:215`: `syntax error near unexpected token '}'`.
- Root cause: three `if ...; then` blocks in the post-build validation tail were incorrectly closed with `}` instead of `fi` (the pacman.conf comparison, build-only URL guard, and package database check). This was a real shell syntax defect, not an Archiso or repository failure.
- Corrected all three terminators on `archiso-integration` in commit `0597e50cc85301cb9659a8e4ef180171d202ebec0481e4ae34f377919dc6d689`.
- Latest retry: workflow #52533784560, queued at time of recording. The workflow includes a Bash syntax check for the ISO builder; its outcome remains pending.


## 2026-12-29 — Upstream installer wording corrected

- Workflow #52533784560 successfully built a 1.5 GiB ISO and verified its SHA-256, then failed the no-installer guard. The exact false positive was upstream Archiso's stock syslinux help text: "It allows you to install MineLinux or perform system maintenance with speech feedback." This was inherited explanatory text, not a real MineLinux installer, but the stock menu also still used "Arch Linux install medium" labels.
- Corrected the underlying UX rather than weakening the check: rebranded the BIOS/syslinux menu labels and help text to "MineLinux Live Environment"; rebranded UEFI systemd-boot entry titles too. The installer guard now inspects actual boot-menu directives only, rather than arbitrary explanatory text.
- Change committed as `fbe99e5f8ac53e39f2813a88ed8c3195f50ee5db35a158d69e07abf6d466d032`.
- Workflow #52537447442 is running against this commit. Its build, checksum, BIOS/UEFI QEMU and first-boot checks remain pending.


## 2026-12-29 — Modular ISO workflow

- Replaced the single long Archiso job with independently rerunnable jobs: `source-check`, `build-iso`, `qemu-bios`, `qemu-uefi`, and `publish-validated`.
- Source/shell checks run first and finish quickly. Desktop compilation/package creation and Archiso generation remain in one build job to avoid transferring an intermediate package and duplicating heavyweight Arch container setup.
- ISO plus manifests are uploaded as a one-day checkpoint artifact after the build. BIOS and UEFI QEMU jobs download that exact checkpoint and run in parallel; GitHub's "Re-run failed jobs" can rerun a failed boot job without rebuilding the ISO.
- Final validated artifact publication depends on both independent boot jobs succeeding and verifies all greeter/desktop OCR diagnostic outputs.
- Removed QEMU execution from the heavyweight Docker build job. Added portable relative-path SHA-256 manifests so checks work after artifact download on another runner.
- Workflow modules: push, source-check, build-iso, qemu-bios, qemu-uefi, publish-validated.
- Workflow syntax/runtime validation is pending on the next Actions run. Earlier monolithic workflow remains historical; no release has been published.


## 2026-12-29 — QEMU boot-test diagnosis, repository checks and no-cancel policy

- Inspected failed modular run #52539123502 and downloaded its BIOS diagnostics. The serial log proves the BIOS menu loaded the MineLinux entry and started loading the kernel/initramfs; the captured VNC framebuffer was entirely black. The test had used QEMU virtio VGA, which did not produce a usable framebuffer in this runner. Changed smoke-test VGA to standard VGA so the graphical greeter can be captured.
- UEFI test failure was a hard-coded firmware path: the script searched only `/usr/share/edk2/x64`, while Ubuntu's OVMF package uses `/usr/share/OVMF`. Firmware discovery now searches common OVMF/edk2 directories and common CODE/VARS filenames.
- Removed the workflow concurrency group entirely. New commits no longer cancel active or queued runs through this workflow's concurrency policy.
- The ISO build already enabled the stable Arch repositories `core`, `extra`, and `multilib`. Strengthened build-time validation to verify all three in the live-image pacman configuration and verify `pacman-mirrorlist` is in the package manifest. The live configuration uses `Include = /etc/pacman.d/mirrorlist` for those repositories; the build snapshot URLs are not embedded into the installed live configuration.
- Changes: QEMU smoke-test commit `8613801`, no-cancel workflow commit `68ffedd`, live repository validation commit `52001cf`.
- Latest run #52543875020 was queued at recording time. A prior run #52543865725 was already in progress and was not cancelled. BIOS/UEFI greeter validation and final artifact publication remain unverified.


## 2026-12-29 — BIOS live-session login and Mine Welcome detection

- Inspected BIOS diagnostics from run #52543875020, including both PPM framebuffer captures and OCR output. The screenshot at the end of the test still showed the SDDM login screen; it had not entered labwc. The prior smoke test's OCR gate was too permissive because it treated the text "Try MineLinux (Live)" on the greeter as sufficient proof that the greeter was ready, then sent Enter and never verified that the live action was actually activated.
- Tightened greeter detection to require the heading, live action and normal login action together. Replaced the ambiguous Enter key with a QEMU mouse click on the visible "Try MineLinux (Live)" button, then retained the separate Mine Welcome OCR gate. This tests the actual live action rather than assuming keyboard focus.
- Strengthened live-user preparation: systemd-sysusers now explicitly creates the live user's home directory, and the SDDM service pre-start ensures the account and private home exist before authentication.
- Commits: smoke-test click and strict OCR `476b067`; sysusers home `1bedb91`; SDDM preflight `0cee3af`.
- Latest run #52549233158 passed source validation; ISO build is queued. The BIOS live login and Mine Welcome test are not yet verified on this new ISO.


## 2026-12-29 — QEMU PipeWire host warning correction

- Latest QEMU smoke-test source did not include an audio-disable option, allowing QEMU to probe the GitHub runner's host PipeWire backend and emit missing `client.conf` warnings.
- Added `-audio none` to the shared BIOS/UEFI QEMU argument array. This prevents QEMU from initializing a host audio backend in visual-only boot tests; it does not disable PipeWire in the MineLinux guest.
- Added source-validation guard requiring `-audio none` in `iso/qemu-smoke.sh`.
- Commits: `2799a80` (QEMU audio disabled), `b72c591` (CI guard).
- Static source inspection confirms the option is present for both BIOS and UEFI runs. No claim is made that the warning is absent from a completed run until the triggered CI job's logs are inspected.


## 2026-12-30 — Desktop, package and ISO hardening

### CI dependency failures

- Desktop CI and ISO CI initially failed at `makepkg` because the container did not install all declared MineDE runtime dependencies: `foot`, `networkmanager`, `pipewire`, `wireplumber`, `bluez-utils` and `wlr-randr`. Added the complete dependency set to both workflows and added `kbd` for first-run keyboard configuration.
- A C++ compile failed because `QFileInfo::isExecutable` was called as a static method. Corrected it to `QFileInfo(helper).isExecutable()`.
- Desktop package validation still searched for `minelinux-shell-0.7.0-6` after the package release changed. Replaced the hardcoded pkgrel glob with validated package discovery.
- ISO package staging originally copied the debug package as well as the runtime package. It now stages only the selected non-debug package.
- Archiso reported a package file conflict for `/etc/sddm.conf.d/10-minelinux-theme.conf`. Removed the duplicate rootfs overlay copy; the MineDE package is the single owner of this file.
- A workflow YAML indentation error was introduced while adding systemd unit verification. Corrected the indentation and kept `systemd-analyze verify` inside the Arch build container.

### Source and behavior changes

- Hardened ISO build cleanup to remove only `.minelinux-build/`; separated source and output roots; derived the local package repository URL from its real path.
- Centralized Archiso commit, package version and archive snapshot in `iso/build-inputs.env`; pinned the resolved Arch container digest; made `SOURCE_DATE_EPOCH` derive from the exact commit timestamp.
- Added an active HTTPS Arch geo-mirror overlay, mirror-template validation and a bounded endpoint probe. The build records the exact package filename and SHA-256 and verifies the installed rootfs package matches the artifact.
- Expanded CI to run service bridge, headless labwc, offscreen QML, source, recovery/autostart, Welcome allowlist, QML lint and SDDM tests.
- Added the allowlisted Mine Welcome PolicyKit helper and original-artwork-only asset paths. Mine Settings now resynchronizes asynchronous selections and keeps audio slider state reactive.
- Added a QEMU-only health unit and serial readiness marker. It checks core services, NetworkManager connectivity, PipeWire/WirePlumber, Mine Update's read-only repository check and the Mine Welcome PolicyKit application path.

### Verified results

- Desktop CI run #233: success — all desktop compile, regression, package and SDDM checks passed.
- MLR package build run #27: success — `minelinux-shell 0.7.0-8` built, package SHA-256 verified, package file list validated and artifact promotion succeeded. Artifact digest: `sha256:e44b6c72afe9e784aca50d6f7e1beb6ebbc7574ad8d393a42e5ffcfee06c84c9`. Artifact retention: one day.
- ISO run #214: source/shell validation passed; ISO build step was still running at the time of this log entry. No BIOS/UEFI result or release artifact is claimed here.

### Outstanding

- Complete the latest ISO build and both BIOS/UEFI QEMU health checks; diagnose any failures from their logs.
- Generate original hotbar/panorama artwork or obtain explicit redistribution rights; no Minecraft assets were bundled.
- Complete installer, disk-safety, installation, reboot, physical hardware, backup/recovery and signed development-repository publication gates.


## 2026-12-30 — Final MineDE package revision and greeter cleanup

- Corrected the remaining unqualified SDDM context references by capturing the injected SDDM, user-model and session-model objects once and using qualified root properties.
- Hardened the Mine Welcome PolicyKit helper against symlinked home, `.config`, labwc configuration directory and environment-file paths before writing user-owned configuration.
- Mapped English UK to XKB `gb`, and Malayalam/Hindi/Tamil to their explicit `in` XKB variants; console keymaps and graphical XKB variants are validated separately. Locale/keyboard activation timing is stated in the wizard.
- Bumped both source and MLR package recipes to `minelinux-shell 0.7.0-11`.
- MLR workflow run #30 succeeded: main package built, SHA-256 verified, package file list validated and artifact promotion succeeded. Artifact ID `18247534601`; SHA-256 artifact digest `e568495f4a16b38ab61ef5d0309cd4dd5f89bef03a5965b21cd4199bc48bc296`; one-day retention.
- Desktop CI run #239 succeeded: service bridge, live labwc, offscreen QML, recovery, Welcome allowlist, package build/install, PolicyKit/helper installation and SDDM greeter smoke all passed. SDDM QML lint emitted no warnings. ISO build and BIOS/UEFI QEMU checks remain pending.


## 2026-12-30 — First ISO boot failure and diagnostics

- ISO run #214 built the image successfully and produced the one-day checkpoint artifact. The BIOS QEMU boot then failed because SDDM did not start; the MineLinux greeter was not detected. This is a confirmed release blocker, not a successful boot test.
- The same run revealed that the UEFI QEMU job was incorrectly restricted to manual full-build dispatches. Its condition was corrected so push and pull-request builds run UEFI as well as BIOS.
- The QEMU health service was changed to `Type=simple` so long-running diagnostics do not hold the graphical target open. The guest health check now emits the SDDM journal to the serial diagnostics when SDDM is inactive.
- The latest diagnostic ISO run is #226; its Arch build is in progress. A later full pipeline run #227 includes the UEFI trigger fix and serialized build concurrency. Root cause of the SDDM startup failure is not yet verified; do not approve the ISO until the next serial journal identifies and resolves it.


## 2026-12-30 — Follow-up fixes after source audit

- Fixed configurable ISO cleanup path validation in `iso/build-iso.sh`; a custom build root nested inside the source tree is now rejected, while the default `.minelinux-build` path remains supported.
- Added `check-autostart.sh` and `check-welcome-settings.sh` to the desktop CI test sequence.
- Removed `sddm.service` from the health-check unit's `After=`/`Wants=` dependencies. Evidence from BIOS run #220 showed SDDM failed repeatedly while the health-check service remained in a start-job wait; the dependency ordering could suppress the diagnostic code intended to capture SDDM's journal. The health check can now run independently and report the failure.
- Removed a duplicated stale tail (405 lines) after the first `publish-preview` job in `.github/workflows/archiso.yml`. Desktop CI run #240 had caught the YAML parse error at line 345; this was the direct reason recent Archiso workflow runs had zero jobs.
- Tests: prior desktop CI run #239 passed before the latest regression-test additions. The new desktop CI run and a fresh complete ISO/BIOS/UEFI run are pending. No local build was run in this session and no ISO is declared validated.


## 2026-12-30 — Original artwork packaging and QEMU recovery coverage

- Added original vector artwork files `desktop/assets/mine-panorama.svg` and `desktop/assets/mine-hotbar.svg`; the desktop now references these project-owned assets rather than absent PNG/JPG placeholders.
- Added `qt6-svg` to the MineDE runtime dependencies, installed both assets in the source and MLR package recipes, and bumped package release to 0.7.0-12 in both repositories.
- Added `desktop/tests/check-assets.sh` for XML/SVG validity and source/package path checks; wired it into desktop and ISO CI. Both CI build containers explicitly install Python for this validation.
- Added installed-asset checks to the ISO package stage and QEMU live health check. The QEMU health check now tests the installed recovery autostart path without disrupting the live shell.
- Workflow YAML defect correction: after removing the later stale tail, inspection found a second stale embedded Arch build fragment beginning at line 345. That remaining fragment was removed, leaving a 344-line workflow with one build job and one each of BIOS/UEFI/publish jobs. Desktop CI's YAML parse check passed on the earlier commit; the latest complete desktop and ISO jobs are pending.
- Verification pending: desktop CI #262, ISO pipeline #259, and MLR package build #31. No release ISO or BIOS/UEFI pass is claimed.


## 2026-12-30 — Verified desktop and package CI; ISO test correction

- Desktop CI run #269 completed successfully. The logs confirm workflow YAML validation, C++/QML build, service bridge integration, service command safety, headless labwc, labwc recovery, Mine Welcome settings validation, original SVG asset validation, configurable ISO build path safety, offscreen shell startup, MineDE package build/install and SDDM greeter test all passed.
- MLR package workflow run #33 completed successfully. Built package: `minelinux-shell-0.7.0-12-x86_64.pkg.tar.zst`. SHA-256 verification passed; package manifest checks confirmed `mine-hotbar.svg` and `mine-panorama.svg` are included. Artifact `minde-arch-package` is available with one-day retention (artifact digest: `sha256:5bc7530b361a5b5f22207f904f66639e25742a9ac3e873eed812bf0fdf488c1d`).
- ISO run #265 completed source checks and desktop build/tests, including the new configurable-path test, then failed at the sysusers fixture step. The explicit config path was incorrectly resolved from the host root despite `--root`; corrected in commit `533d1aed` by letting systemd-sysusers discover the config under the supplied root.
- Removed duplicate SDDM display-manager symlink and validation blocks in `iso/build-iso.sh`. Latest ISO run #267 includes the sysusers correction and is pending. No BIOS/UEFI ISO validation pass is claimed yet.


## 2026-12-30 — Mine Settings asynchronous state repair

- `MineSettings.qml`: `syncSelections()` now re-reads current network, Bluetooth and display models inside the deferred `Qt.callLater` callback. This removes stale captured-list selection updates when asynchronous bridge replies arrive close together.
- `MineSettings.qml`: audio slider now retains an optimistic pending volume value through release until the bridge reports the target volume or an unavailable state; the binding no longer snaps back to stale backend volume while the command is in flight.
- Bumped source and MLR package release to `0.7.0-13` to include the settings fix.
- Verification pending: desktop CI #274, MLR package build #34 and final ISO/BIOS/UEFI workflow. The previous desktop suite passed in #269; the new asynchronous-state change still needs its own CI pass.


## 2026-12-30 — Latest verification checkpoint

- Desktop CI run #274 passed with the Mine Settings asynchronous state changes included. The logs show all current desktop checks passed, including service bridge, recovery, Welcome, SVG assets, configurable ISO path safety, offscreen startup, package build/install and SDDM greeter smoke test.
- MLR package workflow run #34 passed. Package: `minelinux-shell-0.7.0-13-x86_64.pkg.tar.zst`; SHA-256 verification and package manifest checks for both SVG assets passed. Artifact `minde-arch-package` (ID `18252240637`) has one-day retention and digest `sha256:2d976e4715b56ebb6b53c4a28b914551302cffcab068a180b1c29a07ed61a9b1`.
- ISO run #267 remains in the build job. Run #271 is queued on the newer package-release-13 source commit and includes the corrected sysusers fixture and final settings changes. Full BIOS/UEFI boot validation remains pending.


## 2026-12-30 — Final desktop CI checkpoint

- Desktop CI run #275 passed on the package-release-13 source commit, including the latest asynchronous Mine Settings state changes. Logs confirm service bridge integration, recovery, Welcome allowlist, SVG validation, configurable ISO path safety, offscreen shell startup, MineDE `0.7.0-13` package build/install and SDDM greeter smoke test.
- MLR package workflow #34 passed for `minelinux-shell 0.7.0-13`; package SHA-256 and both SVG package paths were verified. Artifact `minde-arch-package` (ID `18252240637`) has one-day retention.
- ISO run #267 remains in the Archiso build stage; full BIOS/UEFI QEMU validation is still pending. Run #271 is queued on the package-release-13 source revision.


## 2026-12-31 — QEMU graphical boot failure diagnosis

- Downloaded and inspected BIOS diagnostics artifact 18267989234 and UEFI diagnostics artifact 18268477478 from the package-release-13 ISO checkpoint. In both modes, sha256sum -c passed and OCR confirmed the MineLinux SDDM greeter was visible.
- Both serial logs captured sddm.service in activating (start-pre) with /usr/bin/ln -sfnT /etc/minelinux/os-release /etc/os-release still running. The command duplicated the existing /etc/os-release to /usr/lib/os-release identity path and blocked the transition to the greeter daemon/session.
- Separately inspected failed ISO build #281. Its source validation passed, but the build job failed in the package/overlay validation step because iso/overlay/airootfs/etc/systemd/system/sddm.service.d/10-minelinux-live.conf was missing while the workflow still asserted its presence.
- Restored that drop-in with only the live-user creation and PAM setup ExecStartPre operations; removed the redundant runtime ln mutation. Added workflow assertions for /usr/lib/os-release identity and absence of the redundant mutation.
- Commits 43d089e and 01d9448 contain the repair. Fresh Archiso build and independent BIOS/UEFI validation are pending. Earlier BIOS/UEFI attempts remain failures; do not mark the ISO boot-validated until new runs pass.

## 2026-12-31 — MineDE modular frontend/backend increment

- Branch: `minede-frontend-foundation`; draft PR: https://github.com/MineLinux/Mine-Linux/pull/11
- Added `MineTheme.qml` and `MineHotbar.qml`; delegated hotbar rendering/action signals out of `Main.qml`.
- Added C++20 `ApplicationCatalog` and delegated application discovery out of `ShellBridge`.
- Added a dedicated application-catalog test for user-over-system desktop-entry precedence, hidden/NoDisplay filtering, non-application filtering and sorting.
- Initial test build failed because the new test target lacked the source include directory. Added `desktop/src` to the target include path.
- Initial source checks also retained two old assertions pointing to the pre-extraction `ShellBridge.cpp`; updated them to assert against `ApplicationCatalog.cpp`.
- GitHub Actions run #52892312772 passed: CMake/Ninja build, service bridge integration tests, application catalog tests, desktop static source checks and remaining desktop CI stages.
- No full graphical Wayland session or physical hardware test is claimed.

## 2026-12-31 — Archiso operating-system identity collision repair

- Branch: `fix/archiso-os-release-overlay`; draft PR: https://github.com/MineLinux/Mine-Linux/pull/12
- Root cause: the profile overlay pre-created `/usr/lib/os-release`, colliding with the Arch `filesystem` package during image package installation.
- Removed the colliding overlay and introduced a pacman post-transaction hook to apply a regular MineLinux `/etc/os-release` override after the filesystem package transaction.
- Added validation that the generated live rootfs contains the MineLinux identity and that the hook uses a non-shell `cp --remove-destination` command.
- Source validation passed in run #52891722523. The build was superseded before its final result after tightening the hook command; the latest ISO build must still pass.
- BIOS/UEFI QEMU boot validation and installation qualification remain unverified.

## 2026-12-31 — Application catalog hardening (CI pending)

- Branch: minede-frontend-foundation; draft PR #11.
- Added a C++ regular-expression allowlist matching the production launcher's desktop-entry ID constraints (ASCII alphanumeric first character; then alphanumeric, dot, underscore or hyphen; maximum 128 characters).
- Added test fixtures for whitespace IDs, command-like IDs and 129-character IDs; added coverage for a hidden user entry masking a visible system entry and for missing display names.
- Branch synchronized with current archiso-integration using a non-destructive merge commit; PR mergeability reports clean.
- Desktop CI run #52893973614 passed. Logs confirm the application catalog regression executable passed, alongside service bridge/command safety, labwc recovery, Mine Welcome, assets, ISO path safety, offscreen shell, package build/install and SDDM greeter smoke.
- Production language boundary unchanged: Qt 6/QML + C++20; no Rust or Blood dependency.

## 2026-12-31 — C++ desktop ID acceptance/rejection parity checks

- MineLinux desktop CI run: https://github.com/MineLinux/Mine-Linux/actions/runs/52894399211
- C++20 ApplicationCatalog now tests valid one-character and digit-leading IDs, plus rejection of whitespace, command-like, leading punctuation, non-ASCII and overlong IDs.
- Tests also verify user-hidden entries mask system entries, nameless entries are filtered, and visible applications sort by display name.
- Application catalog executable passed; full desktop CI passed including service bridge/command safety, labwc recovery, Mine Welcome, assets, ISO path safety, offscreen startup, package build/install and SDDM greeter smoke.
- Corresponding Blood edge cases passed in ML-Experimental run #52894405844 (8 tests at that point). The latest Blood suite subsequently added oversized settings JSON coverage.
- This is aligned independent coverage; shared test fixtures and a direct differential harness remain future work.

## 2026-12-31 — ISO branch separation and os-release collision

- PR #11 ISO workflow run [#52894399179](https://github.com/MineLinux/Mine-Linux/actions/runs/52894399179) passed source validation and desktop/package checks, then failed during Archiso package installation.
- Root cause: the PR #11 base branch still carries the pre-package `/usr/lib/os-release` overlay, which conflicts with Arch's `filesystem` package.
- This is tracked separately in PR #12. The latest PR #12 source validation passed in run #52894248528; its ISO build job remains in progress.
- PR #12 now dispatches BIOS and UEFI validation for same-repository PR builds after the ISO checkpoint artifact is uploaded. The dispatch uses the PR head branch and exact merge SHA.

## 2026-12-31 — PR #12 Archiso repair integrated into PR #11

- Applied the PR #12 os-release repair to `minede-frontend-foundation` without replacing or dropping the frontend branch's application-catalog CI integration.
- Integrated the revised Archiso workflow, generated-rootfs identity assertion, `/etc/minelinux/os-release` source, and `90-minelinux-os-release.hook`; removed the conflicting `/usr/lib/os-release` overlay.
- Combined branch head before live-login corrections: `d796162111f6bc19a48d7352ee227e6d49b329d5bf92e92e7af422fdc7b65886`.
- BIOS run #52896267062 and UEFI run #52896269184 built/verified the ISO checksum and reached the MineLinux SDDM greeter, but both failed the end-to-end live-session test. Diagnostic screenshots showed the greeter remained visible after the automated Enter input; the health check also recorded SDDM as inactive while its startup was still in progress.
- Corrected the greeter so Enter routes to the explicit passwordless live-session action when the selected account is `mine-live`, and deferred initial focus until QML construction completes.
- Ordered the live health-check unit after `sddm.service` to remove the startup race. Added source-smoke assertions for the live-login keyboard path.
- Fresh combined-branch desktop CI #52897455393 and ISO build #52897455399 are running against `55534415da7a1b0a57d770b0d48d14b0f145bf693b2880087e382b48fef6debb`; results pending.

## 2026-12-31 — GitHub Actions cache archive permission failure

- Investigated the warning in ISO build run #52897615896. The cache post-job archive failed with GNU tar exit code 2 because two files under the host-mounted pacman cache were created by the root-running Arch build container with permissions that prevented the GitHub runner from opening them:
  - `/home/runner/work/_temp/minelinux-pacman-cache/download-jzDiJc`
  - `/home/runner/work/_temp/minelinux-pacman-cache/download-cfBFAA`
- The ISO build itself succeeded; this was a cache-save failure, not an ISO artifact failure.
- Fixed in commit `011c52338148e472d51c58f41195ba0da9d8dd62ac5d5bc2c3f1107ecef293f6`: pass the runner UID/GID into the container and install an EXIT trap that restores ownership of the pacman cache bind mount before the cache action archives it.
- A fresh workflow run must confirm the cache save succeeds; this is not yet verified.

## 2026-12-31 — UEFI boot failure diagnostics

- UEFI run #52899661664 verified the ISO SHA-256 successfully, but failed to detect the graphical greeter after the five-minute polling window.
- Retrieved diagnostic artifact #18301764866. The captured framebuffer is completely black; the serial log shows the UEFI firmware boot menu countdown and then no further serial output. This points to a guest boot/display progression failure, not an artifact-upload failure.
- The diagnostics artifact uploaded successfully. QEMU's SIGTERM line is emitted by the smoke-test cleanup trap after the test exits; it is not, by itself, the root cause.
- BIOS run #52899659585 was still running at the time of this update; its final logs remain pending.


## 2026-12-31 — QEMU live-login and cache-save failure investigation

- BIOS run [#52899659585](https://github.com/MineLinux/Mine-Linux/actions/runs/52899659585) verified the ISO's SHA-256 and reached the MineLinux SDDM greeter, but failed its live-session health gate. Saved screenshots showed that the VM remained at the greeter: the test sent Enter to the default sign-in control instead of explicitly selecting **Try MineLinux (Live)**. The guest health check consequently reported inactive Bluetooth and PipeWire/WirePlumber services; this is not accepted as a successful live boot.
- Updated `iso/qemu-smoke.sh` to send Shift+Tab then Enter to select the explicit live-session action, and to clear stale desktop screenshot/OCR files before each capture.
- The reported tar/cache-save warning is consistent with the root-run Arch container leaving the host-mounted pacman cache root-owned. Added an unconditional ownership-restoration step before the cache action's post-job save in `.github/workflows/archiso.yml`.
- These changes are committed on `minede-frontend-foundation` as `1a166dc` and `eea3331`. Desktop CI run [#52901813981](https://github.com/MineLinux/Mine-Linux/actions/runs/52901813981) was queued at the time of this update. No new ISO, BIOS, UEFI, or cache-save pass is claimed until those workflows complete.


## 2026-12-31 — UEFI guest health-check diagnosis

- UEFI run [#52904163382](https://github.com/MineLinux/Mine-Linux/actions/runs/52904163382) verified the downloaded ISO SHA-256 and reached the MineLinux SDDM greeter and Mine Welcome first-run screen. Diagnostic OCR confirms the live session did start; this is a pass for graphical live-session entry and Mine Welcome visibility on that run, but not for full guest health.
- Remaining reported failures were `bluetooth.service` and the Mine Welcome PolicyKit settings application. The latter was a test-context error: the system health-check service invoked `pkexec` through `runuser`, which does not place the process inside the active logind graphical session. The action policy intentionally has `allow_inactive=no`, so this is not a valid way to test an active-session authorization request.
- Updated the health check to start/wait for BlueZ and emit `systemctl status`, unit properties and journal diagnostics to serial if it remains inactive. Replaced the invalid out-of-session `pkexec` invocation with the helper's non-mutating `--check` validation and an installed-policy-file check. The actual GUI-triggered authorization path remains to be qualified from an active session.
- Commits: `ffeb51f` (health-check correction and BlueZ diagnostics), `72df96c` (remove Bluetooth ordering race). Combined ISO workflow [#52905103972](https://github.com/MineLinux/Mine-Linux/actions/runs/52905103972) was queued after these changes. No fresh BIOS/UEFI or cache-save pass is claimed yet.


## 2026-12-31 — BIOS QEMU Bluetooth false-negative correction

- Inspected BIOS run #52906972964, job 163795014460, and its serial output. The health check failed because the QEMU guest had no /sys/class/bluetooth; the packaged BlueZ unit's ConditionPathIsDirectory=/sys/class/bluetooth therefore skipped the daemon normally. systemd reported Active=inactive (dead), Result=success, ExecMainStatus=0.
- Changed iso/overlay/airootfs/usr/lib/minelinux/live-healthcheck: when a controller exists, start BlueZ and require an active service; when no controller exists, verify the BlueZ daemon executable and enabled unit and emit MINELINUX_QEMU_BLUETOOTH=SKIP_NO_CONTROLLER_BLUEZ_INSTALLED. Missing BlueZ or a disabled unit remains a hard failure.
- Added static regression assertions in desktop/tests/check-source.sh for the no-controller and controller-present branches.
- Commits: healthcheck 0946543; regression assertions 0401ff6.
- No CI pass is claimed yet. The next ISO build must be followed by BIOS and UEFI tests against the exact same ISO SHA-256. This QEMU test does not substitute for physical Bluetooth controller/pairing qualification.
