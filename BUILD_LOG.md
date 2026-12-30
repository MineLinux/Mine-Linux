# MineDE Build Log

## 2026-12-31 — Arch acceptance audit

### Latest workflow inspected

- [Run #135](https://github.com/MineLinux/Mine-Linux/actions/runs/52718736517), ID `52718736517`, latest branch head `e00e0d5de1572720ef7323461e926e263662ea7a430786e0481c2060e7d5b307`.
- Run #131 (ID `52712371164`) completed successfully on 2026-12-30, but was superseded by run #135.
- Run #135 completed successfully. Its single `build-arch` job passed all 22 substantive steps, including CTest, package build/content inspection, Archiso profile validation, ISO creation, ISO structure inspection, checksum verification and artifact upload.

### Exact test and artifact results

- CTest: `1/1` passed; `source-contracts`, 0.06 sec.
- QML lint: exit success; warnings remain for block-scoped `var` declarations in `qml/Main.qml`.
- QML smoke test: process remained alive for the 8-second offscreen test.
- `mlde` package metadata: name `mlde`, version `0.2.0-1`, architecture `x86_64`; package file-list checks found the shell executable and Wayland session entries.
- ISO output: `archlinux-minede-0.2.135-x86_64.iso`, reported size approximately 1.7 GiB.
- ISO type: bootable ISO9660, volume ID `ARCHMINED`.
- El Torito: BIOS image `/boot/syslinux/isolinux.bin` and UEFI image present.
- ISO SHA-256: `127836c4913d9bc1f1560a30f3a305115a3b9ecd23c608e9b2b5dcdd7d9abad9`.
- Verification: `sha256sum -c` returned `out/archlinux-minede-0.2.135-x86_64.iso: OK`.
- Artifacts from the successful run:
  - `minede-arch-vm-iso`, ID `18235844804`, 1,773,467,902 bytes, expires 2026-12-31 11:38:27 UTC; GitHub artifact ZIP digest `467070e32f8f23588a88439ed7f5f41230b5f4d12ee6725879bf628e8e1fc502`.
  - `minede-arch-package`, ID `18236361550`, 3,196,452 bytes, expires 2026-12-31 11:27:23 UTC; GitHub artifact ZIP digest `877507abda1d8e74f31690f2cc7d0a4eaf37b46b3904f270dfdf7de98f4516c5`.
  - `minelinux-update-package`, ID `18235298570`, 5,398 bytes, expires 2026-12-31 11:27:26 UTC; GitHub artifact ZIP digest `00cf0fcebfcf0a0066ea237901407c61b95b648eb4490aba91d57843fe3f4aa4`.
- Workflow artifact retention was one day. The artifact ZIP digests above are not the raw ISO checksum; the raw ISO checksum is the SHA-256 value shown separately.

### Acceptance failure found despite successful workflow

The package recipe at `packaging/arch/PKGBUILD` pins source commit `3defd1c20587815334ebbfe392979d1e49802d74`. The latest tested branch head is `e00e0d5de1572720ef7323461e926e263662ea7a430786e0481c2060e7d5b307`. The workflow's independent source checksum step pins `37c831f0383c57c06e4d5183d6403a15c7c7d133150a94b5bcf491ab4433e2a7`. These are three distinct commits. Consequently, the CTest success does not prove that the packaged source is the same source tested by CTest.

An attempt to retrieve the latest commit's codeload archive from this environment failed because DNS could not resolve `codeload.github.com`. The package recipe was not edited and no checksum was invented. This is a hard gate: no GPG signing or repository publication until the intended source pin and SHA-256 are aligned and revalidated.

### VM validation distinction

The ISO inspection confirms boot metadata for BIOS and UEFI, but no QEMU boot test was executed by this workflow. Treat this ISO as an unvalidated development preview. A successful ISO build and El Torito inspection do not establish that the live session boots or works interactively.

## 2026-12-30 — Arch-compatible desktop development

### Changes

- Created branch `feat/minede-arch-compatible` from `feat/mine-desktop-foundation`, preserving the existing draft PR and its branch.
- Added native wlroots foreign-toplevel Wayland client and connected running windows to the MineDE hotbar.
- Added desktop-file application catalog, safe direct launching, persistent favorites and recent-app ordering.
- Added MineDE-named Arch Wayland session files, PKGBUILD dependency updates, Arch Linux CI and source-contract tests.
- Updated MineDE development documentation and status tracking.

### Validation evidence

- GitHub Actions accepted the Arch Linux workflow and created push-triggered runs while the workflow was initially configured for push events. Several older runs were still queued/in progress when the workflow was changed to run on pull requests and manual dispatch only.
- A clean local clone/build could not be run in the earlier execution environment: outbound DNS resolution for github.com failed.
- No successful CMake compile, QML runtime test, labwc session test or Arch package installation was claimed before the successful CI run documented above.

### CI failure diagnosed and corrected

- The first full Arch compile failed in `LabwcWindowTracker.cpp`: the output-enter/leave callbacks had a `void *` signature instead of `wl_output *`, and `wl_array_for_each` produced a C++ `void *` conversion error.
- Corrected the callback declaration and replaced the C macro iteration with an explicit, bounds-based `uint32_t` state-array traversal.
- The correction was later compiled successfully in the Arch workflow.

### 2026-12-30 — Add bootable Arch Linux VM test ISO

- Extended the Arch CI workflow to install Archiso and pacman-contrib.
- The workflow builds the MineDE Arch package, creates a temporary local pacman repository, and adds the package to an upstream Archiso releng profile.
- Added an Archiso overlay with an unprivileged live user and tty1 auto-login.
- Added ISO structure/El Torito inspection, SHA-256 generation and verification, and a one-day ISO artifact upload.
- Run #135 built the ISO and verified its checksum as recorded above.
- BIOS/UEFI booting in QEMU and interactive VM behavior remain unverified.
