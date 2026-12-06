-- Run from the dotfiles root:
-- nvim --headless '+luafile nvim/scripts/tests/markdown_wrap.lua'
local wrap = require("declan.markdown_wrap").wrap

local function equal(actual, expected)
	assert(vim.deep_equal(actual, expected), "expected " .. vim.inspect(expected) .. ", got " .. vim.inspect(actual))
end

local function formatting_cases()
	local destination = "https://example.com/" .. string.rep("long-path/", 20)
	equal(wrap({ "intro [label](" .. destination .. ") more words here" }, 0, 22, { 1, 0 }), {
		"intro [label](" .. destination .. ") more words",
		"here",
	})
	equal(wrap({ 'a [x](https://host/a(b) "long title") b c d' }, 0, 7, { 1, 0 }), {
		'a [x](https://host/a(b) "long title") b c',
		"d",
	})
	equal(wrap({ "[one](url), [two](other-url) three four" }, 0, 14, { 1, 0 }), {
		"[one](url), [two](other-url) three",
		"four",
	})
	for _, prefix in ipairs({ "- ", "  1. ", "> ", "> - " }) do
		equal(wrap({ prefix .. "intro [label](url) more words here" }, #prefix, 20 + #prefix, { 1, 0 }), {
			prefix .. "intro [label](url) more",
			prefix:gsub("[^%s>]", " ") .. "words here",
		})
	end
	equal(wrap({ "- intro [link with", "  multiple words](url) more words" }, 2, 26, { 2, 4 }), {
		"- intro",
		"  [link with multiple words](url)",
		"  more words",
	})
	equal(wrap({ "界界 [字](url) é é more words" }, 0, 12, { 1, 0 }), {
		"界界 [字](url) é é",
		"more words",
	})
	equal(wrap({ "`[fake](url)` ordinary words" }, 0, 12, { 1, 0 }), nil)
	equal(wrap({ "\\[fake](url) ordinary words" }, 0, 12, { 1, 0 }), nil)
	equal(wrap({ "unfinished [label](url" }, 0, 12, { 1, 0 }), nil)
	local source = "before words [label](" .. destination .. ") after words"
	local column = assert(source:find("long%-path")) + 3
	local lines, cursor = wrap({ source }, 0, 12, { 1, column })
	equal(lines[cursor[1]]:sub(cursor[2] + 1, cursor[2] + 8), source:sub(column + 1, column + 8))
	local repeated, repeated_cursor = wrap(lines, 0, 12, cursor)
	equal(repeated, lines)
	equal(repeated_cursor, cursor)
end

local function buffer(lines, cursor, width)
	vim.cmd.enew({ bang = true })
	vim.bo.swapfile, vim.bo.undofile = false, false
	vim.api.nvim_buf_set_lines(0, 0, -1, false, lines)
	vim.bo.filetype = "markdown"
	vim.bo.textwidth = width or 22
	vim.api.nvim_win_set_cursor(0, cursor or { 1, 0 })
end

local function reflow()
	vim.api.nvim_exec_autocmds("BufWritePre", { buffer = 0, group = "DeclanProse" })
	return vim.api.nvim_buf_get_lines(0, 0, -1, false)
end

local function integration_cases()
	buffer({ "- intro [label](https://example.com/long/path) more words here" }, { 1, 20 }, 22)
	equal(reflow(), { "- intro [label](https://example.com/long/path) more", "  words here" })
	equal(vim.api.nvim_win_get_cursor(0), { 1, 20 })
	buffer({ "> intro [label](url) more words here" })
	equal(reflow(), { "> intro [label](url) more", "> words here" })
	for _, lines in ipairs({
		{ "# heading [link](https://example.com/long/path) more words" },
		{ "title [link](https://example.com/long/path) more words", "=====" },
		{ "```", "code [link](https://example.com/long/path) more words", "```" },
		{ "| Name | Link |", "| --- | --- |", "| Example | [link](https://example.com/long/path) |" },
		{ "intro [link](https://example.com/long/path) more words  ", "next line" },
		{ "intro [link](https://example.com/long/path) more words\\", "next line" },
	}) do
		local row = lines[1] == "```" and 2 or 1
		buffer(lines, { row, 0 })
		equal(reflow(), lines)
	end
	buffer({ "intro [label](url) more" }, { 1, 0 })
	-- Simulate a separate user edit, then ensure reflow shares that undo step.
	vim.cmd("let &undolevels = &undolevels")
	vim.cmd.normal({ args = { "A words here" }, bang = true })
	equal(reflow(), { "intro [label](url) more words", "here" })
	vim.cmd.undo()
	equal(reflow(), { "intro [label](url) more" })
	vim.cmd.redo()
	equal(reflow(), { "intro [label](url) more words", "here" })
	buffer({ "intro [label](url) more words", "here next" })
	vim.cmd("let &undolevels = &undolevels")
	vim.cmd.normal({ args = { "dw" }, bang = true })
	equal(reflow(), { "[label](url) more words here", "next" })
end

