if vim.fn.has("mac") == 1 then
	for _, name in ipairs({ "LANG", "LC_CTYPE", "LC_ALL" }) do
		if vim.env[name] == "C.UTF-8" then
			vim.env[name] = "en_US.UTF-8"
		end
	end
end

vim.opt.tabstop = 2
vim.opt.softtabstop = 2
vim.opt.shiftwidth = 2
vim.opt.expandtab = true
vim.opt.smartindent = true
vim.opt.list = true
vim.opt.listchars = "eol:.,tab:>-,trail:~,extends:>,precedes:<"

vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.cursorline = true
vim.opt.signcolumn = "yes:1"
vim.opt.scrolloff = 8
vim.opt.wrap = false
vim.opt.mousescroll = "hor:0"
vim.opt.confirm = true

vim.opt.undodir = os.getenv("HOME") .. "/.config/nvim/undo"
vim.opt.undofile = true
vim.opt.clipboard = "unnamed"

vim.opt.updatetime = 250

vim.opt.ignorecase = true
vim.opt.smartcase = true

vim.g.no_rust_maps = 1
vim.g.no_python_maps = 1
