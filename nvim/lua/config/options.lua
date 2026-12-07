-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

vim.filetype.add({
  extension = {
    uss = "css",
  },
  pattern = {
    ["%.gitlab%-ci%.ya?ml"] = "yaml.gitlab",
    -- helm-ls.nvim's ftdetect marks these as helm unconditionally; only do it inside a chart
    [".*/templates/.+%.ya?ml"] = {
      function(path)
        return vim.fs.root(path, "Chart.yaml") and "helm" or "yaml"
      end,
      { priority = 10 },
    },
    ["values.*%.ya?ml"] = {
      function(path)
        local in_chart = vim.uv.fs_stat(vim.fs.joinpath(vim.fs.dirname(path), "Chart.yaml"))
        return in_chart and "yaml.helm-values" or "yaml"
      end,
      { priority = 10 },
    },
  },
})

vim.opt.swapfile = false
