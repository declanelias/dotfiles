-- parser names (what gets installed) vs filetypes (what triggers highlighting):
-- typescriptreact uses the tsx parser, javascriptreact uses the javascript parser
local parsers = {
	"bash",
	"haskell",
	"html",
	"javascript",
	"json",
	"kotlin",
	"lua",
	"markdown",
	"markdown_inline",
	"python",
	"rust",
	"toml",
	"tsx",
	"typescript",
	"yaml",
}
local filetypes = {
	"haskell",
	"html",
	"javascript",
	"javascriptreact",
	"json",
	"jsonc",
	"kotlin",
	"lua",
	"markdown",
	"python",
	"rust",
	"sh",
	"toml",
	"typescript",
	"typescriptreact",
	"yaml",
}

require("nvim-treesitter").setup({
	install_dir = vim.fn.stdpath("data") .. "/site",
})

require("nvim-treesitter").install(parsers)

vim.api.nvim_create_autocmd("FileType", {
	pattern = filetypes,
	callback = function()
		local ok = pcall(vim.treesitter.start)
		-- Native prose formatting owns Markdown list continuation indentation.
		if ok and vim.bo.filetype ~= "markdown" then
			vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
		end
	end,
})
