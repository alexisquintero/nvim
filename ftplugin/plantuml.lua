local build = require('build')

vim.bo.makeprg = 'plantuml %'

if build.check_tool('plantuml') then
  local group = vim.api.nvim_create_augroup('plantuml_build', { clear = false })
  vim.api.nvim_clear_autocmds({ group = group, buffer = 0 })
  vim.api.nvim_create_autocmd('BufWritePost', {
    group = group,
    buffer = 0,
    callback = function()
      local cmd = vim.fn.split(vim.fn.expandcmd(vim.bo.makeprg))
      vim.notify(cmd[1] .. ': building...', vim.log.levels.INFO)
      vim.system(cmd, { text = true }, build.notify_result(cmd[1]))
    end,
  })
end
