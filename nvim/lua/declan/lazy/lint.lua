return {
	"mfussenegger/nvim-lint",
	event = { "BufReadPre", "BufNewFile" },
	cond = function()
		return vim.fn.executable("vale") == 1
	end,
	config = function()
		local lint = require("lint")
		lint.linters_by_ft = {
			markdown = { "vale" },
			text = { "vale" },
		}
		local vale_namespace = lint.get_namespace("vale")
		local function toggle_vale()
			local bufnr = vim.api.nvim_get_current_buf()
			vim.b[bufnr].vale_disabled = not vim.b[bufnr].vale_disabled
			local enabled = not vim.b[bufnr].vale_disabled
			-- Keep late results from an in-flight Vale run hidden while disabled.
			vim.diagnostic.enable(enabled, { bufnr = bufnr, ns_id = vale_namespace })
			if enabled then
				lint.try_lint("vale")
			end
			vim.notify("Vale " .. (enabled and "enabled" or "disabled") .. " for this buffer")
		end
		vim.api.nvim_create_autocmd("FileType", {
			pattern = { "markdown", "text" },
			callback = function(args)
				vim.keymap.set("n", "<leader>lv", toggle_vale, { buffer = args.buf, desc = "Toggle Vale linting" })
				vim.api.nvim_buf_create_user_command(args.buf, "ValeToggle", toggle_vale, {
					desc = "Toggle Vale linting for this buffer",
				})
			end,
		})
		vim.api.nvim_create_autocmd({ "BufWritePost", "BufReadPost", "InsertLeave" }, {
			callback = function(args)
				if not vim.b[args.buf].vale_disabled then
					lint.try_lint()
				end
			end,
		})
	end,
}
