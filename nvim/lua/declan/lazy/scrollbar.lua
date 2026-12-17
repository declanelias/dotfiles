return {
	"petertriho/nvim-scrollbar",
	branch = "v1",
	event = { "BufReadPost", "BufNewFile" },
	dependencies = { "lewis6991/gitsigns.nvim" },
	opts = {
		excluded_buftypes = { "acwrite", "nofile", "prompt", "quickfix", "terminal" },
		handlers = {
			gitsigns = true,
		},
	},
}
