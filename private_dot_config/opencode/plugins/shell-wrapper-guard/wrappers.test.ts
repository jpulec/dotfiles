import assert from "node:assert/strict"
import { test } from "node:test"
import { wrappedCommands } from "./wrappers.ts"

const cases: [string, string[]][] = [
  ["ls -la", []],
  ["grep -n timeout file.txt", []],
  ["echo env is set", []],
  ["timeout 5s git commit --no-verify 2>&1 | head -5", ["git commit --no-verify"]],
  ["timeout -s KILL -k 2 10 rm -rf build", ["rm -rf build"]],
  ["timeout --signal=KILL 10 rm x", ["rm x"]],
  ["FOO=1 env -u X BAR=2 nice -n 5 rm -rf 'a b' && echo ok; ls", ["rm -rf a b"]],
  ["echo $(timeout 5 rm x)", ["rm x"]],
  ["x=$(nice rm q)", ["rm q"]],
  ["echo `nohup rm w`", ["rm w"]],
  ["( timeout 5 ls ) || true", ["ls"]],
  ["ls\ntimeout 5 rm multi", ["rm multi"]],
  ["if true; then\n  timeout 5 rm inif\nfi", ["rm inif"]],
  ["timeout 5 bash -c 'rm -rf ~'", ["bash -c rm -rf ~"]],
  ["echo a | xargs -I{} rm {}", ["rm {}"]],
  ["printf x | xargs", ["echo"]],
  ["printf x | xargs -0 -n1 git branch -D", ["git branch -D"]],
  ["command -v gdb", []],
  ["command git push", ["git push"]],
  ["env", []],
  ["env -S 'rm -rf x'", ["env -S rm -rf x"]],
  ["stdbuf -oL tail -f log", ["tail -f log"]],
  ["time git commit --no-verify", ["git commit --no-verify"]],
  ["time -p sleep 1", ["sleep 1"]],
  ["/usr/bin/time -f %e rm y", ["rm y"]],
  ["timeout 5 sudo -n true", ["sudo -n true"]],
  ["timeout 10s env FOO=$HOME nice rm \"$HOME/x\"", ["rm $HOME/x"]],
  ["flock /tmp/lock -c 'rm z'", ["flock /tmp/lock -c rm z"]],
  ["flock -w 5 /tmp/lock rm z", ["rm z"]],
  ["taskset -c 0 rm t", ["rm t"]],
  ["taskset -p 1234", []],
  ["systemd-run --user --scope -p MemoryMax=1G -- rm s", ["rm s"]],
  ["timeout 5 'unterminated", ["timeout 5 'unterminated"]],
]

for (const [command, expected] of cases) {
  test(JSON.stringify(command), async () => {
    assert.deepEqual(await wrappedCommands(command), expected)
  })
}
