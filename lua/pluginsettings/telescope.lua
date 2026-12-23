return {
  'nvim-telescope/telescope.nvim',
  dependencies = {
    'nvim-lua/plenary.nvim',
    'nvim-telescope/telescope-ui-select.nvim',
    { 'nvim-telescope/telescope-fzf-native.nvim', build = 'make' },
  },
  config = function()
    local opts = {
      defaults = {
        mappings = {
          i = {
            ["<C-m>"] = require("telescope.actions").select_default,
            ["<c-space>"] = function(prompt_bufnr)
              require("telescope.actions.generate").refine(prompt_bufnr, {
                prompt_to_prefix = true,
                sorter = false,
              })
            end,
          },
        },
        layout_strategy = 'vertical',
        layout_config = {
          vertical = {
            width = 0.95,
            height = 0.95,
            mirror = true,
            prompt_position = 'top',
            preview_height = 0.7,
          }
        },
      },
      pickers = {
        lsp_references = {
          fname_width = 300,
          trim_text = true,
        },
      },
    }
    require("telescope").setup(opts)
    require('telescope').load_extension('fzf')
    require("telescope").load_extension("ui-select")

    local tb = require('telescope.builtin')
    vim.keymap.set('n', '<leader>ff', tb.find_files)
    vim.keymap.set('n', '<leader>fg', '<cmd>Telescope grep_string search=<CR>')
    vim.keymap.set('n', '<leader>fG', tb.live_grep)
    vim.keymap.set('n', '<leader>fb', tb.buffers)
    vim.keymap.set('n', '<leader>fr', '<cmd>Telescope resume<CR>')
  end
}
