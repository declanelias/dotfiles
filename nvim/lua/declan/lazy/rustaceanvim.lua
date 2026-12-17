return {
	"mrcjkb/rustaceanvim",
	version = "^9",
	lazy = false,
	init = function()
		vim.g.rustaceanvim = {
			server = {
				default_settings = {
					["rust-analyzer"] = {
						cargo = { targetDir = true },
						check = { command = "check", workspace = false, allTargets = false },
					},
				},
			},
		}
	end,
	keys = {
		{ "<leader>xr", "<cmd>RustLsp renderDiagnostic<cr>", ft = "rust", desc = "Render full rustc diagnostic" },
		{ "<leader>xe", "<cmd>RustLsp explainError<cr>", ft = "rust", desc = "Explain Rust error" },
	},
}
