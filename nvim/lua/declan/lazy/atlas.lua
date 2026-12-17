return {
	"emrearmagan/atlas.nvim",
	cmd = "Atlas",
	dependencies = { "nvim-tree/nvim-web-devicons" },
	opts = {
		ui = {
			statusline = { enable = false },
		},
		providers = {
			github = {},
		},
		pulls = {
			github = {
				views = {
					{ name = "Me", key = "1", layout = "compact", search = "involves:@me" },
					{ name = "My PRs", key = "2", layout = "compact", search = "author:@me" },
				},
			},
			diff = {
				open_cmd = "AtlasDiff",
				layout = "side-by-side",
			},
		},
	},
}
