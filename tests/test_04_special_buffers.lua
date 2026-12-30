-- Case 4: special buffers (help, terminal, nofile, quickfix) remaining do
-- not count as editing buffers, and deleting a special buffer while an
-- editing buffer remains does not open the dashboard.
local dir = vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":p:h")
dofile(dir .. "/minimal_init.lua")
local H = dofile(dir .. "/harness.lua")

-- (a) only special buffers + an editing buffer remain after deletion:
-- the specials must not block the open.
H.setup_plugin()
H.clean()
local be = H.editing("content")
vim.cmd("help") -- current window now shows the help buffer
vim.fn.setqflist({ { text = "item", filename = "f", lnum = 1, col = 1 } })
vim.cmd("copen") -- quickfix window/buffer
vim.cmd("topleft 5new")
vim.bo[vim.api.nvim_get_current_buf()].buftype = "nofile"
vim.cmd("botright 5new | terminal")
vim.api.nvim_buf_delete(be, { force = true })
H.settle()
H.eq(
  H.opens,
  1,
  "special buffers remaining do not count; dashboard opens after last editing buffer goes"
)

-- (b) deleting a special buffer while an editing buffer remains: no open.
-- NOTE: the editing buffer is made in-place (no :enew) because nvim 0.12
-- :enew deletes an empty unmodified placeholder and reuses its bufnr; the
-- debounced check for that deletion would then exclude the editing buffer
-- itself (deleted_buf == its bufnr) and open wrongly. That is faithful
-- source behaviour (the source block excludes deleted_buf the same way);
-- the scenario under test is the special-buffer deletion, so keep it clean.
H.setup_plugin()
H.clean()
local be2 = vim.api.nvim_get_current_buf()
vim.api.nvim_buf_set_lines(be2, 0, -1, false, { "content" })
vim.bo[be2].modified = true
vim.cmd("help")
vim.cmd("bwipeout!") -- wipe the special (help) buffer; editing buffer remains
H.settle()
H.eq(
  H.opens,
  0,
  "deleting a special buffer while an editing buffer remains does not open"
)
H.finish()
