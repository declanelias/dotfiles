local prettier = { "prettierd", "prettier", stop_after_first = true }

return {
	"stevearc/conform.nvim",
	event = { "BufWritePre" },
	cmd = { "ConformInfo" },
	opts = {
		formatters = {
			prettier_markdown = {
				inherit = "prettier",
				prepend_args = { "--prose-wrap", "always", "--print-width", "80" },
			},
		},
		formatters_by_ft = {
			lua = { "stylua" },
			python = { "black" },
			javascript = prettier,
			typescript = prettier,
			typescriptreact = prettier,
			javascriptreact = prettier,
			json = prettier,
			jsonc = prettier,
			yaml = prettier,
			markdown = { "prettier_markdown" },
			["markdown.mdx"] = prettier,
			toml = { "taplo" },
			sh = { "shfmt" },
			rust = { "rustfmt" },
			c = { "clang-format" },
			cpp = { "clang-format" },
		},
		format_on_save = {
			timeout_ms = 2000,
			lsp_format = "fallback",
		},
	},
}
