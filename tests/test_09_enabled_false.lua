-- Case 9: opts.enabled = false and disable() stop triggering.
local dir = vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":p:h")
dofile(dir .. "/minimal_init.lua")
local H = dofile(dir .. "/harness.lua")

-- (a) enabled = false: setup() registers nothing.
H.setup_plugin({ enabled = false })
H.clean()
local b = H.editing("content")
vim.api.nvim_buf_delete(b, { force = true })
H.settle()
H.eq(H.opens, 0, "enabled=false stops triggering")

-- (b) re-setup re-enables, then disable() stops triggering again.
local lbd = H.setup_plugin()
H.clean()
local b2 = H.editing("content")
vim.api.nvim_buf_delete(b2, { force = true })
H.settle()
H.eq(H.opens, 1, "re-setup re-enables triggering")
lbd.disable()
local b3 = H.editing("content")
vim.api.nvim_buf_delete(b3, { force = true })
H.settle()
H.eq(H.opens, 1, "disable() stops triggering")
H.finish()
