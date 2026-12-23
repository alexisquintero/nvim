vim.g.mapleader = ' '

local map = vim.keymap.set

map('n', '<C-h>', '<C-w>h')
map('n', '<C-j>', '<C-w>j')
map('n', '<C-k>', '<C-w>k')
local mc_ns = vim.api.nvim_create_namespace('nvim.multicursor')
map('n', '<C-l>', function()
  if #vim.api.nvim_buf_get_extmarks(0, mc_ns, 0, -1, { limit = 1 }) > 0 then
    vim.api.nvim_buf_clear_namespace(0, mc_ns, 0, -1)
  else
    vim.cmd.wincmd('l')
  end
end)
map('n', '<C-w><C-]>', '<cmd>horizontal wincmd ]<CR>')
map('n', '<C-w>]', '<cmd>vertical wincmd ]<CR>')
map('n', '[oq', '<cmd>copen<CR>')
map('n', ']oq', '<cmd>cclose<CR>')
map('n', 'yow', '<cmd>set wrap!<CR>')

map('n', '<leader>il', function()
  vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled())
end, { desc = 'toggle inlay hints' })

-- Diagnostic
map('n', '<leader>dl', vim.diagnostic.setloclist, { desc = 'buffer diagnostics to loclist' })
map('n', '<leader>da', vim.diagnostic.setqflist, { desc = 'workspace diagnostics to qflist' })
map('n', '<leader>de', function()
  vim.diagnostic.setqflist({ severity = vim.diagnostic.severity.ERROR })
end, { desc = 'workspace errors to qflist' })
map('n', '<leader>dw', function()
  vim.diagnostic.setqflist({ severity = vim.diagnostic.severity.WARN })
end, { desc = 'workspace warnings to qflist' })

map('t', { '<Esc><Esc>', '<C-[><C-[>' }, '<C-\\><C-n>')

-- Path "text objects": yip/yap (relative), yiP/yaP (absolute), a = with line/range
-- NOTE: ideally this would use a native yank so that visual mode exit and TextYankPost
-- are handled automatically, but that's only possible when yanking actual buffer text.
-- TextYankPost is NOT triggered by these mappings.
local function yank_path(absolute, with_line)
  local path = vim.api.nvim_buf_get_name(0)
  if path == '' then return end
  path = absolute and path or vim.fn.fnamemodify(path, ':.')
  if with_line then
    local s, e = vim.fn.line('v'), vim.fn.line('.')
    if s > e then s, e = e, s end
    path = s == e and path .. ':L' .. e or path .. ':L' .. s .. '-L' .. e
  end
  vim.fn.setreg('+', path)
  vim.fn.setreg('"', path)
  vim.api.nvim_feedkeys(vim.keycode('<Esc>'), 'n', false)
end

map({ 'n', 'x' }, '<M-g>ip', function() yank_path(false, false) end, { desc = 'yank relative path' })
map({ 'n', 'x' }, '<M-g>ap', function() yank_path(false, true) end, { desc = 'yank relative path:line(s)' })
map({ 'n', 'x' }, '<M-g>iP', function() yank_path(true, false) end, { desc = 'yank absolute path' })
map({ 'n', 'x' }, '<M-g>aP', function() yank_path(true, true) end, { desc = 'yank absolute path:line(s)' })

vim.api.nvim_create_autocmd('LspAttach', {
  callback = function(args)
    local opts = { buffer = args.buf }
    local tb = require('telescope.builtin')

    map('n', 'gD', vim.lsp.buf.declaration, opts)
    map('n', 'gri', tb.lsp_implementations, opts)
    map('n', 'grr', tb.lsp_references, opts)
    map('n', '<leader>wa', vim.lsp.buf.add_workspace_folder, opts)
    map('n', '<leader>wr', vim.lsp.buf.remove_workspace_folder, opts)
    map('n', '<leader>wl', function() vim.print(vim.lsp.buf.list_workspace_folders()) end, opts)
    map('n', '<leader>D', vim.lsp.buf.type_definition, opts)
    map('n', '<leader>cl', vim.lsp.codelens.run, opts)
    map('n', '<leader>bf', vim.lsp.buf.format, opts)
    map('n', '<leader>fws', tb.lsp_dynamic_workspace_symbols, opts)
  end,
})
