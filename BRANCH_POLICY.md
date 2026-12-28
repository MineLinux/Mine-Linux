# Branch Policy

## Planning branch

The `planning` branch is a documentation and planning reference branch. It is not intended to be merged into `main`. Its purpose is to preserve approved product requirements, architecture decisions, build instructions, and development status.

Do not open a merge or pull request to merge planning into main unless the user explicitly changes this policy.

## Implementation and ISO work

Source implementation, Archiso profile adaptation, ISO builds, and runtime testing must be performed in a separate implementation/build branch—not in planning.

**Creating a branch requires explicit user authorization.** Do not create, rename, delete, or repurpose branches without the user's permission. Before starting ISO implementation, obtain the user's approval for the target branch name or for creating a new one.

## Safety

Inspect repository state and preserve existing changes before implementation. Never force-push, rewrite history, merge, delete branches, or publish unverified ISO artifacts without explicit authorization.
