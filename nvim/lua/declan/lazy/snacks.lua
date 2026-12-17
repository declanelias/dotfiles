local function rename_file()
	local from = vim.api.nvim_buf_get_name(0)
	if vim.bo.buftype ~= "" or vim.bo.modified or vim.fn.filereadable(from) == 0 then
		return vim.notify("Save the file before renaming it", vim.log.levels.WARN)
	end
	vim.ui.input({ prompt = "Rename file: ", default = vim.fn.expand("%"), completion = "file" }, function(to)
		if not to or to == "" or vim.fn.fnamemodify(to, ":p") == from then
			return
		end
		if vim.uv.fs_lstat(to) then
			return vim.notify("Destination already exists", vim.log.levels.WARN)
		end
		require("snacks").rename.rename_file({ from = from, to = to })
	end)
end

local function pick(source)
	return function()
		require("snacks").picker.pick(source)
	end
end

local function focus_explorer()
	local explorer = require("snacks").picker.get({ source = "explorer" })[1]
	if explorer and vim.bo.buftype == "" then
		explorer:focus("list")
	else
		vim.cmd.normal({ vim.v.count1 .. vim.keycode("<C-h>"), bang = true })
	end
end

local search_excludes = { "node_modules", "dist", "target" }

return {
	"folke/snacks.nvim",
	lazy = false,
	priority = 1000,
	opts = {
		bigfile = { enabled = true },
		explorer = { enabled = true },
		indent = { enabled = true, animate = { enabled = false } },
		words = { enabled = true },
		picker = {
			enabled = true,
			sources = {
				explorer = {
					hidden = true,
					ignored = true,
					exclude = { "**/.git" },
					diagnostics = false,
					win = { list = { keys = { ["/"] = false, ["<C-l>"] = "focus_editor" } } },
					actions = {
						focus_editor = function(picker)
							vim.api.nvim_set_current_win(picker.main)
						end,
					},
				},
				files = { exclude = search_excludes },
				grep = { exclude = search_excludes },
				git_files = { untracked = true },
			},
		},
	},
	keys = {
		{ "<leader>cR", rename_file, desc = "Rename current file" },
		{ "<leader>e", pick("explorer"), desc = "Toggle file explorer" },
		{ "<C-h>", focus_explorer, desc = "Focus open Explorer from editor" },
		{ "<leader><space>", pick("smart"), desc = "Smart file search" },
		{ "<leader>ff", pick("files"), desc = "Find files" },
		{ "<leader>fg", pick("grep"), desc = "Live grep" },
		{ "<leader>fs", "<cmd>lua Snacks.picker.grep({ regex = false })<cr>", desc = "Find literal text" },
		{ "<leader>fb", pick("buffers"), desc = "Find buffers" },
		{ "<leader>fc", pick("git_status"), desc = "Changed files" },
		{ "<leader>fr", pick("recent"), desc = "Recent files" },
		{ "<leader>fR", pick("git_files"), desc = "Git files" },
		{ "<leader>fj", pick("jumps"), desc = "Jump history" },
		{ "<leader>ss", pick("lsp_symbols"), desc = "Document symbols" },
		{ "<leader>sS", pick("lsp_workspace_symbols"), desc = "Workspace symbols" },
		{ "<leader>sh", pick("help"), desc = "Help tags" },
		{ "<leader>sk", pick("keymaps"), desc = "Keymaps" },
		{ "<leader>su", pick("undo"), desc = "Undo history" },
		{ "<leader>gg", "<cmd>lua Snacks.lazygit()<cr>", desc = "Open Lazygit" },
		{ "<leader>gp", pick("gh_pr"), desc = "GitHub pull requests" },
		{ "<leader>gi", pick("gh_issue"), desc = "GitHub issues" },
		{ "<leader>z", "<cmd>lua Snacks.zen()<cr>", desc = "Toggle Zen mode" },
	},
}
