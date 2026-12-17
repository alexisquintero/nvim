---
name: Live Neovim Control
description: Run commands, Lua, or inspections against the Neovim instance open in this repo (via nvim-mcp or nvim --server), avoiding wrong-instance targeting on Neovim 0.12.
---

# Live Neovim Control

## 1. Check which Neovim `nvim-mcp` is attached to first

Before calling mutating `tools.nvim.*` tools, verify the connected instance matches the current repo:

```js
await tools.nvim.vim_exec_lua({ code: "return vim.fn.getcwd() .. ' | ' .. vim.v.servername" })
```

On Neovim 0.12, when OpenCode doesn't inherit `$NVIM`, `waldnzwrld/nvim-mcp` falls back to the **newest** socket on disk — which may be an nvim open in a different directory. (On Neovim 0.13+, it uses `serverlist({info=true})` to pick the most recently typed-in instance.)

## 2. Target this repo's Neovim directly via `nvim --server`

If `nvim-mcp` is attached to a different directory (or disconnected), find the socket for `$PWD` directly. Check that the PID in `nvim.<pid>.0` is alive first (`kill -0`) so stale sockets don't hang `--remote-expr`:

```bash
target=$(realpath "$PWD")
for s in "${TMPDIR:-/tmp}"/nvim."$USER"/*/nvim.*.0 "${XDG_RUNTIME_DIR:-/tmp}"/nvim."$USER"/*/nvim.*.0; do
  [ -S "$s" ] || continue
  pid=${s##*/nvim.}; pid=${pid%.0}
  kill -0 "$pid" 2>/dev/null || continue
  cwd=$(nvim --server "$s" --remote-expr 'getcwd()' 2>/dev/null || true)
  if [ -n "$cwd" ] && [ "$(realpath "$cwd" 2>/dev/null)" = "$target" ]; then
    echo "$s"
  fi
done
```

Run commands against that socket:
- Ex command (mode-safe, works in normal/insert/visual):
  ```bash
  nvim --server "$sock" --remote-expr 'execute("colorscheme catppuccin")'
  ```
- Lua expression:
  ```bash
  nvim --server "$sock" --remote-expr 'luaeval("vim.g.colors_name")'
  ```
