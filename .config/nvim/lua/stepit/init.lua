vim.loader.enable()

-- Built-in plugins that are not used.
for _, name in ipairs({ "netrw", "netrwPlugin", "gzip", "tarPlugin", "2html_plugin", "tutor_mode_plugin", "zipPlugin" }) do
	vim.g["loaded_" .. name] = 1
end

require("stepit.globals")
require("stepit.options")
require("stepit.keymaps")
require("stepit.autocommands")
require("stepit.utils.cursor_flash").setup()
require("stepit.notes")
require("stepit.lsp")
require("stepit.winbar")
require("stepit.tabline")
require("stepit.statusline")
require("stepit.filetype")

require("stepit.custom")

require("stepit.plugins")

-- New message and cmdline UI (experimental), see |ui2|.
require("vim._core.ui2").enable({})
