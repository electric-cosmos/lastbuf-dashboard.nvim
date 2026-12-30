-- Trace probe for test_04 part (b): who opens the dashboard?
local dir = vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":p:h")
dofile(dir .. "/minimal_init.lua")
local H = dofile(dir .. "/harness.lua")

vim.api.nvim_create_autocmd("BufDelete", { callback = function(a)
  print(string.format(
    "TRACE BufDelete ev.buf=%d buftype=%q cur=%d listed_bufs=",
    a.buf, vim.bo[a.buf].buftype, vim.api.nvim_get_current_buf()))
  local ids = {}
  for _, i in ipairs(vim.fn.getbufinfo({ buflisted = 1 })) do
    table.insert(ids, i.bufnr)
  end
  print("  listed=" .. table.concat(ids, ","))
end })

local opens = 0
local lbd = require("lastbuf-dashboard")
local orig = lbd.maybe_open_dashboard
lbd.maybe_open_dashboard = function(b)
  print("TRACE maybe_open deleted=" .. tostring(b))
  local r = orig(b)
  print("TRACE maybe_open result=" .. tostring(r))
  return r
end

H.setup_plugin({ open = function() opens = opens + 1; print("TRACE OPEN #" .. opens) end })
H.clean()
print("STEP editing")
local be2 = H.editing("content")
print("STEP help")
vim.cmd("help")
print("STEP bwipeout")
vim.cmd("bwipeout!")
H.settle()
print("FINAL opens=" .. opens .. " pass=" .. H.pass .. " fail=" .. H.fail)
vim.cmd("qa!")
