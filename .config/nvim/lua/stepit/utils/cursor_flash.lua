-- Briefly highlight the cursor line and cell when a window or the terminal gains focus,
-- to make the active cursor easy to find among several tmux panes.
local M = {}

local ns = vim.api.nvim_create_namespace("stepit/cursor_flash")
local duration = 200
local focus_settle = 30
local timer = assert(vim.uv.new_timer())
local flashed ---@type { buf: integer }?

local excluded_buftypes = { "nofile", "prompt", "terminal", "quickfix", "help" }

local function define_highlight()
	vim.api.nvim_set_hl(0, "CursorFlash", { link = "IncSearch", default = true })
end

local function clear()
	timer:stop()
	if flashed and vim.api.nvim_buf_is_valid(flashed.buf) then
		vim.api.nvim_buf_clear_namespace(flashed.buf, ns, 0, -1)
	end
	flashed = nil
end

function M.flash()
	if vim.g.cursor_flash == false then
		return
	end
	local win = vim.api.nvim_get_current_win()
	if vim.api.nvim_win_get_config(win).relative ~= "" then
		return
	end
	local buf = vim.api.nvim_win_get_buf(win)
	if vim.tbl_contains(excluded_buftypes, vim.bo[buf].buftype) then
		return
	end

	clear()
	local row, col = unpack(vim.api.nvim_win_get_cursor(win))
	local line = vim.api.nvim_buf_get_lines(buf, row - 1, row, false)[1] or ""
	vim.api.nvim_buf_set_extmark(buf, ns, row - 1, 0, {
		line_hl_group = "CursorFlash",
		hl_group = "CursorFlash",
		end_col = math.min(col + 1, #line),
		priority = 1000,
	})
	flashed = { buf = buf }
	timer:start(duration, 0, vim.schedule_wrap(clear))
end

function M.toggle()
	vim.g.cursor_flash = vim.g.cursor_flash == false
	vim.notify("Cursor flash: " .. (vim.g.cursor_flash == false and "off" or "on"), vim.log.levels.INFO)
end

function M.setup()
	define_highlight()
	local group = vim.api.nvim_create_augroup("stepit/cursor_flash", { clear = true })
	vim.api.nvim_create_autocmd("ColorScheme", { group = group, callback = define_highlight })
	vim.api.nvim_create_autocmd("WinEnter", {
		group = group,
		desc = "flash the cursor on window focus",
		callback = M.flash,
	})

	-- Tmux emits a burst of FocusLost/FocusGained/FocusLost (or the reverse) within ~1ms on every
	-- pane switch, so a lone FocusGained can fire on the pane being left. Only flash when the
	-- burst settles on FocusGained.
	local focus_timer = assert(vim.uv.new_timer())
	local focused = true
	vim.api.nvim_create_autocmd({ "FocusGained", "FocusLost" }, {
		group = group,
		desc = "flash the cursor when the terminal gains focus",
		callback = function(args)
			focused = args.event == "FocusGained"
			focus_timer:stop()
			if focused then
				focus_timer:start(
					focus_settle,
					0,
					vim.schedule_wrap(function()
						if focused then
							M.flash()
						end
					end)
				)
			end
		end,
	})
	vim.keymap.set("n", "<leader>tc", M.toggle, { desc = "Toggle cursor flash" })
end

return M
