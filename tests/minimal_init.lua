-- Minimal init for the headless test suite (loaded by each test_*.lua via
-- dofile; run.sh invokes nvim with -u NONE).
--
-- Read-only use of installed artifacts: puts the plugin under test, the
-- installed snacks.nvim and lazy.nvim (snacks.dashboard() requires
-- lazy.stats) on the runtimepath, enables the snacks dashboard and calls
-- setup() -- mirroring how a lazy.nvim `opts = {}` spec would enable it.
local here = vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":p:h")
local repo = vim.fn.fnamemodify(here .. "/..", ":p")
vim.opt.runtimepath:prepend(repo)

local home = vim.fn.expand("~")
vim.opt.runtimepath:append(home .. "/.local/share/nvim/lazy/snacks.nvim")
vim.opt.runtimepath:append(home .. "/.local/share/nvim/lazy/lazy.nvim")

local ok, err = pcall(function()
  require("snacks").setup({ dashboard = { enabled = true } })
end)
if not ok then
  print("WARN: snacks setup failed: " .. tostring(err))
end

-- Baseline setup(); individual tests re-call setup() with their own opts
-- (setup() is idempotent and clears/recreates the augroup).
local ok2, err2 = pcall(function()
  require("lastbuf-dashboard").setup()
end)
if not ok2 then
  print("WARN: lastbuf-dashboard setup failed: " .. tostring(err2))
end