local function editing_cases()
	-- Real input and writes exercise event ordering with format-on-save plugins.
	local directory = vim.fn.tempname()
	vim.fn.mkdir(directory, "p")
	local child = vim.fn.jobstart({ vim.v.progpath, "--embed", "--headless" }, { rpc = true })
	assert(child > 0, "could not start Neovim editing test")
	local function execute(code, ...)
		return vim.rpcrequest(child, "nvim_exec_lua", code, { ... })
	end
	local function lines()
		return execute("return vim.api.nvim_buf_get_lines(0, 0, -1, false)")
	end
	local function type_and_check(keys, expected, mode)
		vim.rpcrequest(child, "nvim_input", keys)
		assert(
			vim.wait(2000, function()
				return execute("return vim.fn.mode()") == mode and vim.deep_equal(lines(), expected)
			end, 10),
			"input did not settle: "
				.. vim.inspect(lines())
				.. execute("return vim.api.nvim_exec2('verbose setlocal formatoptions?', { output = true }).output")
		)
		-- Let TextChanged/InsertLeave run; a momentary newline is not enough.
		vim.wait(100)
		equal(lines(), expected)
	end
	local index = 0
	local function reset(initial, width)
		index = index + 1
		execute(
			[[
      local path, initial, width = ...
      vim.cmd.enew({ bang = true })
      vim.bo.swapfile, vim.bo.undofile = false, false
      vim.api.nvim_buf_set_name(0, path)
      vim.bo.filetype = 'markdown'
      -- These temporary fixtures are prose tests, not new Obsidian notes.
      require('obsidian').get_client().opts.disable_frontmatter = true
      vim.bo.textwidth = width or 80
      vim.api.nvim_buf_set_lines(0, 0, -1, false, initial)
      vim.api.nvim_win_set_cursor(0, { 1, 0 })
    ]],
			directory .. "/" .. index .. ".md",
			initial,
			width
		)
	end
	local function save_and_check(expected)
		execute("vim.cmd.write()")
		equal(lines(), expected)
		equal(execute("return vim.fn.readfile(vim.api.nvim_buf_get_name(0))"), expected)
	end
	local ok, err = pcall(function()
		local existing = {
			"# Heading",
			"",
			"alpha beta gamma delta epsilon zeta",
			"",
			"intro [label](url) more words here",
			"",
			"```",
			"code stays on this long line without wrapping",
			"```",
		}
		local formatted = {
			"# Heading",
			"",
			"alpha beta gamma delta",
			"epsilon zeta",
			"",
			"intro [label](url) more words",
			"here",
			"",
			"```",
			"code stays on this long line without wrapping",
			"```",
		}
		-- Saving a loaded file must format prose away from the cursor, even
		-- without edits this session or when the cursor is on a heading/code.
		for _, row in ipairs({ 1, 3, 8 }) do
			execute(
				[[
        local path, content, row = ...
        vim.fn.writefile(content, path)
        vim.cmd.edit({ args = { path }, bang = true })
        vim.bo.swapfile, vim.bo.undofile = false, false
        vim.bo.textwidth = 22
        require('obsidian').get_client().opts.disable_frontmatter = true
        vim.api.nvim_win_set_cursor(0, { row, 0 })
      ]],
				directory .. "/existing.md",
				existing,
				row
			)
			save_and_check(formatted)
			save_and_check(formatted)
		end
		for _, blank_line in ipairs({ false, true }) do
			reset({ "one two three four" })
			type_and_check("0wwi<BS><CR>", { "one two", "three four" }, "i")
			local split = { "one two", "three four" }
			if blank_line then
				split = { "one two", "", "three four" }
				type_and_check("<CR>", split, "i")
			end
			type_and_check("<Esc>", split, "n")
			save_and_check(blank_line and split or { "one two three four" })
		end

		local pasted = {
			"alpha beta gamma delta epsilon zeta",
			"",
			"- one two three four five six seven",
			"",
			"```",
			"code stays on this long line without wrapping",
			"```",
		}
		local wrapped = {
			"alpha beta gamma delta",
			"epsilon zeta",
			"",
			"- one two three four",
			"  five six seven",
			"",
			"```",
			"code stays on this long line without wrapping",
			"```",
		}
		for _, method in ipairs({ "paste", "stream", "p", "P" }) do
			reset({ "" }, 22)
			if method == "stream" then
				vim.rpcrequest(child, "nvim_paste", pasted[1] .. "\n\n", false, 1)
				type_and_check("", { pasted[1], "", "" }, "n")
				vim.rpcrequest(child, "nvim_paste", table.concat(pasted, "\n", 3), false, 3)
			elseif method == "p" or method == "P" then
				execute("vim.fn.setreg('z', ..., 'v')", table.concat(pasted, "\n"))
				vim.rpcrequest(child, "nvim_input", '"z' .. method)
			else
				vim.rpcrequest(child, "nvim_paste", table.concat(pasted, "\n"), false, -1)
			end
			type_and_check("", pasted, "n")
			save_and_check(wrapped)
			type_and_check("u", { "" }, "n")
			type_and_check("<C-r>", wrapped, "n")
		end

		for _, label in ipairs({ "label", "[label](https://example.com/long/path)" }) do
			local source = "intro " .. label .. " something next word"
			reset({ "" }, 22)
			type_and_check("i" .. source, { source }, "i")
			type_and_check("<Esc>", { source }, "n")
			save_and_check({ "intro " .. label .. " something", "next word" })
		end
	end)
	vim.fn.jobstop(child)
	vim.fn.delete(directory, "rf")
	assert(ok, err)
end

local ok, err = pcall(function()
	formatting_cases()
	integration_cases()
	editing_cases()
end)
if not ok then
	print(err)
	vim.cmd.cquit()
else
	print(
		"Markdown wrapping: labels, Unicode, prefixes, cursor, safeguards, undo/redo, manual line breaks, and save-only reflow passed."
	)
	vim.cmd("qa!")
end
