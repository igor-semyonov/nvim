local dark_grey = "#666666"
local bright_fg = "#EEEEEE"
local crosshair = "#081414"
-- diffview is inverted: unchanged lines get a bg, changed/added lines look bare.
-- A group can't punch through to the transparent terminal bg, so "bare" = explicit terminal colour.
local term_bg = "#000000"
local diff_unchanged_bg = "#141414" -- Normal/NormalNC in diffview windows (hook in git.lua)
local diff_delete_bg = "#4a2400" -- dark orange
local diff_delete_word_bg = "#6a3400" -- deleted words inside deleted (orange) virt lines
-- gitsigns in-buffer lines (linehl / word_diff via <leader>hti)
local gs_line_bg = "#05070f" -- added lines, near black
local gs_word_bg = "#070a1a" -- changed/added words, near black blue
local diff_changed_text_bg = "#0a0f28" -- changed chars (diffopt inline:char)
local monk = "#80FF80"
local monk_inverse = "#800080"

require("nightfox").setup({
	options = {
		transparent = true,
		styles = { -- Style to be applied to different syntax groups
			comments = "NONE", -- Value is any valid attr-list value `:help attr-list`
			conditionals = "NONE",
			constants = "NONE",
			functions = "NONE",
			keywords = "bold",
			numbers = "bold",
			operators = "NONE",
			strings = "NONE",
			types = "NONE",
			variables = "NONE",
		},
		inverse = {
			match_paren = true,
			search = false,
			visual = true,
		},
	},
	palettes = {
		all = {},
	},
	groups = {
		all = {
			LineNr = { fg = bright_fg, bg = "black" },
			SignColumn = { fg = bright_fg, bg = "black" },
			-- LineNr = { fg = bright_fg, bg = "#000000", style = "bold" },
			-- LineNrAbove = { fg = bright_fg, bg = dark_grey },
			-- LineNrBelow = { fg = bright_fg, bg = dark_grey },
			-- FoldColumn = { fg = bright_fg, bg = "#8000FF" },
			Cursor = { bg = "blue" },
			CursorLine = { bg = crosshair },
			CursorColumn = { bg = crosshair },
			CursorLineNr = { fg = monk, bg = monk_inverse },
			CursorLineSign = { bg = crosshair },
			-- Folded = { bg = "orange" },
			Folded = { bg = "#A04020" },
			NormalFloat = { bg = "black" },
			FloatBorder = { bg = "black", fg = monk },
			illuminatedWordText = { fg = "#202020", bg = "#2020FF" },

			-- diagnostics
			NumHint = { bg = "#FFA500", fg = "black" },
			NumInfo = { bg = "#FFEA00", fg = "black" },
			NumWarn = { bg = "#00FF20", fg = "black" },
			NumError = { bg = "#0080FF", fg = "#FF0000" },
			-- LineError = { bg = "#201050" },
			-- LineError = { bg = "#FF0000" },

			LspInlayHint = { bg = "#404040" },

			-- ["@comment"] = { fg = "yellow" },

			-- completion
			CmpItemAbbr = { fg = "#2030BB" },
			CmpItemAbbrMatch = { fg = "#3030FF", bg = "#303030" },

			WarningMsg = { bg = "#FFAC00", fg = "#000000" },
			ErrorMsg = { bg = "#FF2C00", fg = "#00FF80" },

			-- git: gitsigns linehl has no bg on changed lines ({} not nil, to block fallback link)
			GitSignsChangeLn = {},
			GitSignsAddLn = { bg = gs_line_bg }, -- default fallback is DiffAdd (teal)
			-- word diff / inline preview; default fallback is TermCursor (bright)
			GitSignsAddInline = { bg = gs_word_bg },
			GitSignsChangeInline = { bg = gs_word_bg },
			GitSignsDeleteInline = { bg = diff_delete_word_bg },
			DiffviewUnchanged = { bg = diff_unchanged_bg },
			DiffviewDiffAdd = { bg = term_bg },
			DiffviewDiffChange = { bg = term_bg },
			DiffviewDiffText = { bg = diff_changed_text_bg },
			-- diffview derives DiffviewDiffAddAsDelete (deleted lines) from DiffDelete, overwriting any direct override
			DiffDelete = { bg = diff_delete_bg },
		},
	},
})

vim.cmd("colorscheme terafox")

require("colorizer").setup()
require("illuminate").configure({
	-- providers: provider used to get references in the buffer, ordered by priority
	providers = {
		"lsp",
		"treesitter",
		"regex",
	},
	-- delay: delay in milliseconds
	delay = 50,
	-- filetype_overrides: filetype specific overrides.
	-- The keys are strings to represent the filetype while the values are tables that
	-- supports the same keys passed to .configure except for filetypes_denylist and filetypes_allowlist
	filetype_overrides = {},
	-- filetypes_denylist: filetypes to not illuminate, this overrides filetypes_allowlist
	filetypes_denylist = {
		"dirbuf",
		"dirvish",
		"fugitive",
	},
	-- filetypes_allowlist: filetypes to illuminate, this is overridden by filetypes_denylist
	-- You must set filetypes_denylist = {} to override the defaults to allow filetypes_allowlist to take effect
	filetypes_allowlist = {},
	-- modes_denylist: modes to not illuminate, this overrides modes_allowlist
	-- See `:help mode()` for possible values
	modes_denylist = {},
	-- modes_allowlist: modes to illuminate, this is overridden by modes_denylist
	-- See `:help mode()` for possible values
	modes_allowlist = {},
	-- providers_regex_syntax_denylist: syntax to not illuminate, this overrides providers_regex_syntax_allowlist
	-- Only applies to the 'regex' provider
	-- Use :echom synIDattr(synIDtrans(synID(line('.'), col('.'), 1)), 'name')
	providers_regex_syntax_denylist = {},
	-- providers_regex_syntax_allowlist: syntax to illuminate, this is overridden by providers_regex_syntax_denylist
	-- Only applies to the 'regex' provider
	-- Use :echom synIDattr(synIDtrans(synID(line('.'), col('.'), 1)), 'name')
	providers_regex_syntax_allowlist = {},
	-- under_cursor: whether or not to illuminate under the cursor
	under_cursor = false,
	-- large_file_cutoff: number of lines at which to use large_file_config
	-- The `under_cursor` option is disabled when this cutoff is hit
	large_file_cutoff = 10000,
	-- large_file_config: config to use for large files (based on large_file_cutoff).
	-- Supports the same keys passed to .configure
	-- If nil, vim-illuminate will be disabled for large files.
	large_file_overrides = nil,
	-- min_count_to_highlight: minimum number of matches required to perform highlighting
	min_count_to_highlight = 1,
	-- should_enable: a callback that overrides all other settings to
	-- enable/disable illumination. This will be called a lot so don't do
	-- anything expensive in it.
	should_enable = function(bufnr)
		return true
	end,
	-- case_insensitive_regex: sets regex case sensitivity
	case_insensitive_regex = false,
	-- disable_keymaps: disable default keymaps
	disable_keymaps = false,
})
