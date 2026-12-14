-- nix shell local#{mermaid-cli,plantuml,d2} node playwright-test is needed for d2, tldr it doesn't work
return {
  "3rd/diagram.nvim",
  dependencies = {
     "3rd/image.nvim",
  },
  config = function()
    require("diagram").setup({
      events = {
        render_buffer = { "InsertLeave", "BufWinEnter" },
      },
      integrations = {
        require("diagram.integrations.markdown"),
      },
      renderer_options = {
        mermaid = {
          theme = "default",
        },
        plantuml = {
          charset = "utf-8",
        },
        d2 = {
          theme_id = 0,
        },
        gnuplot = {
          theme = "dark",
          size = "800,600",
        },
      },
    })
  end
}
