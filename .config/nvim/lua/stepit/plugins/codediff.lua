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
			-- "..." compares against the merge base, hiding changes made only on `branch`.
			vim.cmd("CodeDiff " .. branch .. "...")
		end
	end)
end, { desc = "[G]it[D]iff [O]pen" })
map("n", "<leader>gc", function()
	if require("codediff").get_session() then
		vim.cmd.tabclose()
	end
end, { desc = "[G]itDiff [C]lose" })
map("n", "<leader>gf", "<cmd>CodeDiff history %<cr>", { desc = "[G]itDiff [F]ile history" })

-- Both PR keymaps assume that the PR is checked out (`gh pr checkout <n>`).

---Run a command and pass its output to `on_success`, or notify why it failed.
---@param cmd string[]
---@param cwd string
---@param on_success fun(stdout: string)
local function run(cmd, cwd, on_success)
	vim.system(
		cmd,
		{ cwd = cwd, text = true },
		vim.schedule_wrap(function(out)
			if out.code ~= 0 then
				return vim.notify(vim.trim(out.stderr), vim.log.levels.ERROR)
			end
			on_success(vim.trim(out.stdout))
		end)
	)
end

---Fetch the base branch of the current PR, then call `open` with it.
---@param open fun(root: string, base: string)
local function with_pr_base(open)
	local root = vim.fs.root(0, ".git") or vim.fn.getcwd()

	run({ "gh", "pr", "view", "--json", "baseRefName", "--jq", ".baseRefName" }, root, function(base)
		run({ "git", "fetch", "origin", base }, root, function()
			open(root, "origin/" .. base)
		end)
	end)
end

map("n", "<leader>pd", function()
	with_pr_base(function(root, base)
		vim.cmd.CodeDiff("--repo", root, base .. "...")
	end)
end, { desc = "[G]it [P]R [D]iff" })
map("n", "<leader>pc", function()
	with_pr_base(function(root, base)
		vim.cmd.CodeDiff("--repo", root, "history", base .. "..HEAD", "--reverse")
	end)
end, { desc = "[G]it [P]R [C]ommits" })
