return {
	{
		"igorlfs/nvim-lsp-file-operations",
		dependencies = {
			"nvim-lua/plenary.nvim",
			"nvim-tree/nvim-tree.lua",
		},
	},
	{
		"neovim/nvim-lspconfig",
		dependencies = {
			"saghen/blink.cmp",
			"mason-org/mason.nvim",
			"mason-org/mason-lspconfig.nvim",
			"WhoIsSethDaniel/mason-tool-installer.nvim",
		},
		config = function()
			local mason = require("mason")
			local masonLsp = require("mason-lspconfig")
			local configs = require("user.plugins.lsp.configs")

			mason.setup({
				PATH = "append",
			})
			masonLsp.setup({
				automatic_enable = false,
			})

			-- Install the binary for every server we enable. run_on_start lets a
			-- fresh nvim self-provision its servers on first launch (e.g. under
			-- Coder, where the chezmoi bootstrap is skipped) and reinstall any that
			-- go missing; the chezmoi bootstrap installs them eagerly via
			-- :MasonToolsInstallSync. auto_update stays off so launches only install
			-- what's missing instead of upgrading tools out from under us.
			require("mason-tool-installer").setup({
				ensure_installed = configs.mason_packages(),
				run_on_start = true,
				auto_update = false,
			})

			configs.setup()
			require("user.plugins.lsp.handlers").setup()
			require("user.plugins.lsp.file-operations")
		end,
	},
}
