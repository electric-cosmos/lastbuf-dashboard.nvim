-- Case 1: deleting the last editing buffer opens the dashboard exactly once.
local dir = vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":p:h")
dofile(dir .. "/minimal_init.lua")
local H = dofile(dir .. "/harness.lua")

H.setup_plugin()
H.clean()
local b = H.editing("content")
vim.api.nvim_buf_delete(b, { force = true })
H.settle()
H.eq(H.opens, 1, "deleting the last editing buffer opens the dashboard exactly once")
H.finish()
