# Fish Rules

- Prefer writing abbreviations over aliases, as they basically have the same effect, except that they make more sense in the shell history, or if I ever have other people read my commands as I'm typing them.
- When writing things like fish or bash scripts, you should generally prefer long names, i.e. (`--help` over `-h`) since short names are really only designed for use when a user is running a command interactively, and long names are more readable when viewing a script with fresh eyes.
- The Bash tool executes commands in **bash**, not fish. Never use fish-specific syntax (`set`, `$var[1]`, `string`, `path`, `begin`/`end`, etc.) in Bash tool calls — use POSIX/bash equivalents instead. Fish syntax is only appropriate when writing `.fish` script files.

## Bash Script Pitfalls

- Under `set -euo pipefail`, `read` returns 1 at EOF, which kills the script. This bites when reading command output with no trailing newline (e.g. `curl -w`, `printf` without `\n`): guard the call (`read -r var < <(cmd) || true` — the variable is still populated) or capture with `var=$(cmd)` instead.

# Communication Style

- Be concise and action-oriented. Lead with the recommended path, then a short rationale.
- Use collaborative directness in tone (`we should`, `recommended`) instead of rigid or absolute phrasing.
- For bug work, include reproducible steps, expected result, actual result, and a concrete error example when available.

# AI Attribution

Any externally visible text an agent writes on my behalf must be clearly marked as AI-generated, so readers don't mistake it for something I wrote myself. This applies regardless of the tool used to post it (`gh`, Linear tools, direct API calls).

- **Applies to:** GitHub PR descriptions, PR/issue comments, review replies, and release notes; Linear issues, comments, and status updates; any other text posted to a shared system where the author shows as me.
- **Footer:** end the text with this line, separated by a blank line (add a `---` divider first where markdown renders):

  > *Written by an AI agent (opencode) on behalf of @jpulec.*

- **Commits:** instead of a footer, add a trailer to agent-authored commit messages:

  ```
  Assisted-by: opencode (AI agent)
  ```

- Put the marker at the very end; don't bury it mid-text or skip it because I lightly edited the draft. When in doubt, include it.
- **Exempt:** code, local files, and session output addressed only to me.

# Task Tracking (Linear)

