-- Plugins are managed by the built-in |vim.pack|. Revisions are pinned in
-- `nvim-pack-lock.json`; run `:lua vim.pack.update()` to move them.

local function gh(repo)
	return "https://github.com/" .. repo
end

-- Plugins developed locally are loaded straight from their checkout.
for _, name in ipairs({ "flow.nvim", "jupytext.nvim" }) do
	vim.opt.rtp:prepend(vim.fs.normalize("~/Repositories/projects/" .. name))
end

-- Build steps. Must be registered before `vim.pack.add()`.
vim.api.nvim_create_autocmd("PackChanged", {
	group = vim.api.nvim_create_augroup("stepit/pack_hooks", { clear = true }),
	callback = function(ev)
		local name, kind = ev.data.spec.name, ev.data.kind
		if kind == "delete" then
			return
		end

		if name == "markdown-preview.nvim" then
			if not ev.data.active then
				vim.cmd.packadd(name)
			end
			vim.fn["mkdp#util#install_sync"](true)
		elseif name == "nvim-treesitter" and kind == "update" then
			if not ev.data.active then
				vim.cmd.packadd(name)
			end
			require("nvim-treesitter").update()
		end
	end,
})

vim.pack.add({
	-- Libraries and snippet collections.
	gh("nvim-lua/plenary.nvim"),
	gh("rafamadriz/friendly-snippets"),
	gh("mlaursen/vim-react-snippets"),

	-- Editing and completion.
	{ src = gh("L3MON4D3/LuaSnip"), version = vim.version.range("2") },
	{ src = gh("saghen/blink.cmp"), version = vim.version.range("1") },
	{ src = gh("kylechui/nvim-surround"), version = vim.version.range("^3.0.0") },
	gh("windwp/nvim-autopairs"),
	gh("danymat/neogen"),
	gh("stevearc/conform.nvim"),
	gh("mfussenegger/nvim-lint"),

	-- Syntax and rendering.
	{ src = gh("nvim-treesitter/nvim-treesitter"), version = "main" },
	gh("nvim-treesitter/nvim-treesitter-context"),
	gh("MeanderingProgrammer/render-markdown.nvim"),
	gh("iamcco/markdown-preview.nvim"),
	gh("itchyny/vim-highlighturl"),

	-- Navigation and UI.
	gh("ibhagwan/fzf-lua"),
	gh("nvim-mini/mini.files"),
	gh("MagicDuck/grug-far.nvim"),
	gh("christoomey/vim-tmux-navigator"),
	gh("folke/snacks.nvim"),
	gh("j-hui/fidget.nvim"),
	gh("mbbill/undotree"),

	-- Git and Rust.
	gh("lewis6991/gitsigns.nvim"),
	gh("esmuellert/codediff.nvim"),
	gh("tpope/vim-fugitive"),
	gh("ruifm/gitlinker.nvim"),
	{ src = gh("saecki/crates.nvim"), version = "stable" },
}, { confirm = false })

-- Order matters: the colorscheme goes first.
for _, name in ipairs({
	"colorscheme",
	"snacks",
	"nvim-treesitter",
	"render-markdown",
	"luasnip",
	"blink",
	"nvim-autopairs",
	"nvim-surround",
	"neogen",
	"conform",
	"nvim-lint",
	"fzf-lua",
	"minifiles",
	"grug-far",
	"vim-tmux-navigator",
	"fidget",
	"undotree",
	"markdown-preview",
	"gitsign",
	"codediff",
	"vim-fugitive",
	"gitlinker",
	"crates",
}) do
	require("stepit.plugins." .. name)
end
