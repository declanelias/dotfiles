return {
	"shaunsingh/nord.nvim",
	dependencies = {
		-- Keep the existing grayscale statusline.
		{ "zenbones-theme/zenbones.nvim", dependencies = { "rktjmp/lush.nvim" } },
	},
	-- Apply the theme before eager UI plugins compute their highlight groups.
	lazy = false,
	priority = 1000,
	init = function()
		vim.o.background = "dark"
		-- Keep Ghostty's existing background behind the editor.
		vim.g.nord_disable_background = true
	end,
}
