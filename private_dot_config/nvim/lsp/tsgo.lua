-- tsgo (Microsoft typescript-go) reads VSCode-style nested keys, not the
-- `includeInlay*` format used by typescript-language-server. It requests
-- config sections "js/ts", "typescript", "javascript", and "editor" via
-- workspace/configuration on init. Precedence: editor < javascript < typescript < js/ts.
--
-- Type hints (variable/property/return) are off because heavy generic types
-- (Hono, tRPC, Drizzle, Zod) blow them out to hundreds of characters per line.
-- Parameter-name and enum-value hints stay on -- they're short and useful.
local inlay_hint_preferences = {
	parameterNames = {
		enabled = "all", -- "none" | "literals" | "all"
		suppressWhenArgumentMatchesName = true,
	},
	parameterTypes = { enabled = false },
	variableTypes = {
		enabled = false,
		suppressWhenTypeMatchesName = true,
	},
	propertyDeclarationTypes = { enabled = false },
	functionLikeReturnTypes = { enabled = false },
	enumMemberValues = { enabled = true },
}

-- Pin to the Mason-managed binary instead of a bare "tsgo". direnv puts each
-- repo's node_modules/.bin on PATH, so a bare name resolves to whatever
-- @typescript/native-preview that project happens to pin -- often a stale,
-- crash-prone build -- and the resolved server then varies per worktree. The
-- editor language service is decoupled from build-time tsc, so we keep it on
-- one current Mason build everywhere.
local tsgo_bin = vim.fn.stdpath("data") .. "/mason/bin/tsgo"

-- nvim-lspconfig deprecated its tsgo config into a shim inheriting lsp/tsc.lua
-- (033492ba), and plugin lsp/ files merge after ours in rtp order, clobbering
-- this file (same mechanism as the oxlint override in configs.lua). tsc.lua's
-- cmd *function* resolves <root>/node_modules/.bin/tsc, which on TS 5.x does
-- not know --lsp: it prints the error to stdout (so lsp.log stays empty) and
-- exits 1. configs.lua therefore re-applies this table at the vim.lsp.config()
-- layer, which outranks all rtp lsp/ files. Every key the shim pollutes must
-- be masked here: cmd, filetypes, root_dir, on_init, and the settings below.

local root_markers = {
	"tsconfig.json",
	"jsconfig.json",
	"package.json",
	".git",
	"tsconfig.base.json",
}

return {
	cmd = { tsgo_bin, "--lsp", "--stdio" },
	filetypes = {
		"javascript",
		"javascriptreact",
		"javascript.jsx",
		"typescript",
		"typescriptreact",
		"typescript.tsx",
	},
	-- A root_dir function (not root_markers) is required to mask the deno-aware
	-- root_dir function inherited from tsc.lua -- root_dir always wins over
	-- root_markers at resolution time.
	root_dir = function(bufnr, on_dir)
		-- The nested list gives all markers equal priority: nearest ancestor
		-- containing any of them. A flat list would search the whole ancestor
		-- chain per marker in order, letting a stray ~/tsconfig.json hijack
		-- the root of every project under ~.
		on_dir(vim.fs.root(bufnr, { root_markers }))
	end,
	-- Mask the shim's on_init, which fires vim.deprecate("tsgo", "tsc", ...)
	-- on every attach.
	on_init = function() end,
	settings = {
		-- "js/ts" wins over both, so set it once instead of duplicating.
		["js/ts"] = {
			inlayHints = inlay_hint_preferences,
			-- tsc.lua enables both code lenses; keep pre-shim behavior.
			referencesCodeLens = { enabled = false },
			implementationsCodeLens = { enabled = false },
		},
	},
}
