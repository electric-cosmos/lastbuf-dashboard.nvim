# Install / removal

## 1. This host (LAN Forgejo over SSH)

The canonical repo is private on the LAN Forgejo instance:

```
ssh://forgejo-git/lab/lastbuf-dashboard.nvim.git
```

lazy.nvim spec (e.g. `~/.config/nvim/lua/plugins/lastbuf-dashboard.lua`):

```lua
return {
  "lastbuf-dashboard.nvim",
  url = "ssh://forgejo-git/lab/lastbuf-dashboard.nvim.git",
  opts = {},
  dependencies = { "folke/snacks.nvim" },
}
```

Notes:

- The `forgejo-git` SSH host alias, its key, and LAN reach to the Forgejo
  host exist **only on this host** (see `~/.ssh/config`). On any other
  machine either fix up `~/.ssh/config` or use the public mirror URL below.
- Remove: delete the spec file, then `:Lazy clean`.

## 2. MacBook (macOS, LazyVim) and generic Linux

The GitHub install below is validated on Linux (clean-room lazy.nvim test:
the plugin installs from the mirror, checks out v0.1.1, and loads).
macOS and nix are still untested; the macOS section needs validation in a
later phase.

The public mirror of this repo is
<https://github.com/electric-cosmos/lastbuf-dashboard.nvim>. The LAN
Forgejo repo remains primary; the GitHub repo is a read-only push mirror
synced automatically on push. Install from the mirror with:

```lua
-- ~/.config/nvim/lua/plugins/lastbuf-dashboard.lua (LazyVim)
return {
  "electric-cosmos/lastbuf-dashboard.nvim",
  version = "*",
  lazy = false, -- setup() registers the autocmds, so load at startup
  dependencies = { "folke/snacks.nvim" },
  opts = {},
}
```

Local-path variant (checkout the repo somewhere and point `dir` at it —
works on any platform, no mirror needed):

```lua
return {
  dir = "~/src/lastbuf-dashboard.nvim", -- or an absolute path
  opts = {},
  dependencies = { "folke/snacks.nvim" },
}
```

Remove: delete the spec file, then `:Lazy clean`.

## 3. nix (home-manager / nixvim) — NOT YET VALIDATED

### home-manager / nixvim with `buildVimPlugin`

```nix
# fill <REV> (a commit or tag sha, e.g. "v0.1.1") and <HASH>
# (run once with lib.fakeHash and copy the expected hash from the error)
lastbuf-dashboard = pkgs.vimUtils.buildVimPlugin {
  pname = "lastbuf-dashboard";
  version = "0.1.1";
  src = pkgs.fetchgit {
    url = "https://github.com/electric-cosmos/lastbuf-dashboard.nvim";
    rev = "v0.1.1";
    hash = "<HASH>";
  };
  # snacks.nvim must be available; with nixvim add it to
  # programs.nixvim.plugins or extraPlugins as well.
};
```

Then in home-manager:

```nix
home.packages = [ config.lib.nixvim.wrapRuntime pkgs.lastbuf-dashboard ];
# or for nixvim-managed configs, add the derivation to
# programs.nixvim.extraPlugins / extraConfigLuaPre as appropriate.
```

Enable the plugin from Lua (there is no `plugin/` autoload file):

```lua
require("lastbuf-dashboard").setup({})
```

### LazyVim-under-nix, `dir=` variant

If your LazyVim config is managed by nix but you keep plugin checkouts as
store paths or a home directory, use the same LazyVim spec as section 2 but
with `dir = "<path-to-checkout>"` (e.g. a nix-built store path or
`./lastbuf-dashboard.nvim` relative to your config root).

Remove: remove the package/spec entry and rebuild (`home-manager switch` /
`nixos-rebuild switch`).
