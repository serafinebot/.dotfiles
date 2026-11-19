-- shift+enter inserts a newline (jupynvim overrides this in .ipynb buffers)
vim.keymap.set("i", "<S-CR>", "<C-v><C-j>")

-- copy/paste from clipboard
vim.keymap.set("v", "<leader>y", '"+y')
vim.keymap.set("n", "<leader>y", '"+y')
vim.keymap.set("v", "<leader>p", '"+p')
vim.keymap.set("v", "<leader>P", '"+P')
vim.keymap.set("n", "<leader>p", '"+p')
vim.keymap.set("n", "<leader>P", '"+P')

-- move between pane splits
vim.keymap.set("n", "<leader>h", "<C-w>h")
vim.keymap.set("n", "<leader>j", "<C-w>j")
vim.keymap.set("n", "<leader>k", "<C-w>k")
vim.keymap.set("n", "<leader>l", "<C-w>l")

-- resize splits
vim.keymap.set("n", "<C-Up>", "<cmd>resize +2<CR>")
vim.keymap.set("n", "<C-Down>", "<cmd>resize -2<CR>")
vim.keymap.set("n", "<C-Left>", "<cmd>vertical resize -2<CR>")
vim.keymap.set("n", "<C-Right>", "<cmd>vertical resize +2<CR>")

-- move between tabs
vim.keymap.set("n", "<C-l>", "<cmd>tabnext<CR>")
vim.keymap.set("n", "<C-h>", "<cmd>tabprevious<CR>")

-- disable highlight
vim.keymap.set("n", "<C-g>", "<cmd>noh<CR>")

-- jump to previous file
vim.keymap.set("n", "<leader>fe", "<cmd>e#<CR>")

-- center cursor when cycling through search
vim.keymap.set("n", "n", "nzzzv")
vim.keymap.set("n", "N", "Nzzzv")

-- indent while in visual mode
vim.keymap.set("v", ">", ">gv")
vim.keymap.set("v", "<", "<gv")

-- move selected block up (K) / down (J), re-indenting it for its new
-- context while preserving the block's internal relative indentation: the
-- first line is re-indented with the indentexpr (=) and the rest shift by
-- the same delta. A plain gv=gv cannot do this: "=" derives each line's
-- indent independently, and a moved line whose old indent is shallower
-- than its new previous line is indistinguishable from a block-exit (it
-- would stay unindented instead of rejoining the moved block).
local function move_and_reindent(down)
  -- endpoints of the active visual selection
  local a, b = vim.fn.line("."), vim.fn.line("v")
  local first, last = math.min(a, b), math.max(a, b)
  local old = {}
  for l = first, last do
    old[l - first + 1] = vim.fn.indent(l)
  end

  -- leave visual mode, then move with an explicit numeric range
  -- (:m N places the block after line N; 0 = top of file)
  vim.cmd([[execute "normal! \e"]])
  local target
  if down then
    target = last + 1
    if target > vim.fn.line("$") then
      target = vim.fn.line("$")
    end
  else
    target = math.max(first - 2, 0)
  end
  vim.cmd(string.format("%d,%dm %d", first, last, target))

  -- compute where the block landed: moving down, the block's own removal
  -- shifts the insertion point up; moving up (or to top), it sits after target
  local nfirst
  if target >= last then
    nfirst = target - (last - first)
  else
    nfirst = target + 1
  end
  local nlast = nfirst + (last - first)

  -- let the indentexpr place the first line, then shift the rest equally
  vim.api.nvim_win_set_cursor(0, { nfirst, 0 })
  vim.cmd("normal! ==")
  local delta = vim.fn.indent(nfirst) - old[1]

  for l = nfirst + 1, nlast do
    local w = math.max(old[l - nfirst + 1] + delta, 0)
    vim.fn.setline(l, (vim.fn.getline(l):gsub("^ *", string.rep(" ", w))))
  end

  -- reselect the moved block
  vim.fn.setpos("'<", { 0, nfirst, 1, 0 })
  vim.fn.setpos("'>", { 0, nlast, 1, 0 })
  vim.cmd("normal! gv")
end

vim.keymap.set("v", "K", function() move_and_reindent(false) end)
vim.keymap.set("v", "J", function() move_and_reindent(true) end)

-- quality of life keymaps
vim.keymap.set("n", "<leader>w", "<cmd>write<cr>")
vim.keymap.set("n", "<leader>q", "<cmd>quit<cr>")
vim.keymap.set("n", "<esc>", "<cmd>nohlsearch<cr>")

-- accept common capitalization typos when saving and quitting.
local save_quit_commands = { "W", "W!", "Q", "Q!", "Wq", "Wq!", "wQ", "wQ!", "WQ", "WQ!" }

for _, command in ipairs(save_quit_commands) do
  vim.cmd(([[cnoreabbrev <expr> %s getcmdtype() == ':' && getcmdline() ==# '%s' ? '%s' : '%s']]):format(
    command,
    command,
    command:lower(),
    command
  ))
end
