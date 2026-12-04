import { parse, walk } from "sh-syntax"
import type { CallExpr, Node, Word, WordPart } from "sh-syntax"

interface WrapperSpec {
  // Options whose value is the next word, e.g. `timeout -s KILL`.
  optionsWithValue?: readonly string[]
  // Positional arguments between the options and the wrapped command, e.g. timeout's DURATION.
  positionals?: number
  // Options after which the wrapper runs nothing, e.g. `command -v`.
  noExecOptions?: readonly string[]
  // Options that hide the wrapped command inside a string, e.g. `env -S`. The whole command is checked instead.
  opaqueOptions?: readonly string[]
  skipsAssignments?: boolean
  defaultCommand?: string
}

// OpenCode's shell scanner does not check the command behind these wrappers, so a
// wrapped command skips every configured shell rule, including deny.
const WRAPPERS: Record<string, WrapperSpec> = {
  chrt: { optionsWithValue: ["-T", "--sched-runtime", "-P", "--sched-period", "-D", "--sched-deadline"], positionals: 1, noExecOptions: ["-p", "--pid"] },
  command: { noExecOptions: ["-v", "-V"] },
  env: {
    optionsWithValue: ["-u", "--unset", "-C", "--chdir", "-P", "--default-signal", "--ignore-signal", "--block-signal"],
    opaqueOptions: ["-S", "--split-string"],
    skipsAssignments: true,
  },
  exec: { optionsWithValue: ["-a"] },
  flock: { optionsWithValue: ["-w", "--timeout", "-E", "--conflict-exit-code"], positionals: 1, opaqueOptions: ["-c", "--command"] },
  ionice: { optionsWithValue: ["-c", "--class", "-n", "--classdata"], noExecOptions: ["-p", "--pid", "-P", "--pgid", "-u", "--uid"] },
  nice: { optionsWithValue: ["-n", "--adjustment"] },
  nohup: {},
  setsid: {},
  stdbuf: { optionsWithValue: ["-i", "--input", "-o", "--output", "-e", "--error"] },
  "systemd-run": {
    optionsWithValue: [
      "-p", "--property", "-u", "--unit", "-E", "--setenv", "--description", "--slice", "-M", "--machine",
      "-H", "--host", "--uid", "--gid", "--nice", "--working-directory", "--path-property", "--socket-property",
      "--timer-property", "--on-active", "--on-boot", "--on-startup", "--on-unit-active", "--on-unit-inactive",
      "--on-calendar", "--on-timezone-change", "--on-clock-change", "--service-type", "--expand-environment",
    ],
  },
  taskset: { positionals: 1, noExecOptions: ["-p", "--pid"] },
  time: { optionsWithValue: ["-f", "--format", "-o", "--output"] },
  timeout: { optionsWithValue: ["-s", "--signal", "-k", "--kill-after"], positionals: 1 },
  xargs: {
    optionsWithValue: [
      "-a", "--arg-file", "-d", "--delimiter", "-E", "-I", "-L", "-n", "--max-args", "-P", "--max-procs",
      "-s", "--max-chars", "--process-slot-var",
    ],
    defaultCommand: "echo",
  },
}

const WRAPPER_WORD = new RegExp(`(^|[\\s;&|({\`$/])(${Object.keys(WRAPPERS).join("|")})(?=\\s|$)`)
const ASSIGNMENT = /^[A-Za-z_][A-Za-z0-9_]*=/

type Unwrapped = { kind: "command"; words: string[] } | { kind: "none" } | { kind: "opaque"; words: string[] }

function commandName(word: string): string {
  return word.slice(word.lastIndexOf("/") + 1)
}

function matchesOption(word: string, options: readonly string[] | undefined): boolean {
  if (!options) return false
  return options.some((option) => word === option || word.startsWith(`${option}=`) || (!option.startsWith("--") && word.startsWith(option) && word.length > option.length))
}

export function unwrap(initial: readonly string[]): Unwrapped {
  let words = [...initial]
  let unwrapped = false
  for (;;) {
    const name = words[0]
    const spec = name === undefined ? undefined : WRAPPERS[commandName(name)]
    if (!spec) return unwrapped && words.length > 0 ? { kind: "command", words } : { kind: "none" }
    unwrapped = true

    let index = 1
    while (index < words.length) {
      const word = words[index]
      if (word === "--") {
        index++
        break
      }
      if (matchesOption(word, spec.noExecOptions)) return { kind: "none" }
      if (matchesOption(word, spec.opaqueOptions)) return { kind: "opaque", words }
      if (word.startsWith("-") && word !== "-") {
        const takesSeparateValue = spec.optionsWithValue?.includes(word) ?? false
        index += takesSeparateValue ? 2 : 1
        continue
      }
      if (spec.skipsAssignments && ASSIGNMENT.test(word)) {
        index++
        continue
      }
      break
    }
    const original = words
    words = words.slice(index + (spec.positionals ?? 0))
    if (words[0] !== undefined && matchesOption(words[0], spec.opaqueOptions)) return { kind: "opaque", words: original }
    if (words.length === 0) {
      if (!spec.defaultCommand) return { kind: "none" }
      words = [spec.defaultCommand]
    }
  }
}

function sourceText(source: Buffer, node: { start: number; end: number }): string {
  return source.subarray(node.start, node.end).toString("utf8")
}

function partText(source: Buffer, part: WordPart): string {
  switch (part.type) {
    case "Lit":
      return part.value
    case "SglQuoted":
      return part.value
    case "DblQuoted":
      return part.parts.map((inner) => partText(source, inner)).join("")
    default:
      return sourceText(source, part)
  }
}

function wordText(source: Buffer, word: Word): string {
  return word.parts.map((part) => partText(source, part)).join("")
}

function callWords(source: Buffer, call: CallExpr): string[] {
  return call.args.map((word) => wordText(source, word))
}

function collectCalls(root: unknown): CallExpr[] {
  const calls: CallExpr[] = []
  walk(root, (node: Node) => {
    if (node.type === "CallExpr") calls.push(node)
  })
  return calls
}

// Returns the commands OpenCode skipped, as permission resources; empty when nothing needs an extra check.
export async function wrappedCommands(command: string): Promise<string[]> {
  if (!WRAPPER_WORD.test(command)) return []

  let file: Node
  try {
    file = await parse(command)
  } catch {
    return [command]
  }

  const source = Buffer.from(command, "utf8")
  const resources = new Set<string>()
  const addCall = (call: CallExpr, includeUnwrappedCalls: boolean) => {
    const words = callWords(source, call)
    const result = unwrap(words)
    if (result.kind === "command") resources.add(result.words.join(" "))
    else if (result.kind === "opaque") resources.add(result.words.join(" "))
    else if (includeUnwrappedCalls && words.length > 0 && !WRAPPERS[commandName(words[0])]) resources.add(words.join(" "))
  }

  walk(file, (node: Node) => {
    if (node.type === "CallExpr") addCall(node, false)
    if (node.type === "TimeClause" && node.stmt) {
      for (const call of collectCalls(node.stmt)) addCall(call, true)
    }
  })
  return [...resources]
}
