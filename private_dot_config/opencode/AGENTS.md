# Fish Rules

- Prefer writing abbreviations over aliases, as they basically have the same effect, except that they make more sense in the shell history, or if I ever have other people read my commands as I'm typing them.
- When writing things like fish or bash scripts, you should generally prefer long names, i.e. (`--help` over `-h`) since short names are really only designed for use when a user is running a command interactively, and long names are more readable when viewing a script with fresh eyes.
- The Bash tool executes commands in **bash**, not fish. Never use fish-specific syntax (`set`, `$var[1]`, `string`, `path`, `begin`/`end`, etc.) in Bash tool calls — use POSIX/bash equivalents instead. Fish syntax is only appropriate when writing `.fish` script files.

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

Rules of thumb:

- Skip this entirely (don't even ask) for quick questions, explanations, code reading, or trivial one-off commands — only sessions producing real work need an issue.
- Personal config, dotfiles, and tooling tweaks (including changes to these rules) usually don't warrant an issue. Lean toward not asking for that kind of work.
- One issue per session is the norm. If the session pivots to an unrelated task, repeat the check for the new task.
- If Linear tools are unavailable, say so and continue without blocking the work.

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
- **Minimal does not mean partial.** The slice must stand on its own: it builds, tests pass, and it leaves no half-migrated state, dead code, or unwired flags.
- **If the request needs multiple slices, propose the split before starting.** Recommend which slice to build first and confirm scope; don't silently build the rest.
- **If scope grows mid-task, stop and re-confirm** instead of quietly growing the diff.
- **No drive-by changes.** Don't fix adjacent bugs, refactor neighboring code, rename for taste, or bump dependencies unless the task requires it.
- **Discovered work becomes follow-ups, not scope.** Collect out-of-scope findings and list them at the end of the session; offer to file Linear issues for anything worth tracking.
- **A pre-existing bug that genuinely blocks the task gets the smallest viable fix,** called out explicitly so it can be reviewed or split out on its own.
- Litmus test: if the diff can't be described in one sentence, it's probably more than one change.

# Implementation Checklist

- Confirm API and integration compatibility end-to-end (inputs, outputs, naming/casing, enums, nullability).
- Keep the diff to the agreed slice; route out-of-scope findings to follow-ups (see Scope Discipline).
- For bug fixes, add or update a regression test when practical.
- Validate changes with project-local scripts before finishing.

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

## Stash Rules

- **Never use anonymous `git stash` / `git stash pop`** in these projects. The unnamed stash is shared across all worktrees and is unsafe under parallel agents.
- **Always use named stashes** via `git stash push --message "<descriptive-name>"`, and pop them by their stash ref (e.g. `git stash pop stash@{0}` only after confirming via `git stash list` that the top entry is yours, or better, by matching on the message).
- Prefer scoping the stash name with the worktree/branch so it's obvious whose it is, e.g. `git stash push --message "wt:feature-a:wip-refactor"`.
- Before popping, run `git stash list` and grep for your message to find the right ref instead of assuming `stash@{0}`.
- If you can avoid stashing entirely (e.g. by committing a WIP commit on the branch and resetting later), prefer that — it's worktree-local and immune to this class of bug.

## Commits

- **Never pass `--no-verify` to `git commit`** unless I explicitly ask. If hooks fail, fix the underlying issue and commit again; don't bypass hooks to work around a failure.

# Available Tools

You have access to a number of command line tools that you can call such as:

- `ast-grep`
- `ripgrep`
  - You should almost always use this instead of `grep`
  - Bash-invoked `rg` inherits `~/.ripgreprc`, which sets `--max-columns=150 --max-columns-preview` and silently truncates long lines (minified files, long JSON), so the output you read can be corrupted or misleading. Prefer the Grep tool (it ignores `.ripgreprc`); if you must run `rg` in bash over long lines, pass `--max-columns=0`.
- `fastmod`

## Glob limitations

The Glob tool does not traverse hidden directories (any path component starting with `.`, e.g. `.github/`, `.config/`, `.ssh/`). When you need to find files inside a hidden directory, use `bash` with `ls`, `find`, or `rg --files` instead of Glob. Example: to list GitHub Actions workflows, use `ls .github/workflows/` rather than a glob pattern.

## Commands
You should generally prefer running commands based on local scripts, such as shell script files or npm scripts. That way you'll get the specific version installed for a given project. You almost always should do this instead of calling `npx`.

## Github

You have github access via the github CLI (`gh`). Most of the time, if you get a github url, it's probably in a private repo and you should use the CLI instead of trying to fetch a github url directly.

When creating a PR, always assign me unless told otherwise: `gh pr create --assignee jpulec`.

When the PR is for work tracked in Linear, reference the issue (e.g. `Fixes CRE-123`) in the title or description so Linear auto-links and closes it on merge — see Task Tracking (Linear).

### GitHub API pagination

`gh api` list endpoints (secrets, environments, PRs, issues, etc.) default to
**30 results per page** and silently truncate. Always pass `--paginate` to
auto-follow all pages, or `--field per_page=100` to raise the page size for a
single fetch. Without this, list comparisons and diffs will be wrong on any
resource with more than 30 items.

```bash
# correct — fetches all pages
gh api repos/OWNER/REPO/environments/NAME/secrets --paginate

# also acceptable for small lists
gh api repos/OWNER/REPO/environments/NAME/secrets --field per_page=100
```

## AWS

The AWS CLI (`aws`) is available, but it has no default credentials. You **must** pass `--profile <name>` on every invocation, otherwise the call will fail with a credentials error. If you don't know which profile to use, ask before running the command rather than guessing.

## Sandbox Constraints

The opencode sandbox denies `sudo` outright (it is on the permission deny list, not a password prompt). Any command requiring root will fail silently or with a permission error. When a task requires privileged access:

- Do not attempt `sudo`; it will not work.
- Provide the exact command(s) for me to run myself, with a brief explanation of what each does.
- Continue with the non-privileged portions of the task in parallel where possible.

# Searching Past opencode Sessions

If I ask to find or recall something from a previous opencode session, the canonical store is a SQLite database at `~/.local/share/opencode/opencode.db`. Query it with the built-in CLI rather than raw `sqlite3`:

```
opencode db "SELECT id, title, directory FROM session ORDER BY time_updated DESC LIMIT 20" --format json
```

Schema essentials:

- `session` — one row per session: `id`, `slug`, `title`, `directory` (cwd it ran in), `project_id`, `parent_id` (set on subagent sessions), `model`, `cost`, token counts. Timestamps (`time_created`, `time_updated`) are epoch **milliseconds**.
- `message` — `session_id` plus a `data` JSON column; role is at `json_extract(data, '$.role')`.
- `part` — message content, `data` JSON column with `$.type` (`text`, `reasoning`, `tool`, `patch`, ...); prose lives at `$.text` on `text` parts.

**When searching for a past session, always exclude the current one.** The current session will match any cwd/title/content query and is never the answer. Filter it out with `WHERE s.id != '<current-session-id>'`, or simply verify that `time_updated` is not "now" before returning a result.

**Schema gotcha: `session.cost` is a lifetime running total**, not a per-session-day figure. Summing `session.cost` by session creation date silently undercounts any day where a long-running session (created days/weeks earlier) is still active. To compute daily spend correctly, sum per-message cost bucketed by message time:

```sql
SELECT date(json_extract(m.data,'$.time')/1000,'unixepoch') AS day,
       printf('$%.2f', SUM(json_extract(m.data,'$.cost'))) AS spend
FROM message m
WHERE json_extract(m.data,'$.role') = 'assistant'
GROUP BY day ORDER BY day DESC LIMIT 14
```

Per-message costs sum exactly to `session.cost` with no double-counting.

Typical "when did we discuss X" search:

```
opencode db "SELECT s.title, s.directory, datetime(s.time_updated/1000, 'unixepoch') FROM part p JOIN session s ON s.id = p.session_id WHERE p.data LIKE '%search term%' AND json_extract(p.data, '$.type') = 'text' GROUP BY s.id ORDER BY s.time_updated DESC LIMIT 10"
```

Other useful commands: `opencode session list`, `opencode export <sessionID>` (full session as JSON), `opencode stats` (usage/cost).

Don't grep `~/.local/share/opencode/storage/` for messages — that's the pre-SQLite JSON tree and is stale except for `session_diff/`.

# Chezmoi Conventions

Personal config is managed by [chezmoi](https://chezmoi.io) across two source repos:

- `~/.local/share/chezmoi` (jpulec/dotfiles) — portable shell/editor/CLI config.
  `chezmoi apply` must succeed on any platform; fish must start cleanly over
  SSH, on macOS, etc. Files may reference graphical tools (`hyprctl`,
  `notify-send`) inside lazy-loaded functions, but loading must never error.

- `~/.local/share/griever` (jpulec/griever) — Arch + Hyprland bootstrap.
  Assumes specific packages installed. Touched rarely after machine setup.

**Never use `chezmoi apply --force`.** It is not permitted. If chezmoi reports a
"changed since last written" conflict, resolve it by editing the live file to
match source (or vice versa) so the diff is clean, then apply normally without
`--force`.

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
