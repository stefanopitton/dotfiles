-- `setup` needs globals defined by the plugin script, which `vim.pack` only
-- sources after init.lua.
vim.cmd.packadd("diffview.nvim")

require("diffview.ui.panel").Panel.default_config_float.border = "rounded"

require("diffview").setup({
	use_icons = false,
	file_panel = {
		listing_style = "tree", -- One of 'list' or 'tree'
		tree_options = { -- Only applies when listing_style is 'tree'
			flatten_dirs = true, -- Flatten dirs that only contain one single dir
			folder_statuses = "never", -- One of 'never', 'only_folded' or 'always'.
		},
		win_config = { -- See |diffview-config-win_config|
			position = "right",
			width = 35,
			win_opts = {},
		},
	},
})

local map = vim.keymap.set
map("n", "<leader>gh", "<cmd>DiffviewFileHistory<cr>", { desc = "[G]itDiff [H]istory" })
map("n", "<leader>gd", function()
	local branch = vim.g.ref_branch

	vim.ui.input({ prompt = "Git ref to diff against: " }, function(input)
		if input and input ~= "" then
			branch = input
		end
	end)

	vim.cmd("DiffviewOpen " .. branch)
end, { desc = "[G]it[D]iff [O]pen" })
map("n", "<leader>gc", "<cmd>DiffviewClose<cr>", { desc = "[G]itDiff [C]lose" })
map("n", "<leader>gf", "<cmd>DiffviewFileHistory % --follow<cr>", { desc = "[G]itDiff [F]ile history" })
