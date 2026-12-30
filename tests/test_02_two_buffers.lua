-- Case 2: deleting one of two editing buffers does NOT open it.
local dir = vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":p:h")
dofile(dir .. "/minimal_init.lua")
local H = dofile(dir .. "/harness.lua")

H.setup_plugin()
H.clean()
local b1 = H.editing("one")
vim.cmd("enew")
local b2 = vim.api.nvim_get_current_buf()
vim.api.nvim_buf_set_lines(b2, 0, -1, false, { "two" })
vim.bo[b2].modified = true
vim.api.nvim_buf_delete(b1, { force = true })
H.settle()
H.eq(H.opens, 0, "deleting one of two editing buffers does not open the dashboard")
H.finish()
