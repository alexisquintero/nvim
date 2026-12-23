vim.o.cmdheight = 0
vim.o.colorcolumn = '120'
vim.o.expandtab = true
vim.o.ignorecase = true
vim.o.laststatus = 0
vim.o.listchars = { tab = '>-', trail = '·' }
vim.o.list = true
vim.o.showmode = false
vim.o.scrolloff = 3
vim.o.shiftwidth = 2
vim.o.sidescrolloff = 3
vim.o.smartcase = true
vim.o.softtabstop = 2
vim.o.splitbelow = true
vim.o.splitright = true
vim.o.wildmode = 'list:longest,full'
vim.o.winborder = "rounded"

require('vim._core.ui2').enable({ msg = { targets = 'msg' } })
require('ruler')

vim.diagnostic.config(
  {
    virtual_text = true,
    signs = false,
  }
)

-- disable semantic highlighting for the time being
vim.lsp.semantic_tokens.enable(false)

vim.api.nvim_create_autocmd('LspProgress', {
  callback = function(ev)
    local value = ev.data.params.value
    vim.api.nvim_echo({ { value.message or 'done' } }, false, {
      id = 'lsp.' .. ev.data.client_id .. '.' .. ev.data.params.token,
      kind = 'progress',
      source = 'vim.lsp',
      title = value.title,
      status = value.kind ~= 'end' and 'running' or 'success',
      percent = value.percentage,
    })
  end,
})

vim.o.rulerformat = "%=" .. "%(%{%v:lua.vim.diagnostic.status()%} %)" .. "%( %l,%c%V%) %P"
--           Right align .. DiagnosticStatus                          .. Default rulerformat
