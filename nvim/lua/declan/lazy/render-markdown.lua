return {
	"MeanderingProgrammer/render-markdown.nvim",
	ft = "markdown",
	cmd = "RenderMarkdown",
	dependencies = { "nvim-treesitter/nvim-treesitter" },
	keys = {
		{
			"<leader>um",
			"<cmd>RenderMarkdown buf_toggle<CR>",
			mode = "n",
			ft = "markdown",
			desc = "Toggle Markdown rendering for this buffer",
		},
	},
	opts = {
		-- Keep the surrounding document rendered while editing the current line.
		render_modes = { "n", "c", "i" },
		anti_conceal = { enabled = true, above = 0, below = 0 },
		heading = {
			-- Use the built-in H1–H6 icons; color alone marks headings, with no
			-- background band. An empty list replaces the plugin's H1–H6 Bg groups.
			position = "inline",
			backgrounds = {},
			foregrounds = { "@markup.heading.1.markdown" },
		},
		-- Treesitter conceals Markdown link syntax; this disables decorative icons.
		link = { enabled = false },
		pipe_table = { head = "@markup.heading.markdown", row = "Normal" },
		indent = { enabled = true, per_level = 2, skip_level = 1, skip_heading = false, icon = "" },
		sign = { enabled = false },
	},
}
