return {
  { "catppuccin/nvim", name = "catppuccin", priority = 1000 },
  { "LazyVim/LazyVim", opts = { colorscheme = "catppuccin" } },
  { "tpope/vim-fugitive", cmd = { "Git", "G", "Gdiffsplit", "Gread", "Gwrite" } },
  { "christoomey/vim-tmux-navigator", lazy = false },
  {
    "mason-org/mason.nvim",
    opts = function(_, opts)
      opts.ensure_installed = opts.ensure_installed or {}
      vim.list_extend(opts.ensure_installed, { "graphql-language-service-cli", "prettier" })
    end,
  },
  {
    "neovim/nvim-lspconfig",
    opts = { servers = { graphql = { filetypes = { "graphql", "javascriptreact", "typescriptreact" } } } },
  },
  {
    "stevearc/conform.nvim",
    opts = {
      formatters_by_ft = {
        graphql = { "prettier" },
        markdown = { "prettier" },
      },
    },
  },
}
