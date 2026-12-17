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
		render_modes = { "n", "c", "i" },
		anti_conceal = { enabled = true, above = 0, below = 0 },
		heading = {
			position = "inline",
			backgrounds = {},
		},
		link = { enabled = false },
		indent = { enabled = true, per_level = 2, skip_level = 1, skip_heading = false, icon = "" },
		sign = { enabled = false },
	},
}
