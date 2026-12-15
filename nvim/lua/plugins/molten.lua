return {
  {
    "benlubas/molten-nvim",
    version = "^1.0.0",
    dependencies = {
      "3rd/image.nvim",
    },
    build = ":UpdateRemotePlugins",
    init = function()
      -- Python provider - koristi venv
      vim.g.python3_host_prog = vim.fn.expand("~/.local/share/nvim/python-venv/bin/python")

      -- Molten konfiguracija
      vim.g.molten_auto_open_output = true
      vim.g.molten_image_provider = "image.nvim"
      vim.g.molten_output_win_max_height = 20
      vim.g.molten_virt_text_output = true
      vim.g.molten_wrap_output = true
    end,
    keys = {
      { "<leader>mi", "<cmd>MoltenInit<cr>", desc = "Initialize Molten" },
      { "<leader>me", "<cmd>MoltenEvaluateOperator<cr>", desc = "Molten Evaluate Operator" },
      { "<leader>ml", "<cmd>MoltenEvaluateLine<cr>", desc = "Evaluate Line" },
      { "<leader>mr", "<cmd>MoltenReevaluateCell<cr>", desc = "Re-evaluate Cell" },
      { "<leader>md", "<cmd>MoltenDelete<cr>", desc = "Delete Cell" },
      { "<leader>mo", "<cmd>MoltenShowOutput<cr>", desc = "Show Output" },
      { "<leader>mh", "<cmd>MoltenHideOutput<cr>", desc = "Hide Output" },
      { "<leader>mv", ":<C-u>MoltenEvaluateVisual<cr>", mode = "v", desc = "Evaluate Visual" },
    },
  },
  {
    "3rd/image.nvim",
    opts = {
      backend = "kitty",
      integrations = {
        markdown = { enabled = true },
      },
      max_width = 100,
      max_height = 12,
      max_height_window_percentage = math.huge,
      max_width_window_percentage = math.huge,
      window_overlap_clear_enabled = true,
    },
  },
}
