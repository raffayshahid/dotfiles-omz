-- Keep searches out of build output, without changing the working directory.
vim.opt.wildignore:append({ "*/node_modules/*", "*/.venv/*", "*/target/*", "*/.git/*" })
vim.opt.undofile = true
vim.opt.scrolloff = 6
vim.opt.sidescrolloff = 8
vim.opt.splitkeep = "screen"
vim.opt.inccommand = "split"
vim.opt.splitbelow = true
vim.opt.splitright = true
vim.opt.confirm = true
vim.opt.updatetime = 250
