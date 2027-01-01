# lastbuf-dashboard.nvim

Open the [Snacks dashboard](https://folke.github.io/snacks.nvim/#!/snacks/dashboard.lua.html)
when the last editing buffer is deleted — so you land on the dashboard
instead of an empty `[No Name]` placeholder.

This is a 1:1 port (restructured as a standalone lazy.nvim plugin) of the
well-known "dashboard on last buffer delete" autocmd block, with one
deliberate behaviour change documented below.

## Requirements

- Neovim >= 0.10
- [folke/snacks.nvim](https://github.com/folke/snacks.nvim) with the
  `dashboard` extra enabled

## What counts as an "editing" buffer

Identical to the source block:

- buffers with a non-empty `'buftype'` (help, terminal, quickfix, nofile,
  ...) never count;
- a modified buffer counts;
- an empty, unmodified placeholder (`[No Name]`, one empty line) does not
  count;
- anything else that is listed counts.

The dashboard is **not** opened while Neovim is shutting down
(`ExitPre`/`VimLeavePre`), while a session is loading (`vim.g.SessionLoad`),
while a floating window is focused, or when a dashboard window is already
shown.

## Install (lazy.nvim / LazyVim)

Drop this into `~/.config/nvim/lua/plugins/lastbuf-dashboard.lua` (LazyVim)
or your lazy.nvim spec directory:

```lua
return {
  "electric-cosmos/lastbuf-dashboard.nvim",
  version = "*",
  lazy = false, -- setup() registers the autocmds, so load at startup
  dependencies = { "folke/snacks.nvim" },
  opts = {}, -- or pass an options table (below)
}
```

`setup()` is idempotent (it clears and recreates the plugin's augroup), and
there is no `plugin/` autoload file — the `opts = {}` spec is what enables
it.

## Options

| Option | Default | Description |
| --- | --- | --- |
| `enabled` | `true` | `false` makes `setup()` register nothing. |
| `open` | `function() require("snacks").dashboard() end` | Called (via `pcall`) when the dashboard should open. |
| `ignore_buftypes` | `{}` | Extra buftypes that never count as editing buffers. The built-in "any non-empty buftype is special" rule always applies; this list only adds exclusions. |
| `ignore_filetypes` | `{}` | Filetypes that never count as editing buffers. |

## API

- `require("lastbuf-dashboard").setup(opts)` — enable/configure (idempotent).
- `require("lastbuf-dashboard").maybe_open_dashboard(buf)` — exported for
  tests; returns `true` when the dashboard was opened.
- `require("lastbuf-dashboard").disable()` — remove all autocmds.

## Removal

1. Delete the spec file (e.g. `~/.config/nvim/lua/plugins/lastbuf-dashboard.lua`).
2. Run `:Lazy clean` (or restart Neovim).

## Behaviour notes

- The aborted-`:qa` recovery (resetting the exiting flag on a later
  `BufEnter`/`CmdlineLeave`) is a deliberate improvement over the original
  local autocmd block, which never reset the flag and so suppressed the
  dashboard for the rest of the session. Both reset paths are covered by
  the test suite (`tests/test_06_shutdown.lua`,
  `tests/test_12_cmdlineleave.lua`).

## Behaviour change vs the source block

The source block set a global "exiting" flag on `ExitPre`/`VimLeavePre` but
never reset it, so after an aborted `:qa` the dashboard would never open
again for the rest of the session. This plugin resets the flag on a later
`BufEnter`/`CmdlineLeave` (guarded by `v:exiting`, so it cannot fire
mid-shutdown). Everything else is unchanged.

## Tests

```
./tests/run.sh   # exit 0 = all pass (headless, isolated XDG state dirs)
```

## Note

This repository is AI-assisted (agent-built, human-owned). See
`INSTALL.md` for install/remove procedures on other machines and via nix.

## License

MIT — see [LICENSE](LICENSE). Copyright (c) 2026 lastbuf-dashboard.nvim
contributors.
