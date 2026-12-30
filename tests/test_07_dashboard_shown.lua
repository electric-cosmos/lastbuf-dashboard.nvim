-- Case 7: no second dashboard if one is already shown.
local dir = vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":p:h")
dofile(dir .. "/minimal_init.lua")
local H = dofile(dir .. "/harness.lua")

H.setup_plugin()
H.clean()
local be = H.editing("content")
-- Show a "dashboard" window: split, give the new window a buffer with the
-- snacks_dashboard filetype. The editing buffer stays listed in the other
-- window.
vim.cmd("vsplit")
vim.cmd("enew")
local db = vim.api.nvim_get_current_buf()
vim.bo[db].filetype = "snacks_dashboard"
vim.api.nvim_buf_delete(be, { force = true })
H.settle()
H.eq(H.opens, 0, "no second dashboard when one is already shown")
H.finish()
