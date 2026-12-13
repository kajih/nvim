-- [[ Setting options ]]
-- See `:help vim.o`

local indent = 2

vim.g.mapleader = ' '
vim.g.maplocalleader = '\\'

-- No plugins use the remote-plugin providers; skip probing for them.
vim.g.loaded_node_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_python3_provider = 0
vim.g.loaded_ruby_provider = 0

vim.opt.expandtab = true
vim.opt.smartindent = true
vim.opt.tabstop = indent
vim.opt.shiftwidth = indent

vim.opt.number = true
vim.opt.mouse = 'a'
vim.opt.showmode = false
vim.opt.clipboard = 'unnamedplus'
-- Over SSH there is no Wayland/X display, so copy via OSC 52 (the terminal
-- puts it in the local clipboard). Paste reads nvim's own registers instead:
-- most terminals (Alacritty by default) refuse OSC 52 reads, which hangs.
if vim.env.SSH_TTY then
  local osc52 = require 'vim.ui.clipboard.osc52'
  local function paste()
    return { vim.fn.split(vim.fn.getreg '"', '\n'), vim.fn.getregtype '"' }
  end
  vim.g.clipboard = {
    name = 'OSC 52 (copy only)',
    copy = { ['+'] = osc52.copy '+', ['*'] = osc52.copy '*' },
    paste = { ['+'] = paste, ['*'] = paste },
  }
end
vim.opt.breakindent = true
vim.opt.undofile = true
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.signcolumn = 'yes'

vim.opt.updatetime = 250
vim.opt.timeoutlen = 300

-- Configure how new splits should be opened
vim.opt.splitright = true
vim.opt.splitbelow = true

vim.opt.list = true
vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }

vim.opt.inccommand = 'split'
vim.opt.cursorline = true

-- Minimal number of screen lines to keep above and below the cursor.
vim.opt.scrolloff = 10
vim.opt.hlsearch = true

vim.opt.wrap = false

-- Vim behaviour: gg, G, Ctrl-D/U/F/B, dd, << and >> go to the first non-blank
-- char (Neovim defaults to keeping the column).
vim.opt.startofline = true

vim.opt.termguicolors = true

vim.opt.langmap = 'öäÖÄ;[]{}'

-- Folding via built-in treesitter (replaces nvim-ufo)
vim.opt.foldmethod = 'expr'
vim.opt.foldexpr = 'v:lua.vim.treesitter.foldexpr()'
vim.opt.foldlevel = 99
vim.opt.foldlevelstart = 99
vim.opt.foldenable = true
