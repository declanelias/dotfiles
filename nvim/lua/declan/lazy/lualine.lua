local c = require("declan.kiln")

local function mode(color)
	return {
		a = { fg = c.background, bg = color, gui = "bold" },
		b = { fg = c.muted, bg = c.status },
		c = { fg = c.text, bg = c.status },
	}
end

return {
	"nvim-lualine/lualine.nvim",
	dependencies = {
		"nvim-tree/nvim-web-devicons",
	},
	opts = {
		options = {
			theme = {
				normal = mode(c.method),
				insert = mode(c.object),
				visual = mode(c.generic),
				replace = mode(c.error),
				command = mode(c.type),
				inactive = mode(c.gutter),
			},
			component_separators = "",
			section_separators = "",
			icons_enabled = false,
		},
		sections = {
			lualine_b = {},
			lualine_c = {
				{ "filename", path = 1 },
			},
			lualine_x = { { "filetype", color = { fg = c.muted } } },
			lualine_y = { "location" },
			lualine_z = { { "progress", color = { fg = c.muted, bg = c.status } } },
		},
	},
}
