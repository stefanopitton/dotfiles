require("codediff").setup({
	explorer = {
		view_mode = "tree",
		width = 35,
		icons = { folder_closed = "", folder_open = "" },
	},
	-- Diff view behavior
	diff = {
		original_position = "right", -- Position of original (old) content: "left" or "right"
	},
	history = {
		view_mode = "tree",
	},
})

-- 'scrolloff' makes the bound panes scroll each other's cursor, which jumps over many
-- lines when one side has fillers. Drop it in the diff windows only.
local scrolloff_group = vim.api.nvim_create_augroup("stepit_codediff_scrolloff", { clear = true })
vim.api.nvim_create_autocmd("User", {
	group = scrolloff_group,
	pattern = "CodeDiffRender",
	callback = function(args)
		for _, buf in ipairs({ args.data.original_bufnr, args.data.modified_bufnr }) do
			for _, win in ipairs(vim.fn.win_findbuf(buf)) do
				if vim.api.nvim_win_get_tabpage(win) == args.data.tabpage then
					vim.wo[win].scrolloff = 0
				end
			end
		end
	end,
})
vim.api.nvim_create_autocmd("User", {
	group = scrolloff_group,
	pattern = "CodeDiffClose",
	callback = function(args)
		-- The windows can be reused for normal buffers: give them the global value back.
		for _, win in ipairs(vim.api.nvim_tabpage_list_wins(args.data.tabpage)) do
			if vim.w[win].codediff_restore then
				vim.api.nvim_win_call(win, function()
					vim.cmd.setlocal("scrolloff<")
				end)
			end
		end
	end,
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

-- <leader>pd and <leader>pc assume that the PR is checked out, <leader>pl does it.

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

-- The security key waits for a touch without any prompt from a background command.
local function notify_touch(action)
	vim.notify(action .. ": touch your security key if it blinks")
end

---Fetch the base branch of the current PR, then call `open` with it.
---@param root string
---@param open fun(root: string, base: string)
local function with_pr_base(root, open)
	run({ "gh", "pr", "view", "--json", "baseRefName", "--jq", ".baseRefName" }, root, function(base)
		notify_touch("Fetching " .. base)
		run({ "git", "fetch", "origin", base }, root, function()
			open(root, "origin/" .. base)
		end)
	end)
end

local function repo_root()
	return vim.fs.root(0, ".git") or vim.fn.getcwd()
end

local function open_pr_diff(root)
	with_pr_base(root, function(_, base)
		vim.cmd.CodeDiff("--repo", root, base .. "...")
	end)
end

map("n", "<leader>pd", function()
	open_pr_diff(repo_root())
end, { desc = "[G]it [P]R [D]iff" })
map("n", "<leader>pc", function()
	with_pr_base(repo_root(), function(root, base)
		vim.cmd.CodeDiff("--repo", root, "history", base .. "..HEAD", "--reverse")
	end)
end, { desc = "[G]it [P]R [C]ommits" })

local review_labels = {
	APPROVED = "approved",
	CHANGES_REQUESTED = "changes requested",
	REVIEW_REQUIRED = "review required",
}

---Whether the worktree at `path` is in the middle of rebasing `branch`.
---Its HEAD is detached then, but Git still refuses to check the branch out elsewhere.
local function is_rebasing(path, branch)
	local out = vim.system({ "git", "rev-parse", "--absolute-git-dir" }, { cwd = path, text = true }):wait()
	for _, dir in ipairs({ "rebase-merge", "rebase-apply" }) do
		local file = io.open(vim.trim(out.stdout or "") .. "/" .. dir .. "/head-name")
		if file then
			local head = file:read("*l")
			file:close()
			return head == "refs/heads/" .. branch
		end
	end
	return false
end

---Path of the worktree that holds `branch`, if any.
---@param root string
---@param branch string
---@return string? path
---@return boolean? rebasing
local function worktree_of(root, branch)
	local out = vim.system({ "git", "worktree", "list", "--porcelain" }, { cwd = root, text = true }):wait()
	local path
	for line in vim.gsplit(out.stdout or "", "\n") do
		path = line:match("^worktree (.+)") or path
		if line == "branch refs/heads/" .. branch then
			return path, false
		end
		if line == "detached" and is_rebasing(path, branch) then
			return path, true
		end
	end
end

---Open the diff of a PR, checking it out first if no worktree already has it.
---@param root string
---@param pr { number: integer, headRefName: string, isCrossRepository: boolean }
local function review_pr(root, pr)
	-- The branch of a fork can share its name with an unrelated local one.
	local worktree, rebasing
	if not pr.isCrossRepository then
		worktree, rebasing = worktree_of(root, pr.headRefName)
	end

	if rebasing then
		-- The worktree holds a half-rebased PR: show the one on the remote instead.
		vim.notify("Rebase in progress in " .. worktree .. ", showing the PR without checkout")
		notify_touch("Fetching #" .. pr.number)
		return vim.cmd.CodeDiff("--repo", root, "pr", tostring(pr.number))
	elseif worktree then
		return open_pr_diff(worktree)
	end

	run({ "git", "status", "--porcelain", "--untracked-files=no" }, root, function(changes)
		if changes ~= "" then
			return vim.notify("Commit or stash your changes before checking out a PR", vim.log.levels.WARN)
		end

		notify_touch("Checking out #" .. pr.number)
		run({ "gh", "pr", "checkout", tostring(pr.number) }, root, function()
			vim.cmd.checktime() -- Reload the buffers changed by the checkout.
			open_pr_diff(root)
		end)
	end)
end

map("n", "<leader>pl", function()
	local root = repo_root()
	local list = {
		"gh",
		"pr",
		"list",
		"--limit",
		"1000",
		"--json",
		"number,title,author,isDraft,reviewDecision,headRefName,isCrossRepository",
	}

	run(list, root, function(stdout)
		local prs = {} -- By number, to look up the selected entry.
		local entries = vim.tbl_map(function(pr)
			prs[tostring(pr.number)] = pr
			local status = { review_labels[pr.reviewDecision] }
			if pr.isDraft then
				table.insert(status, 1, "draft")
			end
			return string.format("%d\t%s\t@%s\t%s", pr.number, pr.title, pr.author.login, table.concat(status, ", "))
		end, vim.json.decode(stdout))

		if #entries == 0 then
			return vim.notify("No open pull requests")
		end

		local function number_of(selected)
			return selected[1]:match("^%d+")
		end

		require("fzf-lua").fzf_exec(entries, {
			prompt = "Pull requests> ",
			cwd = root,
			-- GH_FORCE_TTY keeps the formatted output, with checks and reviewers.
			preview = "GH_FORCE_TTY=$FZF_PREVIEW_COLUMNS gh pr view {1}",
			fzf_opts = { ["--delimiter"] = "\t", ["--tabstop"] = "4" },
			actions = {
				["default"] = function(selected)
					review_pr(root, prs[number_of(selected)])
				end,
				["ctrl-o"] = function(selected)
					run({ "gh", "pr", "view", number_of(selected), "--web" }, root, function() end)
				end,
			},
		})
	end)
end, { desc = "[P]R [L]ist" })
