-- Python indentation on top of Neovim's built-in `python#GetIndent`.
--
-- Why not treesitter: it derives indent from the parse tree, but python's
-- tree derives from indentation itself, so re-indenting a file whose
-- indentation is already wrong (moved blocks, mid-edit states) feeds it a
-- garbage tree and produces garbage results. The built-in indenter is
-- textual and predictable on broken files; this module patches its gaps.
--
-- Patches on top of the built-in:
--   * after a single-line compound statement (`if x: continue`,
--     `def f(): return 1`, `while x: break`) the next line lines up with
--     the header line instead of keeping a stale deeper indent
--   * when no rule fires, a line may not be indented deeper than the
--     previous non-blank line (min of own and previous indent). This
--     makes `=` (gg=G, and the gv=gv of the visual J/K move mappings)
--     cascade dedents through the rest of a block, while still letting a
--     line be shallower than its predecessor (end of a nested block).
local M = {}

-- block headers that may carry their suite after the colon on one line
local HEADER = vim.regex([[^\s*\(async\s\+\)\?\(if\|elif\|else\|for\|while\|with\|try\|except\|finally\|case\)\([\ :]\)]])
local DEFCLASS = vim.regex([[^\s*\(async\s\+def\|def\|class\)\([\ :]\)]])
local CLOSER = vim.regex([[^\s*\(elif\|else\|except\|finally\)\([\ :]\)]])

---@param line string
local function is_one_liner(line)
  line = line:gsub("%s*#.*$", "") -- drop trailing comment
  if not HEADER:match_str(line) then
    return false
  end
  if line:match(":%s*$") then
    return false -- plain header; block opens on the next line
  end
  return line:find(":%s*%S") ~= nil -- a colon with code after it (the suite)
end

function M.indentexpr()
  local lnum = vim.v.lnum

  -- lines starting inside a string: keep
  if vim.fn.synIDattr(vim.fn.synID(lnum, 1, 1), "name"):match("String$") then
    return -1
  end

  local line = vim.fn.getline(lnum)

  -- def/class headers and block closers: trust the built-in (its rules for
  -- aligning else/elif/except/finally with their openers are exactly right)
  if DEFCLASS:match_str(line) or CLOSER:match_str(line) then
    return vim.fn["python#GetIndent"](lnum)
  end

  local builtin = vim.fn["python#GetIndent"](lnum)
  if builtin ~= -1 then
    return builtin -- confident answers: +shiftwidth after ':', dedent after
    -- return/raise/break/continue/pass, bracket alignment, closers, ...
  end

  local plnum = vim.fn.prevnonblank(lnum - 1)
  if plnum == 0 then
    return 0
  end

  -- previous line is a single-line compound: line up with its header
  if is_one_liner(vim.fn.getline(plnum)) then
    return vim.fn.indent(plnum)
  end

  -- otherwise: no deeper than the previous line (shallower is allowed and
  -- preserved, so blocks can close)
  return math.min(vim.fn.indent(lnum), vim.fn.indent(plnum))
end

return M
