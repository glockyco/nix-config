## ADDED Requirements

### Requirement: Native hooks are isolated in linked checkouts

Native bootstrap SHALL install a checkout-scoped launcher in linked worktrees without writing to the inherited hook directory. It SHALL refuse to replace a different launcher already installed at the checkout-scoped path.

#### Scenario: Another checkout owns the inherited hook

- **WHEN** native bootstrap runs in a linked worktree that inherits another checkout's hook
- **THEN** Git invokes the native launcher for commits in that linked worktree
- **AND** the inherited hook and its configuration remain unchanged

#### Scenario: The linked checkout explicitly owns a different launcher

- **WHEN** native bootstrap encounters an unrelated hook at the linked checkout's configured hook path
- **THEN** it refuses before downloading tools and leaves the hook unchanged
