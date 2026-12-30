-- Case 8: setup() twice does not double-trigger (the augroup is cleared
-- and recreated; no duplicate autocmds).
local dir = vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":p:h")
dofile(dir .. "/minimal_init.lua")
local H = dofile(dir .. "/harness.lua")

local DESC_BD = "lastbuf-dashboard: open dashboard when last editing buffer goes"
local function count_bd_autocmds()
  local n = 0
  for _, a in ipairs(vim.api.nvim_get_autocmds({ event = "BufDelete" })) do
    if a.desc == DESC_BD then
      n = n + 1
    end
  end
  return n
end

H.setup_plugin()
H.eq(count_bd_autocmds(), 1, "exactly one BufDelete autocmd after first setup")
H.setup_plugin()
H.eq(count_bd_autocmds(), 1, "setup() twice does not duplicate autocmds")
H.clean()
local b = H.editing("content")
vim.api.nvim_buf_delete(b, { force = true })
H.settle()
H.eq(H.opens, 1, "setup() twice does not double-trigger")
H.finish()
