--- lastbuf-dashboard.nvim
---
--- Open the Snacks dashboard when the last editing buffer is deleted.
---
--- 1:1 behavioural port (restructured as a standalone lazy.nvim plugin) of
--- the 'dashboard on last buffer delete' autocmd block from
--- ~/.config/nvim/lua/config/autocmds.lua lines 105-end
--- (sha256 cc9b695a8cd5b2d0f193de1df8e527c9d47895c48a72ffd26f06210e4ec0c7a9).
---
--- Deliberate behaviour change vs the source block (documented in
--- doc/lastbuf-dashboard.txt and README.md): the exiting flag is reset on a
--- later BufEnter/CmdlineLeave (guarded by v:exiting so it cannot fire
--- mid-shutdown), because in the source block it was never reset and an
--- aborted :qa suppressed the dashboard for the rest of the session.
---
--- Global flags (vim.g.dashboard_exiting / vim.g.dashboard_check_pending)
--- moved to module-local state; vim.g.SessionLoad is still honoured as an
--- external flag. No plugin/ autoload file: setup() is the only entry
--- point (lazy.nvim `opts = {}` calls it).

local M = {}

local state = {
  enabled = false,
  exiting = false,
  check_pending = false,
  opts = nil,
  group = nil,
}

local defaults = {
  enabled = true,
  --- Called (via pcall) when the dashboard should open.
  open = function()
    require("snacks").dashboard()
  end,
  --- Extra buftypes that never count as editing buffers. The source
  --- block's built-in rule (any non-empty 'buftype' is special) always
  --- applies and is not configurable; these lists only ADD exclusions.
  ignore_buftypes = {},
  --- Filetypes that never count as editing buffers (source default: none).
  ignore_filetypes = {},
}

--- True when `buf` counts as an editing buffer (source rules, plus the
--- optional ignore_* lists from opts).
local function is_editing_buffer(buf)
  local bo = vim.bo[buf]
  if bo.buftype ~= "" then
    return false
  end
  local opts = state.opts or defaults
  for _, bt in ipairs(opts.ignore_buftypes or {}) do
    if bo.buftype == bt then
      return false
    end
  end
  for _, ft in ipairs(opts.ignore_filetypes or {}) do
    if bo.filetype == ft then
      return false
    end
  end
  if bo.modified then
    return true
  end
  -- An empty, unmodified placeholder ([No Name], one empty line) does not
  -- count; a placeholder with content or a real name does.
  local name = vim.api.nvim_buf_get_name(buf)
  if name == "" or name:match("^%[No Name%]$") then
    local lines = vim.api.nvim_buf_get_lines(buf, 0, 2, false)
    return #lines > 1 or lines[1] ~= ""
  end
  return true
end

--- Open the dashboard when `deleted_buf` was the last editing buffer.
--- Returns true when the dashboard was opened. Exported for tests.
function M.maybe_open_dashboard(deleted_buf)
  if state.exiting then
    return false
  end
  if vim.v.exiting ~= vim.NIL and vim.v.exiting ~= 0 then
    return false
  end
  if vim.g.SessionLoad then
    return false
  end
  -- Do not open while a floating window is focused.
  local okcfg, cfg = pcall(vim.api.nvim_win_get_config, 0)
  if okcfg and cfg.relative and cfg.relative ~= "" then
    return false
  end
  -- Do not reopen when a snacks dashboard window is already shown.
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    local buf = vim.api.nvim_win_get_buf(win)
    if vim.bo[buf].filetype == "snacks_dashboard" then
      return false
    end
  end
  -- Count remaining listed editing buffers (excluding the deleted one).
  local remaining = 0
  for _, info in ipairs(vim.fn.getbufinfo({ buflisted = 1 })) do
    if info.bufnr ~= deleted_buf and is_editing_buffer(info.bufnr) then
      remaining = remaining + 1
    end
  end
  if remaining > 0 then
    return false
  end
  -- pcall the open; do nothing silently if it fails.
  local ok = pcall(state.opts.open)
  return ok
end

--- Enable the plugin (idempotent: clears/recreates the augroup).
function M.setup(opts)
  state.opts = vim.tbl_deep_extend("force", {}, defaults, opts or {})
  state.enabled = state.opts.enabled ~= false
  state.exiting = false
  state.check_pending = false

  if state.group then
    pcall(vim.api.nvim_del_augroup_by_id, state.group)
    state.group = nil
  end
  local group = vim.api.nvim_create_augroup("lastbuf_dashboard", { clear = true })
  state.group = group

  if not state.enabled then
    return
  end

  vim.api.nvim_create_autocmd({ "ExitPre", "VimLeavePre" }, {
    group = group,
    desc = "lastbuf-dashboard: mark shutdown",
    callback = function()
      state.exiting = true
    end,
  })

  -- Deliberate behaviour change vs the source block: recover from an
  -- aborted :qa (the exiting flag was set but the exit never completed).
  -- During a real exit v:exiting is non-zero, so this cannot clear the
  -- flag mid-shutdown.
  vim.api.nvim_create_autocmd({ "BufEnter", "CmdlineLeave" }, {
    group = group,
    desc = "lastbuf-dashboard: reset exiting flag after aborted :qa",
    callback = function()
      if vim.v.exiting ~= vim.NIL and vim.v.exiting ~= 0 then
        return
      end
      state.exiting = false
    end,
  })

  vim.api.nvim_create_autocmd("BufDelete", {
    group = group,
    desc = "lastbuf-dashboard: open dashboard when last editing buffer goes",
    callback = function(ev)
      -- Deletion of a special buffer (help, terminal, quickfix, nofile,
      -- prompt, acwrite e.g. oil) must not trigger.
      if vim.bo[ev.buf].buftype ~= "" then
        return
      end
      -- Capture window context NOW: if the deletion happens from a floating
      -- window, that window is gone by the time the deferred check runs, so
      -- re-checking win 0 later would miss the floating context.
      local okw, wcfg = pcall(vim.api.nvim_win_get_config, 0)
      if okw and wcfg.relative and wcfg.relative ~= "" then
        return
      end
      -- Debounce: coalesce a burst of deletions (:%bd) into one check.
      if state.check_pending then
        return
      end
      state.check_pending = true
      -- Wait for Neovim to finish the deletion before checking.
      vim.schedule(function()
        state.check_pending = false
        M.maybe_open_dashboard(ev.buf)
      end)
    end,
  })
end

--- Remove all autocmds; stops triggering. Re-enable with setup().
function M.disable()
  state.enabled = false
  if state.group then
    pcall(vim.api.nvim_del_augroup_by_id, state.group)
    state.group = nil
  end
end

return M
