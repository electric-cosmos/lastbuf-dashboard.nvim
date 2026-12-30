-- Debug probe for test_04 part (b): why does wiping a special buffer open
-- the dashboard when an editing buffer remains?
local dir = vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":p:h")
dofile(dir .. "/minimal_init.lua")
local H = dofile(dir .. "/harness.lua")

local function dump(tag)
  local rows = {}
  for _, info in ipairs(vim.fn.getbufinfo()) do
    table.insert(rows, string.format(
      "buf=%d listed=%s name=%q buftype=%q ft=%q mod=%s",
      info.bufnr, tostring(info.listed), vim.api.nvim_buf_get_name(info.bufnr),
      vim.bo[info.bufnr].buftype, vim.bo[info.bufnr].filetype,
      tostring(vim.bo[info.bufnr].modified)))
  end
  print(tag .. " | cur=" .. vim.api.nvim_get_current_buf() .. " | " .. table.concat(rows, " ; "))
end

H.setup_plugin()
H.clean()
dump("AFTER_CLEAN")
local be2 = H.editing("content")
dump("AFTER_EDITING")
vim.cmd("help")
dump("AFTER_HELP")
print("about_to_bwipe cur=" .. vim.api.nvim_get_current_buf() .. " be2=" .. be2)
vim.cmd("bwipeout!")
dump("AFTER_BWIPEOUT")
H.settle()
print("FINAL opens=" .. H.opens)
vim.cmd("qa!")
