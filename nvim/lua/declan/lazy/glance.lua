return {
	"DNLHC/glance.nvim",
	cmd = "Glance",
	opts = function()
		local glance = require("glance")
		local function jump_if_open(action)
			return function()
				-- A queued mapping can run after Glance has destroyed its session.
				if glance.is_open() then
					action()
				end
			end
		end

		return {
			-- Keep symbol previews in a popup without changing the editing layout.
			detached = true,
			mappings = {
				list = {
					["<CR>"] = jump_if_open(glance.actions.jump),
					o = jump_if_open(glance.actions.jump),
					v = jump_if_open(glance.actions.jump_vsplit),
					s = jump_if_open(glance.actions.jump_split),
					t = jump_if_open(glance.actions.jump_tab),
				},
			},
		}
	end,
}
