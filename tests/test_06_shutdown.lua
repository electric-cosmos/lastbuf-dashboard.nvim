-- Case 6: no trigger during shutdown (ExitPre/VimLeavePre set the flag).
-- Also covers the deliberate behaviour change: the flag is reset on a
-- later BufEnter so an aborted :qa cannot suppress the dashboard forever.
local dir = vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":p:h")
dofile(dir .. "/minimal_init.lua")
local H = dofile(dir .. "/harness.lua")

local lbd = H.setup_plugin()
H.clean()
-- Simulate the shutdown flag being set (ExitPre/VimLeavePre).
vim.api.nvim_exec_autocmds("ExitPre", {})
vim.api.nvim_exec_autocmds("VimLeavePre", {})
H.eq(H.opens, 0, "no open yet during shutdown")
H.check(lbd.maybe_open_dashboard(nil) == false, "maybe_open_dashboard returns false while exiting")
H.eq(H.opens, 0, "exiting flag suppresses the open")
-- Deliberate behaviour change: a later BufEnter resets the flag (guarded
-- by v:exiting, which is NIL here, so it cannot fire mid-shutdown).
vim.api.nvim_exec_autocmds("BufEnter", {})
H.check(
  lbd.maybe_open_dashboard(nil) == true,
  "dashboard opens again after BufEnter reset (aborted :qa recovery)"
)
H.eq(H.opens, 1, "open counter incremented after flag reset")
H.finish()
