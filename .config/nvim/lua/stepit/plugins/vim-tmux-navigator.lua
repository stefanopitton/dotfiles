vim.g.tmux_navigator_no_mappings = 1

local map = vim.keymap.set
map("n", "<c-h>", "<cmd>TmuxNavigateLeft<cr>", { desc = "Jump to pane on left" })
map("n", "<c-j>", "<cmd>TmuxNavigateDown<cr>", { desc = "Jump to pane at bottom" })
map("n", "<c-k>", "<cmd>TmuxNavigateUp<cr>", { desc = "Jump to pane up" })
map("n", "<c-l>", "<cmd>TmuxNavigateRight<cr>", { desc = "Jump to pane on right" })
map("n", "<c-\\>", "<cmd>TmuxNavigatePrevious<cr>", { desc = "Jump on previous pane" })
