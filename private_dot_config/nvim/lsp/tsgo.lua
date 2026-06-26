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
	root_markers = {
		"tsconfig.json",
		"jsconfig.json",
		"package.json",
		".git",
		"tsconfig.base.json",
	},
	settings = {
		-- "js/ts" wins over both, so set it once instead of duplicating.
		["js/ts"] = { inlayHints = inlay_hint_preferences },
	},
}
