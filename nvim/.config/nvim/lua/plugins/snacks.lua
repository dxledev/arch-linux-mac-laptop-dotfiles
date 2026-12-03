local function configure_files(options)
  options.exclude = vim.list_extend(options.exclude or {}, require("config.cmake").picker_excludes(options.cwd))
  return options
end

return {
  {
    "nvim-mini/mini.icons",
    opts = {
      file = {
        Makefile = { glyph = "", hl = "MiniIconsYellow" },
      },
      extension = {
        tpp = { glyph = "󰬁", hl = "MiniIconsAzure" },
      },
    },
  },
  {
    "folke/snacks.nvim",
    keys = {
      { "<leader>e", "<leader>fE", desc = "Explorer Snacks (cwd)", remap = true },
      { "<leader>E", "<leader>fe", desc = "Explorer Snacks (root dir)", remap = true },
    },
    opts = {
      picker = {
        sources = {
          files = {
            config = configure_files,
            hidden = true,
            no_ignore = true,
          },
        },
      },
    },
  },
}
