local function add_file()
	require("harpoon"):list():add()
end

local function toggle_menu()
	local harpoon = require("harpoon")
	harpoon.ui:toggle_quick_menu(harpoon:list())
end

local function select_file(slot)
	return function()
		require("harpoon"):list():select(slot)
	end
end

return {
	"ThePrimeagen/harpoon",
	branch = "harpoon2",
	dependencies = { "nvim-lua/plenary.nvim" },
	keys = {
		{ "<leader>a", add_file, desc = "Harpoon add file" },
		{ "<leader>m", toggle_menu, desc = "Harpoon menu" },
		{ "<leader>1", select_file(1), desc = "Harpoon file 1" },
		{ "<leader>2", select_file(2), desc = "Harpoon file 2" },
		{ "<leader>3", select_file(3), desc = "Harpoon file 3" },
		{ "<leader>4", select_file(4), desc = "Harpoon file 4" },
	},
	config = function()
		require("harpoon"):setup()
	end,
}
