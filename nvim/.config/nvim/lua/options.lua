-- vim.opt.tabstop = 4
-- vim.opt.shiftwidth = 4
-- vim.opt.expandtab = false

-- misc
-- NOTE: "syntax on" and "filetype plugin indent on" are Neovim defaults.
-- Running them here triggers filetype detection for the initial buffer before
-- lazy.nvim registers its handlers, which breaks ft-lazy-loading on first open.
vim.g.mapleader = " "
vim.g.maplocalleader = " "
vim.opt.mouse = "a"
vim.opt.backspace = { "indent", "eol", "start" }

-- filetype detections missing from Neovim's defaults
vim.filetype.add({
  extension = {
    lark = "lark", -- Lark parser grammars (syntax in after/syntax/lark.vim)
  },
})

-- view
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.termguicolors = true
vim.opt.splitright = true
vim.opt.splitbelow = true
vim.opt.signcolumn = "yes"
vim.opt.guicursor = "n-v-i-c-r-t:block"

-- indentation
-- NOTE: keep this to autoindent only. `smartindent` is C-oriented: it adds a
-- level after lines starting with keywords like `if` and never dedents after
-- `return`/`pass`, which breaks Python in buffers whose indentexpr is not set
-- or fails. Real filetypes get indentation from their indentexpr (built-in
-- filetype scripts or treesitter), which already covers this.
vim.opt.autoindent = true
vim.opt.wrap = false

-- search
vim.opt.ignorecase = true
vim.opt.smartcase = true

-- show non-space whitespace (tabs, trailing, nbsp); regular spaces stay invisible
vim.opt.list = true
vim.opt.listchars = {
  tab = "» ",
  trail = "·",
  nbsp = "␣",
}

-- persistent undo
local undodir = vim.fn.stdpath("state") .. "/undo"
vim.fn.mkdir(undodir, "p")
vim.opt.undodir = undodir
vim.opt.undofile = true
