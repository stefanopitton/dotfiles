vim.g.mkdp_auto_close = 0

vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("stepit/markdown_preview", { clear = true }),
	pattern = "markdown",
	callback = function(args)
		vim.keymap.set(
			"n",
			"<leader>mp",
			"<cmd>MarkdownPreviewToggle<cr>",
			{ buffer = args.buf, desc = "Markdown Preview" }
		)
	end,
})
