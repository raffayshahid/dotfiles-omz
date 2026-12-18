local map = vim.keymap.set
map("n", "<F13>", vim.lsp.buf.definition, { desc = "Go to definition" })
map("n", "<leader>gH", "<cmd>Gitsigns preview_hunk<cr>", { desc = "Preview Git hunk" })
