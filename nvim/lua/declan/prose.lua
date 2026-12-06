-- Buffer settings shared by prose filetypes (markdown, text).
-- Called from after/ftplugin/ so these settings win over the runtime defaults.
local M = {}
local cursor_namespace = vim.api.nvim_create_namespace("declan.prose.cursor")
local reflow_group = vim.api.nvim_create_augroup("DeclanProse", { clear = false })

local function markdown_paragraph(row)
	local ok, parser = pcall(vim.treesitter.get_parser, 0, "markdown")
	if not ok then
		return
	end
	local line = vim.api.nvim_buf_get_lines(0, row, row + 1, false)[1]:gsub("%s+$", "")
	if line == "" then
		return
	end
	-- The line's text also finds the paragraph when the cursor is on a list marker.
	local node = parser:parse()[1]:root():named_descendant_for_range(row, #line - 1, row, #line - 1)
	while node and node:type() ~= "paragraph" do
		node = node:parent()
	end
	if not node or node:parent():type() == "setext_heading" then
		return
	end
	local first, first_column, last, end_col = node:range()
	if end_col == 0 then
		last = last - 1
	end
	for _, paragraph_line in ipairs(vim.api.nvim_buf_get_lines(0, first, last + 1, false)) do
		-- Two trailing spaces or a backslash are intentional Markdown breaks.
		if paragraph_line:match("  $") or paragraph_line:match("\\$") then
			return
		end
	end
	return first, last, first_column
end

local function format_paragraph(first, last, first_column, cursor)
	local mark = vim.api.nvim_buf_set_extmark(0, cursor_namespace, cursor[1] - 1, cursor[2], {})
	local original = vim.api.nvim_buf_get_lines(0, first, last + 1, false)
	local lines, position =
		require("declan.markdown_wrap").wrap(original, first_column, vim.bo.textwidth, { cursor[1] - first, cursor[2] })
	if lines then
		if not vim.deep_equal(lines, original) then
			pcall(vim.cmd.undojoin)
			vim.api.nvim_buf_set_lines(0, first, last + 1, false, lines)
		end
		if cursor[1] > first and cursor[1] <= last + 1 then
			vim.api.nvim_buf_del_extmark(0, cursor_namespace, mark)
			return { first + position[1] - 1, position[2] }
		end
	else
		pcall(vim.cmd.undojoin)
		local motion = first == last and "w" or (last - first) .. "j"
		vim.cmd.normal({
			args = { (first + 1) .. "G0gw" .. motion },
			bang = true,
			mods = { silent = true, keepjumps = true },
		})
	end
	position = vim.api.nvim_buf_get_extmark_by_id(0, cursor_namespace, mark, {})
	vim.api.nvim_buf_del_extmark(0, cursor_namespace, mark)
	return position
end

local function reflow_markdown()
	if vim.bo.filetype ~= "markdown" or not vim.bo.modifiable or vim.bo.textwidth == 0 then
		return
	end
	local cursor = vim.api.nvim_win_get_cursor(0)
	local view = vim.fn.winsaveview()
	local row = vim.api.nvim_buf_line_count(0) - 1
	-- Work upward so wrapping a later paragraph cannot move earlier ranges.
	while row >= 0 do
		local first, last, first_column = markdown_paragraph(row)
		if first then
			local position = format_paragraph(first, last, first_column, cursor)
			cursor = { position[1] + 1, position[2] }
			row = first - 1
		else
			row = row - 1
		end
	end
	view.lnum, view.col, view.curswant = cursor[1], cursor[2], cursor[2]
	vim.fn.winrestview(view)
end

function M.setup()
	vim.opt_local.textwidth = 80
	-- n recognizes list markers and preserves continuation indentation.
	vim.opt_local.formatoptions:append("tn")
	vim.opt_local.formatoptions:remove("l")
	if vim.bo.filetype == "markdown" then
		-- Keep pasted text and structures excluded from source reflow visible.
		vim.opt_local.wrap = true
		vim.opt_local.linebreak = true
		vim.opt_local.breakindent = true
		-- Native automatic wrapping can join code and other Markdown structures.
		-- Reflow all syntax paragraphs on save, leaving manual breaks alone while editing.
		vim.opt_local.formatoptions:remove({ "a", "t", "c" })
		-- Treesitter indentation overrides the continuation indent computed by n.
		vim.bo.indentexpr = ""
		vim.api.nvim_clear_autocmds({ group = reflow_group, buffer = 0 })
		vim.api.nvim_create_autocmd("BufWritePre", {
			group = reflow_group,
			buffer = 0,
			callback = reflow_markdown,
			desc = "Reflow all Markdown paragraphs on save",
		})
	end
	vim.opt_local.list = false
end

return M
