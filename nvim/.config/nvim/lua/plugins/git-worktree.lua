return {
  "ThePrimeagen/git-worktree.nvim",
  dependencies = {
    "nvim-telescope/telescope.nvim",
    "nvim-lua/plenary.nvim",
  },
  keys = {
    -- switch to an existing worktree (picker)
    { "<leader>gw", "<cmd>Telescope git_worktree<cr>", desc = "Git worktree: switch" },
    {
      -- create a worktree as a sibling of the current worktree directory,
      -- matching the bare-repo layout:
      --   <project>/.bare    git database
      --   <project>/master   master worktree
      --   <project>/<name>   new worktrees
      -- One prompt: the name, used for both the directory and the branch.
      -- Leaving it empty uses the current branch's name.
      "<leader>gW",
      function()
        local branch = vim.fn.system({ "git", "rev-parse", "--abbrev-ref", "HEAD" }):gsub("%s+$", "")
        if vim.v.shell_error ~= 0 then
          vim.notify("not in a git repository", vim.log.levels.WARN)
          return
        end
        local toplevel = vim.fn.system({ "git", "rev-parse", "--show-toplevel" }):gsub("%s+$", "")
        vim.ui.input({
          prompt = ("Worktree name (dir + branch, empty = %s): "):format(branch),
        }, function(input)
          if input == nil then
            return
          end
          local name = vim.trim(input)
          if name == "" then
            name = branch
          end
          -- absolute, normalized path: the plugin resolves relative paths
          -- against the git dir (.bare), and its switch logic compares path
          -- strings against `git worktree list`, so ".." must be collapsed
          local path = vim.fs.normalize(toplevel .. "/../" .. name)
          require("git-worktree").create_worktree(path, name)
        end)
      end,
      desc = "Git worktree: create",
    },
  },
  config = function()
    require("git-worktree").setup()
    require("telescope").load_extension("git_worktree")
  end,
}
