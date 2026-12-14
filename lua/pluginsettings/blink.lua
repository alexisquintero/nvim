return {
  'saghen/blink.cmp',
  version = '*',
  opts = {
    keymap = { preset = 'default' },
    completion = {
      accept = { auto_brackets = { enabled = false } },
    },
    sources = {
      default = { 'lazydev', 'lsp', 'path', 'buffer' },
      per_filetype = {
        sql = { 'dadbod', 'buffer' },
        mysql = { 'dadbod', 'buffer' },
        plsql = { 'dadbod', 'buffer' },
        db = { 'dadbod', 'buffer' },
        duckdb = { 'dadbod', 'buffer' },
        ddb = { 'dadbod', 'buffer' },
      },
      providers = {
        lazydev = {
          name = 'LazyDev',
          module = 'lazydev.integrations.blink',
          score_offset = 100,
        },
        dadbod = {
          name = 'Dadbod',
          module = 'vim_dadbod_completion.blink',
        },
      },
    },
  },
}
