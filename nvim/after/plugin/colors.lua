-- markview blends its heading/callout backgrounds against Normal's bg, but the
-- colorscheme leaves Normal transparent. Keep the existing Zenwritten terminal
-- background as its blend target, even though syntax now uses Nord.
vim.g.markview_dark_bg = "#191919"

function SetColor(color)
	color = color or "nord"
	vim.cmd.colorscheme(color)
	-- Nord's background option does not cover floating windows.
	local normal_float = vim.api.nvim_get_hl(0, { name = "NormalFloat", link = false })
	normal_float.bg = nil
	vim.api.nvim_set_hl(0, "NormalFloat", normal_float)

	-- Keep Markdown within Nord: bold body text for table headers, its existing
	-- function blue for headings and links. Scope these overrides to Markdown.
	local heading = vim.api.nvim_get_hl(0, { name = "Normal", link = false })
	heading.bold = true
	vim.api.nvim_set_hl(0, "@markup.heading.markdown", heading)
	local link = vim.api.nvim_get_hl(0, { name = "Function", link = false })
	local title = vim.tbl_extend("force", heading, { fg = link.fg })
	for level = 1, 6 do
		vim.api.nvim_set_hl(0, "@markup.heading." .. level .. ".markdown", title)
	end
	link.underline = true
	for _, capture in ipairs({ "@markup.link", "@markup.link.label", "@markup.link.url" }) do
		vim.api.nvim_set_hl(0, capture .. ".markdown_inline", link)
	end

	-- oil-git initializes before the colorscheme, which clears its highlight
	-- groups while leaving the status symbols in place. Restore familiar VS Code
	-- Git decoration colors after every colorscheme change.
	local oil_git_colors = {
		OilGitAdded = "#81b88b",
		OilGitModified = "#e2c08d",
		OilGitModifiedStaged = "#e2c08d",
		OilGitModifiedUnstaged = "#e2c08d",
		OilGitRenamed = "#73c991",
		OilGitCopied = "#73c991",
		OilGitDeleted = "#c74e39",
		OilGitConflict = "#e4676b",
		OilGitUntracked = "#73c991",
		OilGitIgnored = "#8c8c8c",
		OilGitBranch = "#8db9e2",
	}
	for group, foreground in pairs(oil_git_colors) do
		vim.api.nvim_set_hl(0, group, { fg = foreground })
	end
end

SetColor()
