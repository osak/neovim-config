-- after/ftplugin/go.lua: Go 固有の設定
--
-- Neovim が Go ファイルを開くと自動で読み込まれる。
-- FileType autocmd は不要。

-- gofmt スタイルのタブインデント
vim.opt_local.expandtab  = false
vim.opt_local.tabstop    = 4
vim.opt_local.shiftwidth = 4

-- 保存時に LSP フォーマット (gofmt / gofumpt)
-- BufWritePre を buffer ローカルで登録することで、
-- このバッファにだけ適用されるようにする。
vim.api.nvim_create_autocmd("BufWritePre", {
  buffer = 0,
  callback = function()
    if #vim.lsp.get_clients({ bufnr = 0 }) == 0 then return end
    vim.lsp.buf.format({ timeout_ms = 3000 })
  end,
})

-- 保存時に goimports (import の自動整理)
vim.api.nvim_create_autocmd("BufWritePre", {
  buffer = 0,
  callback = function()
    if #vim.lsp.get_clients({ bufnr = 0 }) == 0 then return end

    local params = vim.lsp.util.make_range_params()
    params.context = { only = { "source.organizeImports" } }

    local result = vim.lsp.buf_request_sync(0, "textDocument/codeAction", params, 3000)
    if not result then return end

    for client_id, res in pairs(result) do
      for _, action in pairs(res.result or {}) do
        if action.edit then
          local client = vim.lsp.get_client_by_id(client_id)
          local enc    = client and client.offset_encoding or "utf-16"
          vim.lsp.util.apply_workspace_edit(action.edit, enc)
        end
      end
    end
  end,
})
