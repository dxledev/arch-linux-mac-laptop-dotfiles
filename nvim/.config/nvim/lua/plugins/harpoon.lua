return {
  {
    "ThePrimeagen/harpoon",
    branch = "harpoon2",
    dependencies = { "nvim-lua/plenary.nvim" },
    opts = {
      menu = { width = vim.api.nvim_win_get_width(0) - 4 },
      settings = { save_on_toggle = true, sync_on_ui_close = true },
    },
    keys = function()
      local harpoon = require("harpoon")
      local keys = {
        { "<leader>H", function() harpoon:list():add() end, desc = "Harpoon File" },
        { "<leader>hh", function() harpoon.ui:toggle_quick_menu(harpoon:list()) end, desc = "Harpoon Menu" },
        { "<leader>hp", function() harpoon:list():prev() end, desc = "Harpoon Prev" },
        { "<leader>hn", function() harpoon:list():next() end, desc = "Harpoon Next" },
      }
      for i = 1, 5 do
        keys[#keys + 1] = {
          "<leader>" .. i,
          function() harpoon:list():select(i) end,
          desc = "Harpoon to File " .. i,
        }
      end
      return keys
    end,
  },
}
