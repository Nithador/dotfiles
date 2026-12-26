-- Building Treesitter parsers needs the `tree-sitter` CLI, which servers (old glibc, no sudo)
-- usually lack. Only auto-install parsers where it exists (on the Mac it comes from Mason);
-- elsewhere Neovim's bundled parsers (lua, vim, markdown, c, query...) and classic syntax are used.
return {
  "nvim-treesitter/nvim-treesitter",
  opts = function(_, opts)
    local mason_ts = vim.fn.stdpath("data") .. "/mason/bin/tree-sitter"
    if vim.fn.executable("tree-sitter") == 0 and not vim.uv.fs_stat(mason_ts) then
      opts.ensure_installed = {}
    end
  end,
}
