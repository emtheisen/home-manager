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

require("nvim-web-devicons").setup()

-- Telescope setup & keymaps (uses installed `fd` and `ripgrep`)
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

-- Native LSP: nixd (Nix) - decoupled from nixos-config & hostname-aware
local hm_flake = vim.fn.expand("~/.config/home-manager")
local hostname = vim.uv.os_gethostname()
local hm_target = (hostname == "pop-os" or hostname == "meerkat") and ("etheisen@" .. hostname)
	or "etheisen@aarch64-linux"

vim.lsp.config("nixd", {
	cmd = { "nixd" },
	filetypes = { "nix" },
	root_markers = { "flake.nix", ".git" },
	settings = {
		nixd = {
			nixpkgs = {
				expr = string.format('import (builtins.getFlake "%s").inputs.nixpkgs { }', hm_flake),
			},
			formatting = {
				command = { "nix", "fmt" },
			},
			options = {
				["home-manager"] = {
					expr = string.format(
						'(builtins.getFlake "%s").homeConfigurations."%s".options',
						hm_flake,
						hm_target
					),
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

-- Native LSP: clangd (C / C++)
vim.lsp.config("clangd", {
	cmd = { "clangd", "--background-index" },
	filetypes = { "c", "cpp", "objc", "objcpp" },
	root_markers = { "compile_commands.json", "CMakeLists.txt", "meson.build", ".git" },
})

-- Native LSP: elixir-ls (Elixir)
vim.lsp.config("elixirls", {
	cmd = { "elixir-ls" },
	filetypes = { "elixir", "eelixir", "heex", "surface" },
	root_markers = { "mix.exs", ".git" },
})

-- Native LSP: elp (Erlang)
vim.lsp.config("elp", {
	cmd = { "elp", "server" },
	filetypes = { "erlang" },
	root_markers = { "rebar.config", "erlang.mk", ".git" },
})

-- Native LSP: hls (Haskell)
vim.lsp.config("hls", {
	cmd = { "haskell-language-server-wrapper", "--lsp" },
	filetypes = { "haskell", "lhaskell", "cabal" },
	root_markers = { "hie.yaml", "cabal.project", "stack.yaml", ".git" },
})

-- Native LSP: gopls (Go)
vim.lsp.config("gopls", {
	cmd = { "gopls" },
	filetypes = { "go", "gomod", "gowork", "gotmpl" },
	root_markers = { "go.work", "go.mod", ".git" },
})

-- Native LSP: lua_ls (Lua / LuaJIT / Neovim config)
vim.lsp.config("lua_ls", {
	cmd = { "lua-language-server" },
	filetypes = { "lua" },
	root_markers = { ".luarc.json", ".luarc.jsonc", ".stylua.toml", "stylua.toml", "selene.toml", ".git" },
	settings = {
		Lua = {
			runtime = { version = "LuaJIT" },
			diagnostics = { globals = { "vim" } },
			workspace = {
				library = vim.api.nvim_get_runtime_file("", true),
				checkThirdParty = false,
			},
			telemetry = { enable = false },
		},
	},
})

vim.lsp.enable({
	"nixd",
	"basedpyright",
	"ruff",
	"clangd",
	"elixirls",
	"elp",
	"hls",
	"gopls",
	"lua_ls",
})

-- Enable built-in LSP autocomplete on attach
vim.api.nvim_create_autocmd("LspAttach", {
	callback = function(args)
		local client = vim.lsp.get_client_by_id(args.data.client_id)
		if client and client:supports_method("textDocument/completion") then
			vim.lsp.completion.enable(true, client.id, args.buf, { autotrigger = true })
		end
	end,
})

-- Format Nix, Python, C/C++, Elixir, Erlang, Haskell, and Go via LSP on save
vim.api.nvim_create_autocmd("BufWritePre", {
	pattern = {
		"*.nix",
		"*.py",
		"*.c",
		"*.cpp",
		"*.h",
		"*.hpp",
		"*.ex",
		"*.exs",
		"*.erl",
		"*.hrl",
		"*.hs",
		"*.go",
	},
	callback = function()
		vim.lsp.buf.format({ async = false })
	end,
})

-- Format Lua scripts with stylua on save (with undo guard on syntax error)
vim.api.nvim_create_autocmd("BufWritePre", {
	pattern = { "*.lua" },
	callback = function()
		local view = vim.fn.winsaveview()
		vim.cmd("silent! %!stylua -")
		if vim.v.shell_error ~= 0 then
			vim.cmd("silent undo")
		end
		vim.fn.winrestview(view)
	end,
})

-- Format shell scripts with shfmt on save (with undo guard on syntax error)
vim.api.nvim_create_autocmd("BufWritePre", {
	pattern = { "*.sh", "*.bash" },
	callback = function()
		local view = vim.fn.winsaveview()
		vim.cmd("silent! %!shfmt -i 2 -ci")
		if vim.v.shell_error ~= 0 then
			vim.cmd("silent undo")
		end
		vim.fn.winrestview(view)
	end,
})
