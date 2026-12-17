local path = vim.fn.tempname() .. ".md"
local function check_save()
	vim.cmd.enew()
	vim.bo.swapfile, vim.bo.undofile = false, false
	vim.api.nvim_buf_set_name(0, path)
	vim.bo.filetype = "markdown"
	require("obsidian").get_client().opts.disable_frontmatter = true

	local link = "[guide](https://example.org/" .. string.rep("long/", 14) .. ")"
	local words = string.rep("word ", 15) .. "last"
	local paragraph = words .. " next"
	local source = { "# Heading", "", paragraph, "", "See " .. link .. " here.", "", "```", paragraph, "```" }
	local expected = { "# Heading", "", words, "next", "", "See", link, "here.", "", "```", paragraph, "```" }

	vim.api.nvim_paste(table.concat(source, "\n"), false, -1)
	assert(vim.deep_equal(vim.api.nvim_buf_get_lines(0, 0, -1, false), source), "Paste changed the source")
	for _ = 1, 2 do
		vim.cmd("silent write")
		local saved = vim.fn.readfile(path)
		assert(vim.deep_equal(saved, expected), vim.inspect(saved))
	end
end

local ok, err = pcall(check_save)
vim.fn.delete(path)
if not ok then
	print(err)
	vim.cmd.cquit()
end
print("Markdown paste, save-only wrapping, long links, code fences and repeat saves passed.")
vim.cmd("qa!")
