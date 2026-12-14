vim.opt.undodir = os.getenv("XDG_CACHE_HOME") .. "/nvim/.undodir"
vim.g.float_diff = true
vim.g.undotree_WindowLayout = 2
vim.g.undotree_SetFocusWhenToggle = 1

vim.keymap.set("n", "<leader>u", vim.cmd.UndotreeToggle, { desc = "[U]ndotree toggle" })
