return {
  {
    "nvim-lualine/lualine.nvim",
    opts = function(_, opts)
      if vim.g.colors_name ~= "material" then
        return
      end
      -- material's transparent background sets its bg to "NONE", which lualine uses as the mode text color
      local theme = require("lualine.utils.loader").load_theme("material")
      for _, mode in pairs(theme) do
        if mode.a and mode.a.fg == "NONE" then
          mode.a.fg = "#212121"
        end
      end
      opts.options.theme = theme
    end,
  },
}
