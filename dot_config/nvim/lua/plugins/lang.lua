return {
  -- R: use the CRAN `languageserver` package installed in R itself
  -- (Mason's r-languageserver build is very slow and duplicates it)
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        r_language_server = { mason = false },
      },
    },
  },
}
