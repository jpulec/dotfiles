import { spawnSync } from "node:child_process"
import { accessSync, constants } from "node:fs"
import { join } from "node:path"

// Runs every agent shell command in its own transient systemd scope, outside
// opencode.service's cgroup. Without this, a runaway build or test suite counts
// against the server's memory limits and systemd-oomd kills the whole server and
// every session with it (2026-11-05: a monorepo `turbo test:unit` took it down
// with 1848 processes). In its own scope, oomd or MemoryMax kills only that command.
//
// The scope is applied by swapping the shell executable for a wrapper rather than
// rewriting the command: `create.before` runs before opencode's permission scan, so
// a rewritten command made every prompt see `exec systemd-run ...` and offer
// "Always allow: exec *", and broke every configured allow rule.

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

const SCOPED_BASH = join(import.meta.dirname, "..", "shell-scope", "bin", "bash")

function isExecutable(path: string): boolean {
  try {
    accessSync(path, constants.X_OK)
    return true
  } catch {
    return false
  }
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
    if (process.platform !== "linux" || !isExecutable(SCOPED_BASH) || !systemdRunWorks()) return

    await ctx.shell.hook("create.before", (event) => {
      // The wrapper always execs /usr/bin/bash, so leave other shells untouched.
      if (event.shell !== "/usr/bin/bash" && event.shell !== "bash") return
      event.shell = SCOPED_BASH
    })
  },
}
