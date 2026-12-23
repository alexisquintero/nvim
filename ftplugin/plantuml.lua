vim.bo.makeprg = 'plantuml %'

if vim.fn.executable('plantuml') == 0 then
  vim.notify('plantuml not in PATH', vim.log.levels.WARN)
  return
end

local group = vim.api.nvim_create_augroup('plantuml_build', { clear = false })
vim.api.nvim_clear_autocmds({ group = group, buf = 0 })

local task
vim.api.nvim_create_autocmd('BufWritePost', {
  group = group,
  buf = 0,
  callback = function()
    if task then task:close() end
    local cmd = { 'plantuml', vim.api.nvim_buf_get_name(0) }
    vim.notify('plantuml: building...', vim.log.levels.INFO)
    task = vim.async.run(function()
      local res = vim.async.await(3, vim.system, cmd, { text = true })
      vim.async.await(vim.schedule)
      if res.code == 0 then
        vim.notify('plantuml: done', vim.log.levels.INFO)
      else
        vim.notify('plantuml: error\n' .. (res.stderr or ''), vim.log.levels.ERROR)
      end
    end)
  end,
})
