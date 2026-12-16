require("codediff").setup({
	explorer = {
		view_mode = "tree",
		width = 35,
		icons = { folder_closed = "", folder_open = "" },
	},
	history = {
		view_mode = "tree",
	},
})

local map = vim.keymap.set
map("n", "<leader>gh", "<cmd>CodeDiff history<cr>", { desc = "[G]itDiff [H]istory" })
map("n", "<leader>gd", function()
	local branches = vim.fn.systemlist({
		"git",
		"for-each-ref",
		"--sort=-committerdate",
		-- Skip symbolic refs such as origin/HEAD.
		"--format=%(if)%(symref)%(then)%(else)%(refname:short)%(end)",
		"refs/heads",
		"refs/remotes",
	})
	if vim.v.shell_error ~= 0 then
		return vim.notify("Not a git repository", vim.log.levels.WARN)
	end

	branches = vim.tbl_filter(function(branch)
		return branch ~= ""
	end, branches)

	-- The reference branch goes first, so that <CR> selects it.
	for i, branch in ipairs(branches) do
		if branch == vim.g.ref_branch then
			table.insert(branches, 1, table.remove(branches, i))
			break
		end
	end

	vim.ui.select(branches, { prompt = "Diff against: " }, function(branch)
		if branch then
			vim.cmd("CodeDiff " .. branch)
		end
	end)
end, { desc = "[G]it[D]iff [O]pen" })
map("n", "<leader>gc", function()
	if require("codediff").get_session() then
		vim.cmd.tabclose()
	end
end, { desc = "[G]itDiff [C]lose" })
map("n", "<leader>gf", "<cmd>CodeDiff history %<cr>", { desc = "[G]itDiff [F]ile history" })
