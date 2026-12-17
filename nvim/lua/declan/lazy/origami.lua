return {
	"chrisgrieser/nvim-origami",
	event = "VeryLazy",
	init = function()
		vim.opt.foldlevel = 99
		vim.opt.foldlevelstart = 99
		vim.opt.foldcolumn = "1"
		vim.opt.fillchars:append({ foldopen = "▾", foldclose = "▸", foldsep = " " })
	end,
	opts = {
		autoFold = { enabled = false },
		foldKeymaps = { setup = false },
		foldtext = { diagnosticsCount = false },
	},
}
