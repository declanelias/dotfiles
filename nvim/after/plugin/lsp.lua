vim.lsp.config("lua_ls", {
	settings = {
		Lua = { diagnostics = { globals = { "vim" } } },
	},
})

require("mason-lspconfig").setup({
	automatic_enable = { exclude = { "rust_analyzer", "hls" } },
	ensure_installed = {
		"lua_ls",
		"ts_ls",
		"pyright",
		"clangd",
		"eslint",
		"jsonls",
		"taplo",
		"yamlls",
		"marksman",
		"kotlin_lsp",
	},
})

local version = vim.version()
if version.major == 0 and version.minor == 12 and not vim.g.declan_inlay_hint_bounds_guard then
	vim.g.declan_inlay_hint_bounds_guard = true
	local inlay_hint_namespace = vim.api.nvim_create_namespace("nvim.lsp.inlayhint")
	local set_extmark = vim.api.nvim_buf_set_extmark

	vim.api.nvim_buf_set_extmark = function(bufnr, namespace, line, col, opts)
		if namespace == inlay_hint_namespace and opts and opts.virt_text_pos == "inline" then
			local text = vim.api.nvim_buf_get_lines(bufnr, line, line + 1, false)[1]
			if not text or col > #text then
				return 0
			end
		end

		return set_extmark(bufnr, namespace, line, col, opts)
	end
end

vim.lsp.inlay_hint.enable(true)

vim.api.nvim_create_autocmd("LspAttach", {
	callback = function(args)
		local function map(lhs, rhs, desc)
			vim.keymap.set("n", lhs, rhs, { buffer = args.buf, desc = desc })
		end
		map("gd", vim.lsp.buf.definition, "Go to definition")
		map("]r", "<cmd>lua Snacks.words.jump(1)<cr>", "Next highlighted reference")
		map("[r", "<cmd>lua Snacks.words.jump(-1)<cr>", "Previous highlighted reference")
		map("<leader>li", vim.lsp.buf.incoming_calls, "Incoming calls")
		map("<leader>lo", vim.lsp.buf.outgoing_calls, "Outgoing calls")
		map("<leader>uh", function()
			local filter = { bufnr = args.buf }
			vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled(filter), filter)
		end, "Toggle inlay hints")
	end,
})

vim.diagnostic.config({
	update_in_insert = true,
	virtual_text = {
		severity = { min = vim.diagnostic.severity.WARN },
		format = function(diagnostic)
			return diagnostic.message:match("[^\n]+") or diagnostic.message
		end,
	},
})
