-- Default keymaps (prefix <leader>o):
--   <leader>og  toggle opencode window (open/close)
--   <leader>oy  add visual selection to context (visual mode)
--   <leader>oi  open input window (current session)
--   <leader>oo  open output window
--   <leader>o/  quick chat with selection/current line
--   <C-c>       cancel a running request (in opencode window)
local function hsl_to_hex(h, s, l)
  local c = (1 - math.abs(2 * l - 1)) * s
  local x = c * (1 - math.abs((h / 60) % 2 - 1))
  local m = l - c / 2
  local r, g, b
  if h < 60 then r, g, b = c, x, 0
  elseif h < 120 then r, g, b = x, c, 0
  elseif h < 180 then r, g, b = 0, c, x
  elseif h < 240 then r, g, b = 0, x, c
  elseif h < 300 then r, g, b = x, 0, c
  else r, g, b = c, 0, x
  end
  return string.format("#%02X%02X%02X", math.floor((r + m) * 255 + 0.5), math.floor((g + m) * 255 + 0.5), math.floor((b + m) * 255 + 0.5))
end

local function session_color(id)
  local h = 2166136261
  for i = 1, #id do
    h = (h * 31 + id:byte(i)) % 2147483647
  end
  -- Skip green hues (85..155 deg) so BUILD contrasts with USER green
  local hue = (155 + (h % 290)) % 360
  return hsl_to_hex(hue, 0.75, 0.68)
end

local function review_session_id(cwd)
  local path = cwd .. "/.review/state.json"
  if vim.fn.filereadable(path) ~= 1 then return nil end
  local ok, data = pcall(vim.json.decode, table.concat(vim.fn.readfile(path), "\n"))
  if ok and type(data) == "table" and type(data.session) == "string" and data.session ~= "" then
    return data.session
  end
  return nil
end

return {
  "sudo-tee/opencode.nvim",
  cond = function() return require("has_executable")("opencode") end,
  keys = {
    { "<leader>oo" },
    { "<leader>oy", mode = "v" },
  },
  config = function()
    require("opencode").setup({
      preferred_picker = "telescope",
      child_readonly = false,
    })

    local store = require("opencode.state.store")
    local api = require("opencode.api")

    vim.keymap.set("n", "<leader>oo", function()
      local cwd = vim.fn.getcwd()
      local sid = review_session_id(cwd)
      if sid then
        local p = api.open_session({ directory = cwd, session_id = sid })
        if p then
          p:and_then(function()
            vim.schedule(function()
              api.open_output()
            end)
          end)
        end
      else
        api.open_output()
      end
    end, { desc = "Open opencode output (or review session)" })
    local function apply_session_color(session)
      if not session or not session.id then return end
      local color = session_color(session.id)
      vim.api.nvim_set_hl(0, "OpencodeMessageRoleAssistant", { fg = color, bold = true })
      vim.api.nvim_set_hl(0, "OpencodeAgentBuild", { bg = color, fg = "#1e1e2e", bold = true })
    end

    store.subscribe("active_session", function(_, session)
      apply_session_color(session)
    end)
    vim.api.nvim_create_autocmd("ColorScheme", {
      callback = function() apply_session_color(store.get("active_session")) end,
    })
    vim.api.nvim_create_autocmd("BufWinEnter", {
      group = vim.api.nvim_create_augroup("OpencodeOutputConceal", { clear = true }),
      callback = function(args)
        if vim.bo[args.buf].filetype == "opencode_output" then
          vim.wo.conceallevel = 3
        end
      end,
    })
    apply_session_color(store.get("active_session"))
  end,
  dependencies = {
    "OXY2DEV/markview.nvim",
    "nvim-telescope/telescope.nvim",
  },
}
