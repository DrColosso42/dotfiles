return {
  {
    "nvim-treesitter/nvim-treesitter",
    build = ":TSUpdate",
    event = { "BufReadPost", "BufNewFile" },
    opts = {
      ensure_installed = {
        "python", "lua", "bash", "json", "yaml", "markdown",
        "c", "cpp", "rust", "go", "javascript", "typescript", "tsx",
        "html", "css", "sql", "dockerfile", "toml", "vim", "vimdoc",
        "ruby", "php", "java", "kotlin", "swift", "zig",
        "make", "cmake", "proto", "graphql", "regex",
      },
      highlight = { enable = true },
    },
  },
}
