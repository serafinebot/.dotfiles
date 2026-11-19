return {
  "nvim-treesitter/nvim-treesitter",
  build = ":TSUpdate",
  config = function()
    local treesitter = require("nvim-treesitter")
    local parsers = {
      "lua",
      "vim",
      "vimdoc",
      "javascript",
      "typescript",
      "tsx",
      "html",
      "css",
      "json",
      "python",
      "bash",
      "markdown",
    }

    treesitter.setup()
    treesitter.install(parsers)

    vim.api.nvim_create_autocmd("FileType", {
      callback = function(args)
        -- Start treesitter highlighting for any filetype that has a parser...
        if pcall(vim.treesitter.start, args.buf) then
          -- ...but use treesitter indentation only as a fallback, when the
          -- filetype has no built-in indent script (python and lua have
          -- their own: python is patched in after/indent/python.lua).
          -- Treesitter derives indent from the parse tree, but python's
          -- tree derives from indentation, so re-indenting broken files
          -- with it is unreliable.
          if vim.bo[args.buf].indentexpr == "" then
            vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
          end
        end
      end,
    })
  end,
}
