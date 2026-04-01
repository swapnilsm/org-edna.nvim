# org-edna.nvim - Agent Instructions

This file contains foundational mandates for agents working on the `org-edna.nvim` codebase.

## Project Mission
`org-edna.nvim` provides Edna-style extensible dependencies and actions for `nvim-orgmode`. It allows users to define `TRIGGER` and `BLOCKER` properties on headlines to automate task workflows.

## Architectural Principles
- **Separation of Concerns**: Keep parsing logic in `parser.lua`, headline lookup in `finders.lua`, and execution logic in `actions.lua`/`conditions.lua`.
- **Integration Layer**: `init.lua` handles all direct interaction with `nvim-orgmode`. It subscribes to events for Triggers and wraps mappings for Blockers.
- **Interactive First**: Every new finder, action, or condition MUST be registered in the `metadata` table in `init.lua` and implemented in the interactive wizard functions (`interactive_trigger` and `interactive_blocker`).

## Technical Mandates
- **DSL Syntax**: Follow the Edna DSL: `[finder](args) [!][action/condition](args)`. Multiple instructions are separated by spaces.
- **State Transitions**: `TRIGGER` actions MUST only execute when a headline transitions from a `TODO` state to a `DONE` state (check `event.headline:is_done()` and `not event.was_done`).
- **Blocker Safety**: When wrapping `nvim-orgmode` mappings, always use `pcall` or robust checks to ensure the plugin doesn't crash if `orgmode` is not fully initialized or if the current buffer is not an Org file.
- **Headline Comparison**: Use `headline.headline:id()` (the Treesitter node ID) to compare headlines for equality, as `nvim-orgmode` handles headline object lifecycle dynamically.

## Maintenance & Testing
- **Parser Stability**: Any changes to the DSL parser must be verified using `tests/org-edna/parser_spec.lua`.
- **Minimal Init**: Use `tests/minimal_init.lua` for running tests to ensure a clean environment.
- **Documentation**: Keep `README.md` updated with new finders, actions, or configuration options.
