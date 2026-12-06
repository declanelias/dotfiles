return {
	"petertriho/nvim-scrollbar",
	-- v2 changes the setup API; keep the supported v1 configuration together.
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
