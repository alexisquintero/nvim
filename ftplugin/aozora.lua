local build = require('build')

local tool = 'aozora2html'
local css_files = vim.fn.glob(vim.fn.expand('%:p:h') .. '/*.css', false, true)
local cmd = { tool, '--use-jisx0213', '--use-unicode' }
if #css_files > 0 then
  local names = vim.tbl_map(function(p) return vim.fn.fnamemodify(p, ':t') end, css_files)
  table.insert(cmd, '--css-files=' .. table.concat(names, ','))
end

vim.bo.makeprg = table.concat(cmd, ' ') .. ' % %<.html'

if build.check_tool(tool) then
  local group = vim.api.nvim_create_augroup('aozora_build', { clear = false })
  vim.api.nvim_clear_autocmds({ group = group, buffer = 0 })
  vim.api.nvim_create_autocmd('BufWritePost', {
    group = group,
    buffer = 0,
    callback = function()
      local input = vim.fn.expand('%:p')
      local output = vim.fn.expand('%:p:r') .. '.html'
      vim.notify(tool .. ': building...', vim.log.levels.INFO)
      vim.system(vim.list_extend(vim.list_slice(cmd), { input, output }), { text = true }, build.notify_result(tool))
    end,
  })
end
