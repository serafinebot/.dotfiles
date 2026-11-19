return {
  "ThePrimeagen/harpoon",
  branch = "harpoon2",
  keys = (function()
    local keys = {
      { "<leader>fa", function() require("harpoon"):list():add() end, desc = "Harpoon: mark file" },
      { "<leader>ft", function() local h = require("harpoon") h.ui:toggle_quick_menu(h:list()) end, desc = "Harpoon: list marks" },
    }
    for i = 1, 9 do
      table.insert(keys, {
        "<leader>f" .. i,
        function() require("harpoon"):list():select(i) end,
        desc = "Harpoon: file " .. i,
      })
    end
    return keys
  end)(),
}
