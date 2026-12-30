-- Case 7: the CmdlineLeave half of the aborted-:qa exiting-flag reset.
-- test_06 covers BufEnter; this covers the same guarded reset firing on
-- CmdlineLeave, plus an existence check for the v:exiting guard (which
-- cannot be safely faked inside `nvim -l`, so we assert on the source).
local dir = vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":p:h")
dofile(dir .. "/minimal_init.lua")
local H = dofile(dir .. "/harness.lua")

local lbd = H.setup_plugin()
H.clean()
-- Simulate the shutdown flag being set (ExitPre/VimLeavePre), as test_06 does.
vim.api.nvim_exec_autocmds("ExitPre", {})
vim.api.nvim_exec_autocmds("VimLeavePre", {})
H.eq(H.opens, 0, "no open yet during shutdown")
H.check(lbd.maybe_open_dashboard(nil) == false, "maybe_open_dashboard returns false while exiting")
H.eq(H.opens, 0, "exiting flag suppresses the open")
-- The deliberate behaviour change: a later CmdlineLeave resets the flag
-- (guarded by v:exiting, which is NIL here, so it cannot fire mid-shutdown).
vim.api.nvim_exec_autocmds("CmdlineLeave", {})
H.check(
  lbd.maybe_open_dashboard(nil) == true,
  "dashboard opens again after CmdlineLeave reset (aborted :qa recovery)"
)
H.eq(H.opens, 1, "open counter incremented after CmdlineLeave flag reset")

-- Negative case: vim.v.exiting cannot be safely faked under `nvim -l`
-- (setting vim.v.exiting is not exposed), so assert the guard expression
-- exists in the plugin source: the reset must be skipped when v:exiting
-- is non-zero (a real shutdown in progress).
local init_path = dir .. "/../lua/lastbuf-dashboard/init.lua"
local f = io.open(init_path, "r")
local src = f and f:read("*a") or ""
if f then
  f:close()
end
H.check(
  src:find("vim%.v%.exiting ~= vim%.NIL and vim%.v%.exiting ~= 0", 0) ~= nil,
  "CmdlineLeave/BufEnter reset is guarded by the v:exiting check in init.lua"
)
-- Sanity: v:exiting is indeed not a usable fake here (documents the limitation).
H.check(
  vim.v.exiting == vim.NIL or vim.v.exiting == 0,
  "v:exiting is NIL/0 in the test process (cannot fake a real shutdown)"
)
H.finish()