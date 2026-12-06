-- mason itself is set up by its lazy spec (lua/declan/lazy/mason.lua)
require("mason-lspconfig").setup({
	-- Dedicated plugins own Rust and Haskell clients.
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

-- Lua
vim.lsp.config.lua_ls = {
	settings = {
		Lua = {
			diagnostics = {
				globals = { "vim" },
			},
		},
	},
}

-- TypeScript/JavaScript
vim.lsp.config.ts_ls = {}

-- Python
vim.lsp.config.pyright = {}

-- C/C++
vim.lsp.config.clangd = {}

-- Project linting and config-file schemas. Each server still uses its own root
-- markers, so these only attach in projects where they are relevant.
vim.lsp.config.eslint = {}
vim.lsp.config.jsonls = {}
vim.lsp.config.taplo = {}
vim.lsp.config.yamlls = {}

-- Markdown links, heading definitions, and hover previews.
vim.lsp.config.marksman = {}

-- Official JetBrains Kotlin server; Mason supplies intellij-server.
vim.lsp.config.kotlin_lsp = {}

-- Rust: managed by rustaceanvim, not configured here
-- Haskell: managed by haskell-tools, not configured here

-- Advertise foldingRange support to every server (consumed by nvim-ufo's lsp provider).
-- Deep-merges with blink.cmp's capabilities rather than replacing them.
vim.lsp.config("*", {
	capabilities = {
		textDocument = {
			foldingRange = {
				dynamicRegistration = false,
				lineFoldingOnly = true,
			},
		},
	},
})

-- Enable the servers
vim.lsp.enable({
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
})

-- Neovim 0.12.x can retain an inlay hint after its line becomes shorter, then
-- abort the window decoration pass while diagnostics are being redrawn with
-- "Invalid 'col': out of range" (neovim/neovim#39772). The upstream fix is on
-- master rather than the 0.12 release branch. Drop only those stale hints so
-- diagnostic virtual text/lines and all valid inlay hints keep rendering.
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

-- Delete nvim's default gr-prefixed LSP maps (grr/grn/gra/gri/grt/grx) so the
-- buffer-local `gr` below fires without waiting out the chord timeout
for _, lhs in ipairs({ "grr", "grn", "gra", "gri", "grt", "grx" }) do
	pcall(vim.keymap.del, "n", lhs)
end
pcall(vim.keymap.del, "x", "gra")

-- Keybindings when LSP attaches. Neovim's default K hover remains intact.
vim.api.nvim_create_autocmd("LspAttach", {
	callback = function(args)
		local function map(lhs, rhs, desc)
			vim.keymap.set("n", lhs, rhs, { buffer = args.buf, desc = desc })
		end
		map("gd", "<cmd>Glance definitions<cr>", "Peek definitions")
		map("gi", "<cmd>Glance implementations<cr>", "Peek implementations")
		map("gy", "<cmd>Glance type_definitions<cr>", "Peek type definitions")
		map("gr", "<cmd>Glance references<cr>", "Peek references")
		map("<leader>li", vim.lsp.buf.incoming_calls, "Incoming calls")
		map("<leader>lo", vim.lsp.buf.outgoing_calls, "Outgoing calls")
		map("[d", function()
			vim.diagnostic.jump({ count = -1, float = false })
		end, "Previous diagnostic")
		map("]d", function()
			vim.diagnostic.jump({ count = 1, float = false })
		end, "Next diagnostic")
		map("<leader>cr", vim.lsp.buf.rename, "Rename symbol")
		map("<leader>ca", vim.lsp.buf.code_action, "Code action")
		map("<leader>xd", vim.diagnostic.open_float, "Diagnostic float")
		vim.lsp.inlay_hint.enable(true, { bufnr = args.buf }) -- show inline type hints (like vscode)
	end,
})

vim.diagnostic.config({
	update_in_insert = true, -- surface LSP diagnostics while typing instead of waiting for Normal mode
	-- Keep code stationary; full messages and compiler help stay in the float.
	virtual_text = {
		severity = { min = vim.diagnostic.severity.WARN },
		format = function(diagnostic)
			return diagnostic.message:match("[^\n]+") or diagnostic.message
		end,
	},
	virtual_lines = false,
	signs = true, -- show icons in the sign column
	underline = true, -- underline the problematic code
})

vim.api.nvim_create_autocmd("LspAttach", {
	callback = function(args)
		local client = vim.lsp.get_client_by_id(args.data.client_id)
		if client and client:supports_method("textDocument/documentHighlight") then
			local group = vim.api.nvim_create_augroup("lsp-highlight-" .. args.buf, { clear = true })
			vim.api.nvim_create_autocmd("CursorHold", {
				buffer = args.buf,
				group = group,
				callback = vim.lsp.buf.document_highlight,
			})
			vim.api.nvim_create_autocmd("CursorMoved", {
				buffer = args.buf,
				group = group,
				callback = vim.lsp.buf.clear_references,
			})
		end
	end,
})
