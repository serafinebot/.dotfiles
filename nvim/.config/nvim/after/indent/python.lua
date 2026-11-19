-- Override the indentexpr set by the built-in indent/python.vim with a
-- patched version; runs after it because this is the after/indent dir.
-- See lua/python_indent.lua for what the patch fixes.
vim.bo.indentexpr = "v:lua.require'python_indent'.indentexpr()"
