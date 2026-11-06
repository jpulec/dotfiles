import { spawnSync } from "node:child_process"
import { basename } from "node:path"

// Runs every agent shell command in its own transient systemd scope, outside
// opencode.service's cgroup. Without this, a runaway build or test suite counts
// against the server's memory limits and systemd-oomd kills the whole server and
// every session with it (2026-11-05: a monorepo `turbo test:unit` took it down
// with 1848 processes). In its own scope, oomd or MemoryMax kills only that command.

interface ShellCreateBefore {
  command: string
  cwd: string
  timeout: number
  shell: string
  env: Record<string, string | undefined>
}

interface Registration {
  dispose(): Promise<void>
}

interface PluginContext {
  shell: {
    hook(name: "create.before", callback: (event: ShellCreateBefore) => void): Promise<Registration>
  }
}

const SCOPE_PROPERTIES = ["MemoryHigh=12G", "MemoryMax=16G", "MemorySwapMax=2G"]
const POSIX_SHELLS = new Set(["bash", "sh", "zsh", "dash"])
const DESCRIPTION_LENGTH = 80

// POSIX single-quoting: the only character that needs escaping inside single
// quotes is the single quote itself, so this is complete without a dependency.
function shellQuote(value: string): string {
  return `'${value.replaceAll("'", `'\\''`)}'`
}

function systemdRunWorks(): boolean {
  const probe = spawnSync("systemd-run", ["--user", "--scope", "--quiet", "--collect", "--", "true"], {
    stdio: "ignore",
    timeout: 10_000,
  })
  return probe.status === 0
}

export default {
  id: "jpulec.shell-scope",
  async setup(ctx: PluginContext) {
    if (process.platform !== "linux" || !systemdRunWorks()) return

    await ctx.shell.hook("create.before", (event) => {
      if (!POSIX_SHELLS.has(basename(event.shell))) return

      const description = `opencode shell: ${event.command.replaceAll(/\s+/g, " ").slice(0, DESCRIPTION_LENGTH)}`
      const properties = SCOPE_PROPERTIES.map((property) => `--property=${property}`).join(" ")

      // `exec` plus `--scope` keeps a single PID chain (outer shell -> systemd-run
      // -> inner shell), so opencode's timeouts, signals, and stdio still reach
      // the command.
      event.command = [
        "exec systemd-run --user --scope --quiet --collect",
        `--description=${shellQuote(description)}`,
        properties,
        "--",
        shellQuote(event.shell),
        "-c",
        shellQuote(event.command),
      ].join(" ")
    })
  },
}
