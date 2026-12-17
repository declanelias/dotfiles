return {
	"shaunsingh/nord.nvim",
	dependencies = {
		{ "zenbones-theme/zenbones.nvim", dependencies = { "rktjmp/lush.nvim" } },
	},
	lazy = false,
	priority = 1000,
	config = function()
		vim.o.background = "dark"
		vim.g.nord_disable_background = true
		vim.cmd.colorscheme("nord")
	end,
}
