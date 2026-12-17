local c = require("declan.kiln")
local gruvbox = require("gruvbox")

vim.o.background = "dark"
gruvbox.setup({
	contrast = "hard",
	italic = { strings = false },
	palette_overrides = {
		dark0_hard = c.background,
		dark1 = c.line,
		dark2 = "#363b2b",
		dark3 = "#515641",
		dark4 = c.gutter,
		light1 = c.text,
		light2 = c.type,
		light3 = c.field,
		light4 = c.muted,
		gray = c.gutter,
		bright_red = c.error,
		bright_green = c.object,
		bright_yellow = c.amber,
		bright_blue = c.muted,
		bright_purple = c.generic,
		bright_aqua = c.keyword,
		bright_orange = c.method,
	},
})
gruvbox.load()
vim.g.colors_name = "kiln"

local function highlight(groups, style)
	for group in groups:gmatch("%S+") do
		vim.api.nvim_set_hl(0, group, style)
	end
end

highlight("SignColumn FoldColumn", { fg = c.gutter, bg = c.background })
highlight("CursorLineNr", { fg = c.amber, bg = c.line, bold = true })
highlight("NonText Whitespace SnacksIndent", { fg = c.guide })
highlight("SnacksIndentScope WinSeparator", { fg = "#444b34" })
highlight("NormalFloat", { fg = c.text, bg = c.status })
highlight("Comment", { fg = "#828972" })
highlight("Statement Keyword Conditional Repeat Exception StorageClass @keyword.operator", { fg = c.keyword })
highlight("Operator", { fg = c.operator })
highlight("Delimiter", { fg = c.punctuation })
highlight("Identifier @variable", { fg = c.text })
highlight("String Character", { fg = c.field })
highlight("Number Float Boolean", { fg = c.number })
highlight("Function @function.builtin @function.macro", { fg = c.method, bold = true })
highlight("Type Typedef Structure @constructor @lsp.type.selfTypeKeyword", { fg = c.type, bold = true })
highlight("@type.builtin @lsp.type.builtinType", { fg = c.primitive })
highlight("@lsp.type.typeParameter", { fg = c.generic, bold = true })
highlight("@variable.builtin @variable.receiver @lsp.type.selfKeyword", { fg = c.object })
highlight("@variable.member @property", { fg = c.field })
highlight("@variable.parameter @lsp.type.parameter", { fg = c.parameter })
