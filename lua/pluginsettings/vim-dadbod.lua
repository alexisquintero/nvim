return {
  'kristijanhusak/vim-dadbod-ui',
  dependencies = {
    { 'tpope/vim-dadbod', lazy = true },
    {
      'kristijanhusak/vim-dadbod-completion',
      ft = { 'sql', 'mysql', 'plsql', 'db', 'duckdb', 'ddb' },
      lazy = true,
      init = function()
        vim.api.nvim_create_autocmd('FileType', {
          pattern = { 'sql', 'mysql', 'plsql', 'db', 'duckdb', 'ddb' },
          callback = function(args)
            vim.bo[args.buf].omnifunc = 'vim_dadbod_completion#omni'
          end,
        })
      end
    },
  },
  cmd = {
    'DBUI',
    'DBUIToggle',
    'DBUIAddConnection',
    'DBUIFindBuffer',
  },
  init = function()
    -- Your DBUI configuration
    vim.g.db_ui_use_nerd_fonts = 1
  end,
}
