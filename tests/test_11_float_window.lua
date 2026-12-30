-- Case 11 (TM-0052b fix): :bd issued from a floating window does not open
-- the dashboard. The floating-window context is captured at BufDelete event
-- time; in the pre-fix source block the guard was evaluated inside the
-- deferred vim.schedule callback, after the float had already closed, so
-- :bd from a float wrongly opened the dashboard.
local dir = vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":p:h")
dofile(dir .. "/minimal_init.lua")
local H = dofile(dir .. "/harness.lua")

H.setup_plugin()
H.clean()
local be = H.editing("content")
-- Open a floating window and focus it (the deletion will be issued from it).
vim.cmd("botright 10new")
local float_win = vim.api.nvim_get_current_win()
vim.api.nvim_win_set_config(float_win, {
  relative = "editor",
  row = 5,
  col = 5,
  width = 20,
  height = 5,
  style = "minimal",
})
-- Delete the editing buffer from within the floating window.
vim.api.nvim_set_current_win(float_win)
vim.api.nvim_buf_delete(be, { force = true })
H.settle()
H.eq(H.opens, 0, ":bd from a floating window does not open the dashboard")
H.finish()
