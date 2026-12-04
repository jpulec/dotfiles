import { wrappedCommands } from "./wrappers.ts"

// OpenCode 2.2.6's shell scanner does not check the command behind wrappers such as
// `timeout`, `env`, `nice`, or `xargs`: `timeout 5 <anything>` runs with no prompt,
// even when <anything> matches a deny rule. This re-checks the wrapped commands
// against the session's real permission rules before the shell tool runs.

interface ToolExecuteBefore {
  tool: string
  readonly sessionID: string
  readonly agent: string
  readonly messageID: string
  readonly id: string
  input: unknown
}

interface Registration {
  dispose(): Promise<void>
}

interface PluginContext {
  tool: {
    hook(name: "execute.before", callback: (event: ToolExecuteBefore) => Promise<void>): Promise<Registration>
  }
  permission: {
    assert(input: {
      sessionID: string
      agent?: string
      action: string
      resources: string[]
      source?: { type: "tool"; messageID: string; id: string }
    }): Promise<void>
  }
}

const SHELL_TOOLS = new Set(["shell", "bash"])

function commandOf(input: unknown): string | undefined {
  if (typeof input !== "object" || input === null || !("command" in input)) return undefined
  return typeof input.command === "string" ? input.command : undefined
}

export default {
  id: "jpulec.shell-wrapper-guard",
  async setup(ctx: PluginContext) {
    await ctx.tool.hook("execute.before", async (event) => {
      if (!SHELL_TOOLS.has(event.tool)) return
      const command = commandOf(event.input)
      if (command === undefined) return

      const resources = await wrappedCommands(command)
      if (resources.length === 0) return

      await ctx.permission.assert({
        sessionID: event.sessionID,
        agent: event.agent,
        action: "shell",
        resources,
        source: { type: "tool", messageID: event.messageID, id: event.id },
      })
    })
  },
}
