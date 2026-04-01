local root = vim.fn.fnamemodify(debug.getinfo(1, 'S').source:sub(2), ':p:h:h')
local plenary_path = os.getenv('PLENARY_PATH') or (root .. '/tests/.deps/plenary')
local orgmode_path = '/Users/swapnilsm/projects/orgmode'

if vim.fn.isdirectory(plenary_path) == 0 then
  vim.fn.system({
    'git',
    'clone',
    'https://github.com/nvim-lua/plenary.nvim',
    plenary_path,
  })
end

-- Completely reset runtimepath to be safe from local config
vim.opt.runtimepath = {
  vim.fn.stdpath('data') .. '/site',
  plenary_path,
  orgmode_path,
  orgmode_path .. '/parser',
  root .. '/lua',
  root,
  vim.env.VIMRUNTIME,
}

-- Also update package.path for spawned processes
package.path = package.path .. ';' .. root .. '/lua/?.lua'
package.path = package.path .. ';' .. root .. '/lua/?/init.lua'
-- Update package.cpath for treesitter parser
package.cpath = package.cpath .. ';' .. orgmode_path .. '/parser/?.so'

-- Ensure syntax and filetype are on
vim.cmd('syntax on')
vim.cmd('filetype plugin indent on')

require('orgmode').setup({
  org_agenda_files = { root .. '/tests/*.org' }
})
