-- Case 5: an empty unmodified placeholder buffer is ignored (does not
-- block the open); a placeholder WITH content counts as an editing buffer.
local dir = vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":p:h")
dofile(dir .. "/minimal_init.lua")
local H = dofile(dir .. "/harness.lua")

-- (a) empty placeholder remains -> dashboard still opens.
H.setup_plugin()
H.clean()
local be = H.editing("content")
vim.cmd("enew") -- placeholder becomes current; the editing buffer stays listed
vim.api.nvim_buf_delete(be, { force = true })
H.settle()
H.eq(H.opens, 1, "empty unmodified placeholder buffer is ignored")

-- (b) placeholder with content -> counts as editing buffer -> no open.
H.setup_plugin()
H.clean()
local be2 = H.editing("content")
vim.cmd("enew")
local ph = vim.api.nvim_get_current_buf()
vim.api.nvim_buf_set_lines(ph, 0, -1, false, { "placeholder content" })
vim.bo[ph].modified = false
vim.api.nvim_buf_delete(be2, { force = true })
H.settle()
H.eq(H.opens, 0, "placeholder with content counts as an editing buffer")
H.finish()
