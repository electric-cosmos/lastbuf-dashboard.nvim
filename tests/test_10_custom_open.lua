-- Case 10: a custom opts.open is called (and the default open is not).
local dir = vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":p:h")
dofile(dir .. "/minimal_init.lua")
local H = dofile(dir .. "/harness.lua")

local seen = {}
H.setup_plugin({ open = function()
  table.insert(seen, "custom")
end })
H.clean()
-- clean() may fire one debounced check; measure the baseline.
local base = #seen
H.eq(H.opens, 0, "default open counter unused when custom open given")
local b = H.editing("content")
vim.api.nvim_buf_delete(b, { force = true })
H.settle()
H.eq(#seen, base + 1, "custom opts.open is called once")
H.finish()
