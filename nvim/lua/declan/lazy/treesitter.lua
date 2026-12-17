return {
	"nvim-treesitter/nvim-treesitter",
	build = ":TSUpdate",
	lazy = false,
	dependencies = {
		{
			"nvim-treesitter/nvim-treesitter-textobjects",
			branch = "main",
			config = function()
				local textobjects = require("nvim-treesitter-textobjects")
				textobjects.setup({
					select = {
						lookahead = true,
						selection_modes = {
							["@function.outer"] = "V",
							["@class.outer"] = "V",
						},
					},
				})

				local select_object = require("nvim-treesitter-textobjects.select").select_textobject
				local move = require("nvim-treesitter-textobjects.move")
				local function map(modes, lhs, action, capture, desc)
					vim.keymap.set(modes, lhs, function()
						action(capture)
					end, { desc = desc })
				end

				map({ "x", "o" }, "af", select_object, "@function.outer", "Around function")
				map({ "x", "o" }, "if", select_object, "@function.inner", "Inside function")
				map({ "x", "o" }, "ac", select_object, "@class.outer", "Around class/type")
				map({ "x", "o" }, "ic", select_object, "@class.inner", "Inside class/type")
				map({ "x", "o" }, "aa", select_object, "@parameter.outer", "Around argument")
				map({ "x", "o" }, "ia", select_object, "@parameter.inner", "Inside argument")

				map({ "n", "x", "o" }, "]m", move.goto_next_start, "@function.outer", "Next function start")
				map({ "n", "x", "o" }, "[m", move.goto_previous_start, "@function.outer", "Previous function start")
				map({ "n", "x", "o" }, "]M", move.goto_next_end, "@function.outer", "Next function end")
				map({ "n", "x", "o" }, "[M", move.goto_previous_end, "@function.outer", "Previous function end")
				map({ "n", "x", "o" }, "]]", move.goto_next_start, "@class.outer", "Next class/type")
				map({ "n", "x", "o" }, "[[", move.goto_previous_start, "@class.outer", "Previous class/type")
			end,
		},
	},
}
