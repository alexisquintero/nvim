local ns = vim.api.nvim_create_namespace('floating_ruler')
local buf = -1
local win = -1
local pending = false

local function eval_ruler()
  local fmt = vim.o.rulerformat:gsub('%%=', '')
  local ok, res = pcall(vim.api.nvim_eval_statusline, fmt, {
    winid = vim.api.nvim_get_current_win(),
    use_tabline = false,
    highlights = true,
  })
  if not ok then return '', 1, {} end
  return res.str, math.max(1, res.width), res.highlights or {}
end

local function ruler_row()
  return vim.o.lines - vim.o.cmdheight - (vim.o.laststatus > 0 and 1 or 0)
end

local function win_cfg(width, hide)
  return {
    relative = 'editor',
    anchor = 'SE',
    row = ruler_row(),
    col = vim.o.columns,
    width = width,
    height = 1,
    style = 'minimal',
    border = 'none',
    focusable = false,
    zindex = 100,
    hide = hide,
  }
end

local function ensure_win(width, hide)
  if not vim.api.nvim_buf_is_valid(buf) then
    buf = vim.api.nvim_create_buf(false, true)
    vim.bo[buf].bufhidden = 'hide'
  end

  local curtab = vim.api.nvim_get_current_tabpage()
  if vim.api.nvim_win_is_valid(win) then
    if vim.api.nvim_win_get_tabpage(win) == curtab then
      vim.api.nvim_win_set_config(win, win_cfg(width, hide))
      return
    end
    pcall(vim.api.nvim_win_close, win, true)
  end

  win = vim.api.nvim_open_win(buf, false, win_cfg(width, hide))
  vim.wo[win].winhighlight = 'Normal:MsgArea'
  vim.wo[win].winpinned = true
end

local function apply_highlights(str, hls)
  vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)
  for i, hl in ipairs(hls) do
    if hl.group ~= 'StatusLine' and hl.group ~= 'StatusLineNC' then
      local stop = hls[i + 1] and hls[i + 1].start or #str
      if stop > hl.start then
        vim.api.nvim_buf_set_extmark(buf, ns, 0, hl.start, {
          end_col = stop,
          hl_group = hl.group,
        })
      end
    end
  end
end

local function should_hide(width)
  if vim.api.nvim_win_get_config(0).relative ~= '' then
    return true
  end
  local r = ruler_row()
  return vim.fn.screenrow() == r and vim.fn.screencol() > (vim.o.columns - width)
end

local function update()
  if pending then return end
  pending = true
  vim.schedule(function()
    pending = false
    local str, width, hls = eval_ruler()
    local hide = should_hide(width)
    ensure_win(width, hide)
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, { str })
    apply_highlights(str, hls)
  end)
end

local group = vim.api.nvim_create_augroup('floating_ruler', { clear = true })
vim.api.nvim_create_autocmd(
  {
    'CursorMoved',
    'CursorMovedI',
    'BufEnter',
    'WinEnter',
    'WinScrolled',
    'TabEnter',
    'ModeChanged',
    'DiagnosticChanged',
    'VimResized',
  },
  { group = group, callback = update }
)

update()
