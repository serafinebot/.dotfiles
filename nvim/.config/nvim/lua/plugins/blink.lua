return {
  "saghen/blink.cmp",
  version = "1.*",
  opts = {
    keymap = {
      preset = "default",
      -- Enter: accept the currently selected item; if nothing is selected,
      -- fall back to a normal newline (does NOT accept the first item)
      ["<CR>"] = { "accept", "fallback" },
      ["<Tab>"] = { "accept", "fallback" },
      -- <C-y>: accept the first item without having to select it first
      ["<C-e>"] = { "select_and_accept", "fallback" },
      -- <C-n>/<C-p>: select next/previous item (already in the default preset;
      -- they fall through to normal mappings when no menu is open)
    },
    completion = {
      list = {
        selection = {
          -- show the completion menu automatically, but highlight nothing
          preselect = false,
          -- selecting with <C-n>/<C-p> only highlights an item; pressing
          -- <CR> is what actually inserts it (classic cmp behavior)
          auto_insert = false,
        },
      },
      documentation = {
        auto_show = true,
      },
    },
  },
}
