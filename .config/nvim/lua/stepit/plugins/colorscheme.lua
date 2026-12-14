local theme = os.getenv("COLORSCHEME") or "dark"

local mode = "default"
if theme == "light" then
	mode = "dark"
end

require("flow").setup({
	theme = {
		style = theme,
		contrast = "default",
		transparent = false,
	},
	colors = {
		mode = mode,
		fluo = "pink",
		-- custom = {
		-- 	saturation = "65",
		-- 	light = "65",
		-- },
	},
	ui = {
		borders = "none",
		aggressive_spell = false,
	},
})
vim.cmd("colorscheme flow-mono")
