# MineDE Build Log

## 2026-12-30 — Arch-compatible desktop development

### Changes

- Created branch `feat/minede-arch-compatible` from `feat/mine-desktop-foundation`, preserving the existing draft PR and its branch.
- Added native wlroots foreign-toplevel Wayland client and connected running windows to the MineDE hotbar.
- Added desktop-file application catalog, safe direct launching, persistent favorites and recent-app ordering.
- Added MineDE-named Arch Wayland session files, PKGBUILD dependency updates, Arch Linux CI and source-contract tests.
- Updated MineDE development documentation and status tracking.

### Validation evidence

- GitHub Actions accepted the Arch Linux workflow and created push-triggered runs while the workflow was initially configured for push events. Several older runs were still queued/in progress when the workflow was changed to run on pull requests and manual dispatch only.
- A clean local clone/build could not be run in this execution environment: outbound DNS resolution for github.com failed.
- No successful CMake compile, QML runtime test, labwc session test or Arch package installation is claimed yet.
- The latest branch head must be validated by the pull-request CI job before it is considered build-tested.

### CI failure diagnosed and corrected

- The first full Arch compile failed in `LabwcWindowTracker.cpp`: the output-enter/leave callbacks had a `void *` signature instead of `wl_output *`, and `wl_array_for_each` produced a C++ `void *` conversion error.
- Corrected the callback declaration and replaced the C macro iteration with an explicit, bounds-based `uint32_t` state-array traversal.
- A new branch push has been created to rerun the Arch build. The correction is not considered verified until that run completes successfully.

### Known risks to resolve from actual CI/runtime results

- C++ Wayland protocol binding/API compile errors, if any.
- Qt 6/QML import and runtime errors.
- labwc foreign-toplevel behavior and compositor permission/state edge cases.
- Desktop-entry Exec field-code compatibility across real Arch application packages.

### Next validation sequence

1. Wait for the latest PR CI run.
2. Fix actual build/test failures and rerun.
3. Install the package on a disposable Arch Linux VM or test installation.
4. Verify the MineDE session starts for an unprivileged user and remains usable when optional system services are absent.
5. Test window tracking with Wayland and XWayland applications.
6. Only then hand the Arch-compatible build to the user for interactive testing.
