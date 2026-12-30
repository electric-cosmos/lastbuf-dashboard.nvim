-- Shared test helpers for the lastbuf-dashboard.nvim headless suite.
local H = { pass = 0, fail = 0, opens = 0 }

function H.check(cond, msg)
  if cond then
    H.pass = H.pass + 1
  else
    H.fail = H.fail + 1
    print("FAIL: " .. msg)
  end
end

function H.eq(actual, expected, msg)
  H.check(
    actual == expected,
    string.format("%s (expected %s, got %s)", msg, tostring(expected), tostring(actual))
  )
end

-- setup() the plugin with a counting opts.open unless overridden by opts.
function H.setup_plugin(opts)
  local lbd = require("lastbuf-dashboard")
  H.opens = 0
  local o = vim.tbl_deep_extend("force", {
    open = function()
      H.opens = H.opens + 1
    end,
  }, opts or {})
  lbd.setup(o)
  return lbd
end

-- Let pending vim.schedule() callbacks run (works under nvim -l).
function H.settle()
  vim.wait(300, function()
    return false
  end, 10)
end

-- Wipe to a single empty unmodified placeholder buffer and zero counters.
function H.clean()
  pcall(vim.cmd, "%bd!")
  vim.cmd("enew")
  H.settle()
  H.opens = 0
end

-- New current buffer with content => counts as an editing buffer.
function H.editing(text)
  vim.cmd("enew")
  local b = vim.api.nvim_get_current_buf()
  vim.api.nvim_buf_set_lines(b, 0, -1, false, { text or "editing" })
  vim.bo[b].modified = true
  return b
end

function H.finish()
  print(string.format("RESULT pass=%d fail=%d", H.pass, H.fail))
  if H.fail > 0 then
    vim.cmd("cquit 1")
  end
end

return H
