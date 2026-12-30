-- Case 3: :bwipeout of the last editing buffer opens it (BufDelete fires
-- on :bwipeout as well; verified by probe).
local dir = vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":p:h")
dofile(dir .. "/minimal_init.lua")
local H = dofile(dir .. "/harness.lua")

H.setup_plugin()
H.clean()
local b = H.editing("content")
vim.api.nvim_set_current_buf(b)
vim.cmd("bwipeout!")
H.settle()
H.eq(H.opens, 1, ":bwipeout of the last editing buffer opens the dashboard")
H.finish()
