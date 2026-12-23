return {
  'neovim/nvim-lspconfig',
  config = function()
    local servers = { "clojure_lsp", "nixd", "terraformls", "pyright", "bashls", "cmake", "dockerls", "ts_ls", "lua_ls" }
    vim.lsp.enable(servers)
  end
}
