-- Leader key (Space)
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Editor basics
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.expandtab = true
vim.opt.shiftwidth = 2
vim.opt.tabstop = 2
vim.opt.signcolumn = "yes"
vim.opt.completeopt = { "menu", "menuone", "noselect" }

-- Built-in Neovim 0.12 package manager (auto-installs on first launch)
local gh = "https://github.com"
vim.pack.add({
  gh .. "/nvim-lua/plenary.nvim",
  gh .. "/nvim-tree/nvim-web-devicons",
  gh .. "/nvim-telescope/telescope.nvim",
})

-- Telescope setup & keymaps (uses your installed `fd` and `ripgrep`)
local telescope = require("telescope")
local builtin = require("telescope.builtin")

telescope.setup({
  defaults = {
    file_ignore_patterns = { "^.git/" },
  },
  pickers = {
    find_files = {
      hidden = true,
    },
  },
})

vim.keymap.set("n", "<leader>ff", builtin.find_files, { desc = "Telescope find files" })
vim.keymap.set("n", "<leader>fg", builtin.live_grep, { desc = "Telescope live grep" })
vim.keymap.set("n", "<leader>fb", builtin.buffers, { desc = "Telescope buffers" })
vim.keymap.set("n", "<leader>fh", builtin.help_tags, { desc = "Telescope help tags" })
vim.keymap.set("n", "<leader>fd", builtin.diagnostics, { desc = "Telescope workspace diagnostics" })

-- Diagnostic display & floating popup config
vim.diagnostic.config({
  virtual_text = true,
  severity_sort = true,
  float = {
    border = "rounded",
    source = "if_many",
  },
})

vim.keymap.set("n", "<leader>e", vim.diagnostic.open_float, { desc = "Show line diagnostics" })
vim.keymap.set("n", "<leader>q", vim.diagnostic.setloclist, { desc = "Open diagnostic list" })

-- Native LSP: nixd (Nix)
vim.lsp.config("nixd", {
  cmd = { "nixd" },
  filetypes = { "nix" },
  root_markers = { "flake.nix", ".git" },
  settings = {
    nixd = {
      nixpkgs = {
        expr = 'import (builtins.getFlake "/home/etheisen/nixos-config").inputs.nixos-raspberrypi.inputs.nixpkgs { }',
      },
      formatting = {
        command = { "nix", "fmt" },
      },
      options = {
        nixos = {
          expr = '(builtins.getFlake "/home/etheisen/nixos-config").nixosConfigurations.capybara.options',
        },
      },
    },
  },
})

-- Native LSP: basedpyright & ruff (Python)
vim.lsp.config("basedpyright", {
  cmd = { "basedpyright-langserver", "--stdio" },
  filetypes = { "python" },
  root_markers = { "pyproject.toml", "setup.py", ".git" },
})

vim.lsp.config("ruff", {
  cmd = { "ruff", "server" },
  filetypes = { "python" },
  root_markers = { "pyproject.toml", "ruff.toml", ".git" },
})

vim.lsp.enable({ "nixd", "basedpyright", "ruff" })

-- Enable built-in LSP autocomplete & format on save
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(args)
    local client = vim.lsp.get_client_by_id(args.data.client_id)
    if client and client:supports_method("textDocument/completion") then
      vim.lsp.completion.enable(true, client.id, args.buf, { autotrigger = true })
    end
  end,
})

vim.api.nvim_create_autocmd("BufWritePre", {
  pattern = { "*.nix", "*.py" },
  callback = function()
    vim.lsp.buf.format({ async = false })
  end,
})

