## Context

Git resolves hooks through the common directory while native tools already resolve through the per-worktree Git directory.

## Decisions

Use Git's worktree config for the linked checkout and keep its launcher beside its native tools. Preserve explicit worktree hook paths and check ownership before downloading tools. Keep standalone Git hook discovery unchanged.

## Risks

Enabling the Git extension changes how Git reads shared core.worktree and core.bare settings. Refuse to enable it on unusual repositories with either setting that needs migration.
