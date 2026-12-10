--- A blink.cmp source that completes conventional Python import aliases.
---
--- basedpyright's auto-import only offers symbols it can index by name, so
--- typing `np` never suggests `import numpy as np`. This source supplies
--- those aliases and attaches the import statement as an `additionalTextEdits`
--- entry, which blink.cmp applies on accept, so the import lands at the top
--- of the buffer.

--- @module 'blink.cmp'
--- @class blink.cmp.Source
local source = {}

--- alias -> module path imported as that alias
local DEFAULT_ALIASES = {
	np = "numpy",
	pd = "pandas",
	plt = "matplotlib.pyplot",
	mpl = "matplotlib",
	xr = "xarray",
	da = "dask.array",
	dd = "dask.dataframe",
	gpd = "geopandas",
	rio = "rasterio",
	rxr = "rioxarray",
	sns = "seaborn",
	tf = "tensorflow",
	sp = "scipy",
	nx = "networkx",
	px = "plotly.express",
	go = "plotly.graph_objects",
}

--- alias -> full import statement not plain import like above.
local DEFAULT_FROM_ALIASES = {
	nn = "from torch import nn",
	F = "import torch.nn.functional as F",
	Path = "from pathlib import Path",
}

function source.new(opts)
	opts = opts or {}

	local self = setmetatable({}, { __index = source })
	self.statements = {}
	for alias, module in pairs(vim.tbl_extend("force", DEFAULT_ALIASES, opts.aliases or {})) do
		self.statements[alias] = ("import %s as %s"):format(module, alias)
	end
	for alias, statement in pairs(vim.tbl_extend("force", DEFAULT_FROM_ALIASES, opts.from_aliases or {})) do
		self.statements[alias] = statement
	end
	return self
end

function source:enabled()
	return vim.bo.filetype == "python"
end

--- Row (0-indexed) to insert a new import on: after the last top-level import,
--- otherwise after the shebang / encoding line / module docstring.
--- @param lines string[]
--- @return integer
local function insertion_row(lines)
	local last_import, row, in_docstring, quote = nil, 0, false, nil

	for index, line in ipairs(lines) do
		if in_docstring then
			if line:find(quote, 1, true) then
				in_docstring, row = false, index
			end
		elseif line:match("^%s*$") or line:match("^#") then
			row = math.max(row, index - 1)
		elseif line:match("^import%s") or line:match("^from%s.+%simport%s") then
			last_import = index
		elseif row == index - 1 and (line:match('^"""') or line:match("^'''")) then
			quote = line:sub(1, 3)
			-- A single-line docstring opens and closes on the same line.
			if #line > 3 and line:sub(4):find(quote, 1, true) then
				row = index
			else
				in_docstring = true
			end
		elseif last_import == nil then
			break -- first real statement, and nothing imported before it
		else
			break
		end
	end

	return last_import or row
end

--- @param lines string[]
--- @param statement string
local function already_imported(lines, statement)
	for _, line in ipairs(lines) do
		if line:gsub("%s+", " "):match("^" .. vim.pesc(statement) .. "%s*$") then
			return true
		end
	end
	return false
end

--- The alias is only a useful completion where a *name* can appear: not inside
--- an import statement (which would insert the statement twice) and not after
--- a dot, where the alias is an attribute of something else.
--- @param ctx blink.cmp.Context
local function wrong_place(ctx)
	local before_cursor = ctx.line:sub(1, ctx.cursor[2])
	return before_cursor:match("^%s*import%s")
		or before_cursor:match("^%s*from%s")
		or before_cursor:match("[%w_%)%]\"']%s*%.%s*[%w_]*$") ~= nil
end

function source:get_completions(ctx, callback)
	if wrong_place(ctx) then
		return callback({ items = {}, is_incomplete_backward = false, is_incomplete_forward = false })
	end

	local lines = vim.api.nvim_buf_get_lines(ctx.bufnr, 0, -1, false)
	local row = insertion_row(lines)

	--- @type lsp.CompletionItem[]
	local items = {}
	for alias, statement in pairs(self.statements) do
		-- Once the import exists, basedpyright completes the alias itself.
		if not already_imported(lines, statement) then
			table.insert(items, {
				label = alias,
				kind = require("blink.cmp.types").CompletionItemKind.Module,
				detail = statement,
				labelDetails = { description = "auto-import" },
				insertText = alias,
				insertTextFormat = vim.lsp.protocol.InsertTextFormat.PlainText,
				additionalTextEdits = {
					{
						newText = statement .. "\n",
						range = {
							start = { line = row, character = 0 },
							["end"] = { line = row, character = 0 },
						},
					},
				},
			})
		end
	end

	callback({ items = items, is_incomplete_backward = false, is_incomplete_forward = false })
end

return source