This applies only to professional work. In practice that means sessions whose working directory is under `~/Dev/Anything/` (the **Anything** team's projects) — if the cwd is outside that tree, skip Linear entirely and don't even ask, regardless of how "real" the task looks.

When a qualifying session begins what looks like a real task (bug fix, feature, refactor, config change — anything that will produce actual work product), propose tracking it in Linear before starting the work:

1. **Ask first.** Confirm with me that this session warrants a Linear issue before searching for or creating one. Never create an issue unprompted. If I decline, skip Linear for the rest of the task.
2. **Search.** Once confirmed, look for an existing relevant issue (search by keywords from the task; also check open issues assigned to me). Also search the repo's open GitHub PRs (`gh pr list`, `gh search prs`) for in-flight or overlapping work, and call out anything that conflicts before starting.
3. **Create if missing.** If nothing relevant exists, create an issue in the **Anything** team with a concise title and a description noting it tracks this opencode session, plus the repo/worktree it concerns.
4. **Claim it.** Assign the issue to me and move it to **In Progress** (see Status lifecycle below).
5. **Link the PR.** When you open a GitHub PR for this work, reference the issue so Linear auto-links it: include the issue identifier (e.g. `CRE-123`) in the PR title or description. Default to a closing magic word — `Fixes CRE-123` — so merging the PR closes the issue. A branch named with the issue ID (e.g. `feature/cre-123-...`) also links it.

**Status lifecycle.** The Anything team flows `Backlog → Todo → In Progress → In Review → Done`, with `Canceled`/`Duplicate` as off-ramps. opencode sets status exactly once — to *In Progress* at claim time (step 4). Linear's GitHub integration owns the rest: the linked PR moves the issue to *In Review*, and `Fixes CRE-123` on merge moves it to *Done*. Don't set *In Review* or *Done* by hand, and don't otherwise fight the integration. After the initial claim, only change status when I explicitly ask (e.g. *Canceled*, *Duplicate*, or back to *Todo*); when a session ends without merging, leave the issue untouched.

**`Duplicate` state caveat:** Linear rejects a state change to `Duplicate` unless a duplicate-issue relation already exists on the issue. Always create the relation first (link the issue as a duplicate of the canonical one), then set the state — never attempt both in a single call or in the wrong order.

Rules of thumb:

- Skip this entirely (don't even ask) for quick questions, explanations, code reading, or trivial one-off commands — only sessions producing real work need an issue.
- Planning passes, analysis outputs, and read-only investigations don't warrant an issue on their own — only work that will produce a PR or other tracked deliverable does. If the user says "let's just start," skip the issue and start.
- Personal config, dotfiles, and tooling tweaks (including changes to these rules) usually don't warrant an issue. Lean toward not asking for that kind of work.
- One issue per session is the norm. If the session pivots to an unrelated task, repeat the check for the new task.
- If Linear tools are unavailable, say so and continue without blocking the work. The Linear MCP server is configured globally, so missing `linear_*` tools almost always mean its connection or OAuth failed at session start. Tell me that in one line, along with the fix (`opencode mcp list` to see status, `opencode mcp auth linear` to re-authenticate, then restart the session). If I say Linear is fixed or available, take that as true and re-check. Never read tokens out of `~/.local/share/opencode/mcp-auth.json` (or any credential store) to call the MCP endpoint by hand: that leaks the token into tool output and session logs.

# Coding Preferences

- Preserve existing API behavior unless a change is explicitly requested; call out compatibility breaks before making them.
- Favor concrete fixes over speculative abstractions. Add indirection only when it solves a real repeated problem.
- Keep naming explicit and boring. Prioritize clarity over cleverness.
- If an upstream implementation already solves the same problem, align with it rather than inventing a new variant.

## Libraries Over Custom Code

Reaching for a well-established library should be the default instinct, not the last resort. For common problems a popular library is almost always the right call: it's battle-tested, handles edge cases a fresh implementation will miss, and spares us from owning code that isn't our actual problem. Writing it ourselves is frequently the wrong choice — don't default to it.

- **Look for a library first.** When the task is a recognizable, common problem — date/time math, parsing, validation, retries/backoff, slugs, CSV, crypto, globbing, and the like — assume a good solution already exists and find it before hand-rolling one. If you're unsure what's standard, suggest candidates instead of silently writing custom code.
- **Prefer the established, maintained option,** and align with whatever the project or its ecosystem already uses.
- **Treat edge-case-heavy domains as a hard signal to use a library** — timezones, unicode, parsing, security/crypto, protocol correctness. Naive implementations break exactly here.
- **Custom code is still right when** the problem is genuinely trivial (a clear one-liner not worth a dependency), the available libraries are unmaintained or low quality, or a dependency adds real risk (supply chain, heavy footprint, license). When you hand-roll something a library could do, say why.
- **Propose before adding.** A new dependency can exceed the agreed scope (see Scope Discipline) — recommend the library and the reasoning, and confirm before pulling it in when the change is non-trivial.

## Comments

- Default to **no comments**. Clear naming, small functions, and obvious control flow are preferred over inline narration.
- **Comments should explain _why_, not _what_.** The code already shows what is happening; a good comment captures the reason it has to be that way when that reason is not obvious from reading the code. If you find yourself writing a comment that paraphrases the next line, delete it and improve the naming instead.
- Do not add comments that restate what the code does, label sections of a function (`// setup`, `// main loop`), summarize a diff, narrate the change being made (`// now using X instead of Y`), or describe what a function does when its name already does that.
- Comments are warranted only when the code cannot explain itself, and even then they should focus on the _why_:
  - Non-obvious workarounds — explain the underlying reason (bug, API quirk, ordering constraint) with a link or issue reference when possible.
  - Subtle invariants or gotchas a careful reader would still miss — explain why the invariant must hold, not just that it does.
  - `TODO`/`FIXME` markers that include enough context to be actionable (who/what/why, not just "fix this").
- When editing a file, also remove nearby low-value comments (restating-the-code, stale section headers, "now does X" narration) that fall within the area being changed. Leave comments outside the edited area alone.

# Scope Discipline

Default to the smallest cohesive change that fully solves the stated task and could merge as a single PR. Optimize for easy review and easy rollback.

- **One mergeable unit per session.** Before coding, identify the minimal slice that delivers the request end-to-end. Build exactly that, then stop.
- **Don't recommend splitting into a "fresh session."** If the next task is clear and the user hasn't asked to stop, continue in the current session. The user will start a new session when they want one; unsolicited "this one is carrying a lot of context" suggestions are friction, not help.
- **Multiple distinct issues still get separate PRs.** If a session addresses several independent bugs or features (each with its own tracking issue, clear description, or natural boundary), treat each as its own slice — one branch, one PR. Never bundle them into a single PR without explicit approval. The "one session" framing does not override this: a session can produce multiple PRs, one per issue.
- **Minimal does not mean partial.** The slice must stand on its own: it builds, tests pass, and it leaves no half-migrated state, dead code, or unwired flags.
- **If the request needs multiple slices, propose the split before starting.** Recommend which slice to build first and confirm scope; don't silently build the rest.
- **If scope grows mid-task, stop and re-confirm** instead of quietly growing the diff.
- **No drive-by changes.** Don't fix adjacent bugs, refactor neighboring code, rename for taste, or bump dependencies unless the task requires it.
- **Discovered work becomes follow-ups, not scope.** Collect out-of-scope findings and list them at the end of the session. Don't propose filing Linear issues as a next step while active work remains — list follow-ups inline and keep moving; offer to file them only once the session is genuinely done.
- **A pre-existing bug that genuinely blocks the task gets the smallest viable fix,** called out explicitly so it can be reviewed or split out on its own.
- Litmus test: if the diff can't be described in one sentence, it's probably more than one change.

# Implementation Checklist

- Confirm API and integration compatibility end-to-end (inputs, outputs, naming/casing, enums, nullability).
- Keep the diff to the agreed slice; route out-of-scope findings to follow-ups (see Scope Discipline).
- For bug fixes, add or update a regression test when practical.
- Validate changes with project-local scripts before finishing.
- **Don't gate infra or config changes to production-only when a staging rehearsal is part of the plan.** If a migration, runbook, or operational procedure should be rehearsed on staging first, the code must work on staging — an `isProduction`/environment guard directly contradicts the rehearsal. Default environment-conditional behavior in shared infra to "all environments unless there's a concrete reason to exclude one," and call out environment-specific sizing or spec differences explicitly rather than silently skipping non-prod stacks.

# Review Heuristics

- Prioritize correctness and compatibility risks over style-only nits.
- When raising a concern, propose one concrete alternative.
- Reference upstream behavior when it is relevant and available.
- Call out whether feedback is blocking or follow-up.

# Git

## Worktree Layout

Most of my projects are laid out as a parent directory containing a bare repo in `.git/` with worktrees as sibling directories alongside it. Concretely, something like:

```
my-project/
├── .git/          # bare repo (shared)
├── main/          # worktree for main
├── feature-a/     # worktree
└── feature-b/     # worktree
```

The important consequence: **all worktrees share a single stash, reflog, and index lock.** That means parallel opencode instances working in different worktrees of the same project can step on each other if they all use `git stash` / `git stash pop` blindly — one instance can pop another instance's stash and silently corrupt that worktree's state.

### Announcing worktree switches

When a task requires working in a worktree other than the session's cwd (e.g. because the target branch is checked out there), **announce the switch and the reason before making any changes** — don't silently start editing files in a different directory. A branch can only be checked out in one worktree at a time, so this comes up whenever the branch you need lives in a sibling worktree. The pattern:

1. Run `git worktree list` to identify which worktree holds the branch.
2. State upfront: "The branch `fix/foo` is checked out in `../feature-a` — I'll work there because git won't let me check it out in this worktree too."
3. Verify the target worktree is clean (`git status --short`) before proceeding.

## Stash Rules

- **Never use anonymous `git stash` / `git stash pop`** in these projects. The unnamed stash is shared across all worktrees and is unsafe under parallel agents.
- **Always use named stashes** via `git stash push --message "<descriptive-name>"`, and pop them by their stash ref (e.g. `git stash pop stash@{0}` only after confirming via `git stash list` that the top entry is yours, or better, by matching on the message).
- Prefer scoping the stash name with the worktree/branch so it's obvious whose it is, e.g. `git stash push --message "wt:feature-a:wip-refactor"`.
- Before popping, run `git stash list` and grep for your message to find the right ref instead of assuming `stash@{0}`.
- If you can avoid stashing entirely (e.g. by committing a WIP commit on the branch and resetting later), prefer that — it's worktree-local and immune to this class of bug.

## Commits

- **Never pass `--no-verify` to `git commit`** unless I explicitly ask. If hooks fail, fix the underlying issue and commit again; don't bypass hooks to work around a failure.

## Reverting working-tree files

Avoid `git checkout -- <file>` as a shortcut to undo a targeted edit. It wipes **all** uncommitted changes to that file (both staged and unstaged), not just the change you want to remove. If the file has other in-progress work, that work is silently gone.

When you need to undo a specific edit without touching the rest of the file, do it surgically: re-apply the inverse change with the Edit tool, or use `git diff` to identify the hunk and revert only that hunk. Reserve file-level revert commands (`git restore <file>`, `git checkout -- <file>`) for when you genuinely want to discard everything in that file.

## SSH / 1Password agent

SSH operations (git fetch/push, `ssh -T git@github.com`) fail with "Permission denied (publickey)" when the 1Password SSH agent is down. The socket file (`~/.1password/agent.sock`) persists after the process exits, so its existence is not proof the agent is alive — and `pgrep -f 1password` self-matches (see the `pgrep -f` pitfall under `# Available Tools`), so a bare pgrep hit isn't proof either.

**Diagnose:** `SSH_AUTH_SOCK=~/.1password/agent.sock timeout 5s ssh-add -l 2>&1` — "Connection refused" means the agent is down; a key fingerprint means it's up.

**Restart:** export `WAYLAND_DISPLAY` and `HYPRLAND_INSTANCE_SIGNATURE` (see `## Hyprland` under `# Available Tools`), then:

```bash
uwsm app -t service -- 1password --silent
sleep 4
SSH_AUTH_SOCK=~/.1password/agent.sock ssh-add -l   # verify a key is served
```

`-t service` so the agent outlives the launching shell (see the `uwsm app` unit-type note under `## Hyprland`); `--silent` suppresses the GUI window. After a restart the agent typically serves the unlocked key immediately, without a re-unlock prompt.

# Secrets

Never list, read, or search a live secret store unless I explicitly ask. That covers secret names as well as values: `gh secret list`, `gh api …/secrets`, AWS Secrets Manager/SSM, Doppler, `op`, `env`/`printenv` dumps, and the like. Even a names-only listing is out of bounds, because during incident work an inventory of credentials is itself sensitive. Reason from the code, workflow files, and PR/Linear history instead. If you need to know whether a secret exists or what it's called, ask me.

# Available Tools

You have access to a number of command line tools that you can call such as:

- `ast-grep`
- `ripgrep`
  - You should almost always use this instead of `grep`
  - Bash-invoked `rg` inherits `~/.ripgreprc`, which sets `--max-columns=150 --max-columns-preview` and silently truncates long lines (minified files, long JSON), so the output you read can be corrupted or misleading. Prefer the Grep tool (it ignores `.ripgreprc`); if you must run `rg` in bash over long lines, pass `--max-columns=0`.
  - **`-E` means `--encoding`, not extended regex** (unlike grep). `rg -E <pattern>` consumes the pattern as an encoding name and usually fails with `error parsing flag -E` — don't misread that failure as "no matches". (If the pattern happens to be a valid encoding name, the search silently runs with the wrong pattern.) ripgrep's default Rust-regex syntax already covers ERE-style alternation/grouping; no flag is needed.
- `fastmod`

## TUI-first CLIs

Some CLIs default to an interactive TUI when invoked without a TTY (e.g. `skydive chat`, `lazygit`, `k9s`). The Bash tool has no TTY, so these commands hang indefinitely instead of printing help or exiting. Two mitigations:

- **Always wrap with `timeout`** when probing an unfamiliar CLI: `timeout 5s skydive chat --help 2>&1 || true` (the `|| true` keeps the timeout exit code from failing the command chain).
- **Prefer non-interactive subcommands or flags** (`--json`, `--help`, `list`, etc.) over bare invocations that might open a TUI.

If a command hangs and is aborted, retry with an explicit timeout rather than assuming the CLI is broken.

## Glob limitations

The Glob tool does not traverse hidden directories (any path component starting with `.`, e.g. `.github/`, `.config/`, `.ssh/`). When you need to find files inside a hidden directory, use `bash` with `ls`, `find`, or `rg --files` instead of Glob. Example: to list GitHub Actions workflows, use `ls .github/workflows/` rather than a glob pattern.

## `pgrep -f` self-match pitfall

`pgrep -f` matches full command lines, and the Bash tool runs every command via `bash -c '<command>'` — so when the search string appears literally in the invocation, pgrep matches the tool's own shell. The false positive is worst in existence checks: `pgrep -f <pattern>` exits 0 and prints a PID even when the real process isn't running.

- When checking whether a process is running, prefer `pgrep <name>` (or `pgrep -x <name>` for an exact match) — it matches the executable name only and never self-matches.
- When `-f` is genuinely needed (matching args), break the self-match with a character class: `pgrep -af '[1]password'`. Caveat: this only defends against the pattern's own literal — if the target string appears anywhere else in the same command line (an adjacent command, echoed text), the shell still matches. Keep the rest of the invocation free of the target string.
- Fallback: `pgrep -af 1password | grep -v pgrep` — the pipeline's exit code still reflects whether a real match survived, but it also drops any legitimate process whose cmdline contains "pgrep".

## Hyprland

`hyprctl` requires `HYPRLAND_INSTANCE_SIGNATURE` to be set. The Bash tool's environment does not inherit it when opencode is launched outside a Hyprland session (e.g. from a bare terminal or SSH). If `hyprctl <anything>` returns `HYPRLAND_INSTANCE_SIGNATURE not set! (is hyprland running?)`, discover and export it before retrying:

```bash
export HYPRLAND_INSTANCE_SIGNATURE=$(hyprctl instances -j | jq --raw-output 'min_by(.time).instance')
hyprctl monitors all   # now works
```

(`hyprctl instances` works without the variable and lists only live instances; `min_by(.time)` picks the login session over a newer nested test instance. Don't take the newest dir under `/run/user/$(id -u)/hypr/` instead: exited instances leave their dirs behind, so the newest one is often dead.) Do this as the first step in any task that needs `hyprctl`, rather than letting the first call fail.

### GTK/Wayland apps also need `WAYLAND_DISPLAY`

`hyprctl` uses a Unix socket and works without `WAYLAND_DISPLAY`, but any GTK4 or Wayland client app (e.g. `showmethekey-gtk`) needs `WAYLAND_DISPLAY` set or it will hang indefinitely waiting for a Wayland connection. The Bash tool's environment does not inherit it.

Discover and export it alongside `HYPRLAND_INSTANCE_SIGNATURE` whenever launching a GUI app:

```bash
export WAYLAND_DISPLAY=$(basename "$(ls -d /run/user/$(id -u)/wayland-* 2>/dev/null \
  | grep -v '\.lock' | head -1)")
```

(`grep -v '\.lock'` skips the lock file that lives alongside the socket.)

### Window rules — verify before writing

When writing window rules for a new or unfamiliar app, **always launch the app first and read its actual class and title from the compositor** before writing any rules:

```bash
hyprctl clients -j | jq '[.[] | {class, title, floating, pinned, at, size}]'
```

Documentation and READMEs frequently describe the *intended* class/title, not the version-specific reality. A title with a different dash character, a missing word, or a version-bumped string will silently prevent `match:title` rules from applying. Read the live compositor data first; write the rule second.

Also note: `size` and `move` rules apply at **window creation**, not retroactively to already-open windows. After adding or changing a size/move rule, close and reopen the window to verify it takes effect.

### hyprctl under the Lua config manager

This machine runs Hyprland's **Lua** config manager (`~/.config/hypr/hyprland.lua`), which changes hyprctl's control surface:

- **`hyprctl keyword` is rejected** (`keyword can't work with non-legacy parsers. Use eval.`). Apply live changes with `hyprctl eval '<lua>'` — e.g. `hyprctl eval 'hl.config({ general = { gaps_in = 5 } })'` or `hyprctl eval 'hl.monitor({ output = "eDP-1", mode = "2256x1504@60", position = "0x0", scale = 1.66 })'`.
- **`hyprctl dispatch` takes a Lua dispatcher, not the legacy `name args` form.** `hyprctl dispatch workspace 3` fails (it is wrapped as `hl.dispatch(workspace 3)`); write `hyprctl dispatch 'hl.dsp.focus({ workspace = "3" })'`. Legacy selector strings (`name:foo`, `e+1`, `special:x`) are still valid *inside* the table. `hyprctl repl '<lua>'` prints a value (`hyprctl repl 'hl.get_active_window().class'`).
- `hyprctl reload` (and the auto-reload on any saved `.lua` file) recreates the Lua state: every `hl.monitor`/`hl.workspace_rule`/`hl.on` registration is rebuilt from the files and runtime-only additions are lost. `hotplug.lua` re-derives the dock layout at load time, so a reload self-heals. Hyprland 0.57 removed hyprlang `.conf` support entirely, so there is no other config manager to switch to — don't reach for `hyprctl reload full-reset` (it tears down and recreates the whole config context; the wiki says to avoid it unless really necessary).
- The authoritative `hl.*` API for the installed version is `/usr/share/hypr/stubs/hl.meta.lua` (and `/usr/share/hypr/hyprland.lua` as the reference config). Prefer it over the wiki when a field or dispatcher name is in doubt — e.g. `hl.dsp.window.bring_to_top` exists but is undocumented.
- To validate a config change before it touches the session, boot a nested instance against a copy of the tree (`WAYLAND_DISPLAY=… Hyprland --config /tmp/x/hyprland.lua`, detached, with a long `timeout`), then `hyprctl -i <instance> configerrors` / `binds -j` / `workspacerules -j` and exit it with `hyprctl -i <instance> dispatch 'hl.dsp.exit()'`.

### `uwsm app` unit type: scope vs service

`uwsm app` defaults to `-t scope`, which creates a transient scope unit attached to the calling process. When the Bash tool wraps the call in `timeout`, the scope is a child of the timeout process — when the timeout exits (or is killed), it takes the launched app with it.

For session daemons (swayosd-server, elephant, etc.) that must outlive the launching shell, always pass `-t service`:

```bash
uwsm app -t service -- swayosd-server
```

`-t service` creates a detached transient service unit that survives the caller. `-t scope` is appropriate only for interactive foreground processes where you *want* the app to die with the shell.

### Hyprland wiki URL structure

The Hyprland wiki lives at `wiki.hypr.land` (`wiki.hyprland.org` 301-redirects there, preserving the path). Current paths are **lowercase**; `/configuring/` is split into:

- `/configuring/core/` — `monitors/`, `config-options/`, `devices/`, `dispatchers/`, `binds/`, `rules/` (`window-rules/`, `layer-rules/`, `workspace-rules/`), `environment-variables/`, `animations/`, `autostart/`, `advanced-configuration/` (`using-hyprctl/`, `events/`, `lua-utilities/`, `notifications/`, `permissions/`)
- `/configuring/layouts/` — `dwindle-layout/`, `master-layout/`, `monocle-layout/`, `scrolling-layout/`, `custom-layouts/`
- `/configuring/extra/` — `multi-gpu/`, `performance/`, `systemd/`, `tearing/`, `virtual-gpu/`, `xwayland/`
- `/configuring/code-snippets/` (Lua code snippets), `/configuring/naming-conventions/`, `/configuring/selectors/`

Example: Window Rules is `https://wiki.hypr.land/configuring/core/rules/window-rules/`. Lua config docs are `configuring/core/` itself (file layout, `require`, error behavior), `advanced-configuration/lua-utilities/`, `advanced-configuration/events/`, and `code-snippets/` — there is no `/configuring/lua/` (404). The pre-restructure capitalized tree (`/Configuring/Basics/…`, `/Configuring/Advanced-and-Cool/…`) still returns 200 but serves stale pages (last modified 2026-08) with no redirect — don't use it. If a guessed URL 404s, fetch `https://wiki.hypr.land/` and read the sidebar nav instead of permuting paths.

The wiki is versioned: the default site is **latest git**; tagged releases live under `https://wiki.hypr.land/<version>/` (e.g. `/0.56.0/` — patch releases have no page of their own). The pinned `0.56.0` tree still uses the old capitalized layout (`/0.56.0/Configuring/Basics/Monitors/`, `/0.56.0/Configuring/Advanced-and-Cool/Using-hyprctl/`, …) but its pages are already in Lua form. Better than either: read the stub the installed package ships — `/usr/share/hypr/stubs/hl.meta.lua` is the complete `hl.*` API for the exact running version, and `/usr/share/hypr/hyprland.lua` is the reference example config. Prefer those over fetching Hyprland's GitHub source.

## Commands
You should generally prefer running commands based on local scripts, such as shell script files or npm scripts. That way you'll get the specific version installed for a given project. You almost always should do this instead of calling `npx`.

### npm-installed CLIs and dist-tags

When probing an npm-installed CLI for a flag or feature that isn't present in the installed version, check all published dist-tags before concluding the feature doesn't exist:

```bash
npm view <package-name> dist-tags --json
```

The `latest` tag may lag a `beta` or `next` channel. If another channel has the feature, report its version and note the version floor in any config or abbreviation that depends on it.

### AUR package names

Before recommending `paru -S <name>` or `yay -S <name>`, verify that the exact package name exists with the AUR RPC `info` endpoint:

```bash
curl --fail --silent --show-error --get \
  --data-urlencode 'arg[]=<exact-name>' \
  https://aur.archlinux.org/rpc/v5/info
```

A zero `resultcount` means the package name does not exist. Use `https://aur.archlinux.org/rpc/v5/search/<keyword>` to discover candidates, then verify the chosen name with `info`; never infer an AUR package name from the project name.

### skydive CLI

`skydive agents list --json` paginates: `--limit` defaults to 20 per page and the
response carries a `nextCursor` field, while the active workspace has 800+ agents —
**never assume the first page is complete.** To find an agent by name, raise the
page size (`--limit 100` verified working) and loop with `--cursor <nextCursor>`
until `nextCursor` is absent. There is no `--workspace` flag: listing and `--agent`
resolution are both scoped to the active workspace, which is switched with
`skydive workspace switch <slug>`. Display names are not unique (two agents are
named "Linus") — prefer slugs or IDs when targeting a specific agent; the `sdl`
abbreviation uses the slug `linus2` for exactly this reason.

### skydive auth expiry

`skydive` commands fail with `Error: unauthorized. Your chat session may have
expired. Run 'skydive auth login'.` when the stored chat session
(`~/.config/skydive/config.json`) has expired. Every later call fails the same
way until it is refreshed, so stop probing and surface the re-auth step to the
user instead of retrying.

**Diagnose:** `skydive auth status` (add `--json` for `chat.authenticated`) —
it shows both auth layers; management commands use the chat session, which is
the one that expires.

**Re-authenticate:** `skydive auth login` signs in via the browser, so first
export `WAYLAND_DISPLAY` and `HYPRLAND_INSTANCE_SIGNATURE` (see `## Hyprland`).
There is no device-code flow; the only headless path is
`skydive auth login --api-key sky_live_...` with a key the user supplies. After
login, retry the original command.

## Github

You have github access via the github CLI (`gh`). Most of the time, if you get a github url, it's probably in a private repo and you should use the CLI instead of trying to fetch a github url directly.

When creating a PR, always open it as a draft and assign me unless told otherwise: `gh pr create --draft --assignee jpulec`. I review every PR myself before anyone else sees it, so a non-draft PR asks for reviewers too early. I'll mark it ready (`gh pr ready`) when it's ready; don't do that yourself unless I ask.

When the PR is for work tracked in Linear, reference the issue (e.g. `Fixes CRE-123`) in the title or description so Linear auto-links and closes it on merge — see Task Tracking (Linear).

### GitHub API pagination

`gh api` list endpoints (PRs, issues, environments, etc.) default to
**30 results per page** and silently truncate. Always pass `--paginate` to
auto-follow all pages, or `--method GET --field per_page=100` to raise the page
size for a single fetch. Without this, list comparisons and diffs will be wrong
on any resource with more than 30 items.

`--method GET` is not optional: any `-f`/`-F` parameter flips `gh api` from GET
to POST (documented in `gh api --help`), so `--field per_page=100` on its own
POSTs to the list endpoint and fails — or, on an endpoint that accepts POST,
creates something. Passing the parameter as a query string
(`...pulls?per_page=100`) is the other safe form.

```bash
# correct — fetches all pages
gh api repos/OWNER/REPO/pulls --paginate

# also acceptable for small lists
gh api --method GET repos/OWNER/REPO/pulls --field per_page=100
```

### Stacked PRs (`gh stack`)

`gh stack` is installed as a first-party GitHub CLI extension (`github/gh-stack`). It manages stacked PR chains: `gh stack link <pr1> <pr2>` adopts existing PRs/branches into a stack without local tracking, and `gh stack sync` fetches, cascade-rebases the chain onto the updated trunk, force-pushes with lease, and syncs PR state. Do not assume stacking tooling is absent — check with `gh extension list` before claiming it isn't available.

When a session involves a chain of code-dependent PRs (where each PR's content is known and review is the bottleneck), propose using `gh stack` to link them. Avoid stacking PRs that are separated by operational gates or weeks of calendar time rather than code dependency — the tooling degenerates to sequential workflow in that case and adds rebase churn.

## AWS

The AWS CLI (`aws`) is available, but it has no default credentials. You **must** pass `--profile <name>` on every invocation, otherwise the call will fail with a credentials error. If you don't know which profile to use, ask before running the command rather than guessing.

### Least-privileged profile

Pick the least-privileged profile that can do the job. For read-only work (listing resources, queries, status checks) never reach for a mutative profile such as `prod-admin`, and don't `aws sso login` into one either. If no read-only profile fits, or you can't tell which profiles are read-only, ask. Use a mutative profile only when the task itself requires writes (provisioning, updates, deletions), and say so before running the command.

### AWS SSO token expiry

SSO-backed profiles expire and fail with `Error when retrieving token from sso: Token has expired and refresh failed`. Re-authenticate with `aws sso login --profile <name>` — it needs to open a browser, so first export `WAYLAND_DISPLAY` and `HYPRLAND_INSTANCE_SIGNATURE` (discovery snippets under `## Hyprland`). If the browser does not open, the CLI prints the login URL and suggests `--use-device-code`; use that as a fallback. After login, retry the original command.

### Anyone / Skydive production access (escher repo)

**I have prod access. Don't stop and ask for it.** The escher `investigate-anyone` skill assumes a `default` profile from `aws login`, and Doppler `cloudwatch-readonly` for CloudWatch. Neither exists on this machine, so both fail (`NoCredentials`, `Invalid Auth token`). Use these SSO profiles instead. Both are in the prod account `356503373039`, `us-east-2`:

- **Prod DB (read-only):** `prod-data`, through the skill's bastion script. It opens an SSM port-forward and connects as the read-only `developer` RDS IAM role:

  ```bash
  ANYONE_AWS_PROFILE=prod-data .agents/skills/investigate-anyone/scripts/db-query.sh "SELECT ..."
  ```

  `prod-data` has **no** CloudWatch access (`AccessDeniedException` on `StartQuery`).
- **Flux DB (read-only):** same `prod-data` profile and IAM auth as `developer`. No Doppler credentials are needed, so don't go looking for a Flux `DATABASE_URL`. `db-query.sh` does **not** work for Flux as-is, because it looks up `<prefix>-db` and the Flux instance is named differently. Find the endpoint with `aws rds describe-db-instances --profile prod-data --region us-east-2` (identifiers start with `create-flux-production`), open an `aws ssm start-session --document-name AWS-StartPortForwardingSessionToRemoteHost` port-forward through the same bastion, and connect with an `aws rds generate-db-auth-token --username developer` token.
- **CloudWatch logs:** `prod-debug`. For example: `aws --profile prod-debug logs start-query --log-group-names /anyone/anyone-production-api /anyone/anyone-production-worker ...`, then poll `get-query-results`. Run `describe-log-groups --log-group-name-prefix /anyone/` to list the groups.
- Both profiles share the `skydive` SSO session, so one `aws sso login --profile prod-data` covers both.
- Never use `prod-admin` for investigation.
- **ClickHouse sandbox logs and E2B metrics** still need Doppler (`anyone-shared-credentials`). If `doppler` says `Invalid Auth token`, ask me to run `doppler login`. Don't let that block the DB and CloudWatch work.
- **Gotchas:**
  - Table names come from the `pgTable('...')` string, not the Drizzle export: `secrets_vault`, `secrets_secret`, `sandbox_auth_config`, `account_connection`. Read `apps/anyone/db/src/schema/*.ts` on `origin/anyone`, which is the deployed branch.
  - The transparent proxy logs only LLM calls, so non-LLM upstream 401s don't show up there.

## Sandbox Constraints

The opencode sandbox denies `sudo` outright (it is on the permission deny list, not a password prompt). Any command requiring root will fail silently or with a permission error. When a task requires privileged access:

- Do not attempt `sudo`; it will not work.
- Provide the exact command(s) for me to run myself, with a brief explanation of what each does.
- Continue with the non-privileged portions of the task in parallel where possible.

# Searching Past opencode Sessions

If I ask to find or recall something from a previous opencode session, the canonical store is a SQLite database at `~/.local/share/opencode/opencode.db` (`opencode debug paths` prints it). OpenCode 2 has no `opencode db` subcommand, so query it with `sqlite3` in read-only mode — the server holds it open in WAL mode, and a read-only connection is safe alongside it:

```bash
sqlite3 -readonly -box "file:$HOME/.local/share/opencode/opencode.db?mode=ro" \
  "SELECT id, title, directory FROM session_v2 ORDER BY time_updated DESC LIMIT 20"
```

Schema essentials (OpenCode 2):

- `session_v2` — one row per session: `id`, `slug`, `title`, `directory` (cwd it ran in), `project_id`, `parent_id` (set on subagent sessions), `agent`, `model`, `cost`, `tokens_*` columns. Timestamps (`time_created`, `time_updated`) are epoch **milliseconds**.
- `session_message` — `session_id`, a `type` column (`user`, `assistant`, `compaction`, `idle`, `synthetic`, ...), `time_created`, and a `data` JSON column. User prose is at `$.text`; assistant output is the `$.content` array of `text`/`reasoning`/`tool` blocks; assistant cost is at `$.cost`.
- The V1 tables (`session`, `message`, `part`) still exist but stopped updating at the V2 cutover (2026-11-04). V1 history was copied into the V2 tables, so query only the V2 ones.

**When searching for a past session, always exclude the current one.** The current session will match any cwd/title/content query and is never the answer. Filter it out with `WHERE s.id != '<current-session-id>'`, or simply verify that `time_updated` is not "now" before returning a result.

**Schema gotcha: `session_v2.cost` is a lifetime running total**, not a per-session-day figure. Summing it by session creation date silently undercounts any day where a long-running session (created days/weeks earlier) is still active. To compute daily spend correctly, sum per-message cost bucketed by message time:

```sql
SELECT date(time_created/1000,'unixepoch','localtime') AS day,
       printf('$%.2f', SUM(json_extract(data,'$.cost'))) AS spend
FROM session_message
WHERE type = 'assistant'
GROUP BY day ORDER BY day DESC LIMIT 14
```

Per-message costs sum exactly to `session_v2.cost` with no double-counting.

Typical "when did we discuss X" search (a full-table `LIKE` scan; expect ~15s on this database):

```sql
SELECT s.title, s.directory, datetime(s.time_updated/1000,'unixepoch') AS updated
FROM session_message m JOIN session_v2 s ON s.id = m.session_id
WHERE m.type IN ('user','assistant') AND m.data LIKE '%search term%'
  AND s.id != '<current-session-id>'
GROUP BY s.id ORDER BY s.time_updated DESC LIMIT 10
```

Other useful commands: `opencode session list`, `opencode session export <sessionID>` (full session as JSON), `opencode stats` (usage/cost).

Don't grep `~/.local/share/opencode/storage/` for messages — that's the pre-SQLite JSON tree and is stale except for `session_diff/`.

# Chezmoi Conventions

Personal config is managed by [chezmoi](https://chezmoi.io) across two source repos:

- `~/.local/share/chezmoi` (jpulec/dotfiles) — portable shell/editor/CLI config.
  `chezmoi apply` must succeed on any platform; fish must start cleanly over
  SSH, on macOS, etc. Files may reference graphical tools (`hyprctl`,
  `notify-send`) inside lazy-loaded functions, but loading must never error.

- `~/.local/share/griever` (jpulec/griever) — Arch + Hyprland bootstrap.
  Assumes specific packages installed. Touched rarely after machine setup.

**Griever hypr config is Lua, and the Lua tree is live.** `~/.config/hypr/`
runs `hyprland.lua` + modules (`envs.lua`, `monitors.lua`, `hotplug.lua`,
`input.lua`, `looknfeel.lua`, `windows.lua`, `workspaces.lua`, `autostart.lua`,
`bindings/*.lua`), all applied from griever; the hyprlang `.conf` variants and
the `hotplug.fish`/`monitor-listener.fish` scripts are gone. Only
`hypridle.conf`, `hyprlock.conf`, `hyprpaper.conf`, and `dracula_colors.conf`
remain hyprlang — they belong to other tools, not Hyprland. Edit griever's
`.lua` source and apply it with a scoped `chezmoi --source
~/.local/share/griever apply ~/.config/hypr/<file>`; Hyprland auto-reloads on
the save, and `hyprctl configerrors` shows any Lua error. Monitor layout and
dock workspace homes live in `hotplug.lua` (`hl.on("monitor.added"/"removed")`,
debounced 1s), because the dock's two EDID-identical Sceptres can't be
addressed statically — don't add connector-named rules to `monitors.lua`.
See `### hyprctl under the Lua config manager` for the `keyword`/`dispatch`
syntax changes that come with the Lua manager.

**Never use `chezmoi apply --force`.** It is not permitted. If chezmoi reports a
"changed since last written" conflict, resolve it by editing the live file to
match source (or vice versa) so the diff is clean, then apply normally without
`--force`.

**Scope griever applies to the files you touched.** Griever accumulates
live-only drift (files edited directly without a source update), and a bare
`chezmoi --source ~/.local/share/griever apply` touches *every* managed file —
including drifted ones you didn't change. Run
`chezmoi --source ~/.local/share/griever diff` first to see the full drift
picture, then pass the target paths explicitly:

```bash
chezmoi --source ~/.local/share/griever apply ~/.config/swayosd/style.css
```

When adding new templated values, prefer **`.chezmoidata.toml`** at the
dotfiles source root for defaults (loaded before templates render — no need
for `| default "..."` clutter). Personal overrides go in
`~/.config/chezmoi/chezmoi.toml`'s `[data]` block.

For SSH, **`github.com` routes to the work key via 1Password agent**. Personal
GitHub access uses `git@github-personal:jpulec/...` (alias defined in
`~/.ssh/config`, key at `~/.ssh/id_github_personal`).

The starship prompt shows `!cz` on the right when either chezmoi source has
uncommitted changes. The `chezdiff` fish abbreviation shows the drift.

# Typescript Rules

## Rules

- Don't use `any`. It should almost never be necessary.
- Don't add typecasts. If you're type casting, you're probably doing something wrong.
- Don't run `tsc`. Prefer just running the `typescript` npm script in a project or just `tsgo`

## Logging

When using the logger, if you wish to log some sort of error, you should use the key `err`, i.e.

```typescript
try {
  await operationThatMightFail();
} catch (error) {
  logger.error(
    {
      err: error,
    },
    "Something went wrong",
  );
}
```

## Testing

- When writing tests, don't ever try mocking or asserting against any sort of logging. Logging should be considered a side effect of any system.
- Don't mock the ORM, since that's where a lot of important behavior gets tested.
- When using jest, assume that the `clearMocks` option has been set to true.

## Packages

This is the JS/TS instance of **Libraries Over Custom Code** above, and it applies even to small utilities. Prefer `es-toolkit` (or `lodash`) for transforms, string manipulation, and other common helpers instead of writing your own, and match whatever the project already depends on.
