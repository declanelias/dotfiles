-- Reflow link-bearing paragraphs by displayed link-label width.
-- All positions are byte offsets; widths use Neovim's display-cell measurement.
local M = {}

local function paragraph_text(lines, first_column, cursor)
	local prefix = lines[1]:sub(1, first_column)
	local _, quotes = prefix:gsub(">", "")
	local parts, offset, cursor_offset = {}, 0, 1
	for row, line in ipairs(lines) do
		local body = line:sub(first_column + 1)
		if row > 1 then
			body = line:gsub("^%s*", "")
			for _ = 1, quotes do
				body = body:gsub("^>%s*", "", 1)
			end
		end
		local removed = #line - #body
		body = body:gsub("%s+$", "")
		if row == cursor[1] then
			cursor_offset = offset + math.max(0, math.min(cursor[2] - removed, #body)) + 1
		end
		parts[#parts + 1] = body
		offset = offset + #body + 1
	end
	return table.concat(parts, " "), prefix, cursor_offset
end

local function inline_links(text)
	local ok, parser = pcall(vim.treesitter.get_string_parser, text, "markdown_inline")
	if not ok then
		return {}
	end
	local links = {}
	local function visit(node)
		if node:type() == "inline_link" then
			for child in node:iter_children() do
				if child:type() == "link_text" then
					local _, first, _, last = node:range()
					links[first + 1] = {
						last = last,
						label = vim.treesitter.get_node_text(child, text),
					}
					return
				end
			end
		end
		for child in node:iter_children() do
			visit(child)
		end
	end
	visit(parser:parse()[1]:root())
	return links
end

local function words(text, links)
	local result, first, visible, position = {}, nil, {}, 1
	local function finish(last)
		if first then
			result[#result + 1] = { first = first, last = last, width = vim.fn.strdisplaywidth(table.concat(visible)) }
		end
		first, visible = nil, {}
	end
	while position <= #text do
		if text:sub(position, position):match("%s") then
			finish(position - 1)
			position = position + 1
		else
			first = first or position
			local link = links[position]
			if link then
				visible[#visible + 1] = link.label
				position = link.last + 1
			else
				-- Collect bytes; measure the complete word so Unicode stays intact.
				visible[#visible + 1] = text:sub(position, position)
				position = position + 1
			end
		end
	end
	finish(#text)
	return result
end

-- Return nil for paragraphs without inline links so native formatting owns them.
-- Cursor rows are one-based relative to the paragraph, columns are zero-based.
function M.wrap(lines, first_column, textwidth, cursor)
	local text, prefix, cursor_offset = paragraph_text(lines, first_column, cursor)
	local links = inline_links(text)
	if not next(links) then
		return
	end
	local continuation = prefix:gsub("[^%s>]", " ")
	local output, line, width, has_word = {}, prefix, vim.fn.strdisplaywidth(prefix), false
	local next_cursor
	for _, word in ipairs(words(text, links)) do
		local separator = has_word and " " or ""
		if has_word and width + #separator + word.width > textwidth then
			output[#output + 1] = line
			line, width, has_word = continuation, vim.fn.strdisplaywidth(continuation), false
			separator = ""
		end
		local column = #line + #separator
		if not next_cursor and cursor_offset <= word.last + 1 then
			next_cursor = { #output + 1, column + math.max(0, cursor_offset - word.first) }
		end
		line = line .. separator .. text:sub(word.first, word.last)
		width, has_word = width + #separator + word.width, true
	end
	output[#output + 1] = line
	if cursor[1] == 1 and cursor[2] < first_column then
		next_cursor = cursor
	end
	return output, next_cursor or { #output, #line }
end

return M
