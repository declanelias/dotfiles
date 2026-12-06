-- GitHub pull-request review: threads, suggestions, notes, and review submission.
-- AtlasDiff is pinned as the review viewer because Atlas's CodeDiff integration
-- relies on CodeDiff internals; CodeDiff remains the viewer for local changes.
return {
	"emrearmagan/atlas.nvim",
	cmd = "Atlas",
	dependencies = { "nvim-tree/nvim-web-devicons" },
	opts = {
		-- Atlas's own statusline sets the global `laststatus = 3` on load; keep
		-- lualine and per-window statuslines everywhere instead.
		ui = {
			statusline = { enable = false },
		},
		-- Atlas enables only the providers listed here; GitHub uses the active `gh` account.
		providers = {
			github = {},
		},
		pulls = {
			-- Dashboard tabs: Atlas's default "Me" view (restated, because setting
			-- views replaces the default) plus My PRs.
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
