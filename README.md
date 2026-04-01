# org-edna.nvim

Extensible Dependencies 'N' Actions for `nvim-orgmode`.

Inspired by [org-edna-el](https://www.nongnu.org/org-edna-el/).

## Features

- **TRIGGER**: Actions that happen when a task changes state from `TODO` to `DONE`.
- **BLOCKER**: Conditions that must be met for a task to be allowed to change state.
- **Finders**: `self`, `parent`, `children`, `siblings`, `next-sibling`, `previous-sibling`, `ids`.
- **Actions**: `todo!`, `property!`, `tag!`.
- **Conditions**: `todo`, `done`, `property`.

## Installation

Using [lazy.nvim](https://github.com/folke/lazy.nvim):

```lua
{
  'swapnilsm/org-edna.nvim',
  dependencies = { 'nvim-orgmode/orgmode' },
  config = function()
    require('org-edna').setup()
  end
}
```

## Usage

### Interactive Helpers
`org-edna.nvim` provides a wizard-like interface to build properties without remembering the syntax.

- `require('org-edna').interactive_trigger()`: Step-by-step builder for `TRIGGER` property.
- `require('org-edna').interactive_blocker()`: Step-by-step builder for `BLOCKER` property.

Recommended keybindings:
```lua
vim.keymap.set('n', '<leader>ot', function() require('org-edna').interactive_trigger() end, { desc = 'Edna Trigger' })
vim.keymap.set('n', '<leader>ob', function() require('org-edna').interactive_blocker() end, { desc = 'Edna Blocker' })
```

### Basic Dependency Chain
In this example, Task 2 is blocked by Task 1, and completing Task 1 will automatically complete Task 2 and copy the deadline.

```org
* Task 1
:PROPERTIES:
:DEADLINE: <2026-04-01 Wed>
:TRIGGER: next-sibling todo!(DONE) next-sibling deadline!(cp)
:END:
TODO Task 1

* Task 2
:PROPERTIES:
:BLOCKER: previous-sibling todo(DONE)
:END:
TODO Task 2
```

### Cross-File Dependencies with IDs
You can link tasks across different files using their unique IDs.

```org
* Target Task
:PROPERTIES:
:ID: project-alpha-core
:END:
TODO This is the main task

* Remote Trigger
:PROPERTIES:
:TRIGGER: ids(project-alpha-core) todo!(DONE)
:END:
TODO Completing this completes the target task
```

### Parent and Children
Automatically update a parent task when its children are changed.

```org
* Project Overlord
:PROPERTIES:
:BLOCKER: children !todo(TODO)
:END:
TODO This task cannot be started until all children are moved out of TODO

** Subtask A
TODO Subtask A

** Subtask B
:PROPERTIES:
:TRIGGER: parent property!("STATUS", "ACTIVE")
:END:
TODO Starting this subtask updates a property on the parent
```

### Multiple Triggers and Blockers
You can define multiple instructions by separating them with spaces.

```org
* Complex Task
:PROPERTIES:
:TRIGGER: next-sibling todo!(DONE) previous-sibling tag!("CELEBRATE")
:BLOCKER: parent todo(STRATEGY) children done
:END:
TODO This task is blocked by its parent being in STRATEGY AND all its children being DONE.
TODO When completed, it completes the next sibling AND tags the previous sibling.
```

### Negation
Blockers can be negated using `!`.

```org
* Non-Blocking Task
:PROPERTIES:
:BLOCKER: previous-sibling !todo(BLOCKED)
:END:
TODO This task is allowed as long as the previous task is NOT in the BLOCKED state.
```
