-- autocmds.lua: 自動コマンド
-- LSP の autocmd は lsp.lua に書く。ここにはエディタ動作に関するものを書く。

local autocmd = vim.api.nvim_create_autocmd
local augroup = vim.api.nvim_create_augroup

-- ── 汎用 ──────────────────────────────────────────────────────────────────

-- ヤンク時に一時的にハイライトする
autocmd("TextYankPost", {
  group    = augroup("highlight_yank", { clear = true }),
  callback = function()
    vim.highlight.on_yank({ higroup = "IncSearch", timeout = 150 })
  end,
})

-- ファイルが外部で変更されたら自動でリロード
autocmd({ "FocusGained", "BufEnter", "CursorHold", "CursorHoldI" }, {
  group    = augroup("auto_read", { clear = true }),
  callback = function()
    if vim.fn.mode() ~= "c" then
      vim.cmd("checktime")
    end
  end,
})

-- ウィンドウサイズ変更時にスプリットを均等にする
autocmd("VimResized", {
  group    = augroup("resize_splits", { clear = true }),
  callback = function()
    local current_tab = vim.fn.tabpagenr()
    vim.cmd("tabdo wincmd =")
    vim.cmd("tabnext " .. current_tab)
  end,
})

-- ファイルを再オープンしたとき最後のカーソル位置に戻る
autocmd("BufReadPost", {
  group    = augroup("restore_cursor", { clear = true }),
  callback = function()
    local mark   = vim.api.nvim_buf_get_mark(0, '"')
    local lcount = vim.api.nvim_buf_line_count(0)
    if mark[1] > 0 and mark[1] <= lcount then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

-- q だけで閉じられるウィンドウ種別
autocmd("FileType", {
  group   = augroup("close_with_q", { clear = true }),
  pattern = { "help", "man", "qf", "lspinfo", "checkhealth", "startuptime" },
  callback = function()
    vim.keymap.set("n", "q", ":close<CR>", { buffer = true, desc = "Close window" })
  end,
})

-- ── 末尾の空白を除去 ─────────────────────────────────────────────────────────
-- Go と TypeScript はフォーマッター (gopls / tsserver) に任せるため対象外。
-- それ以外のファイルでは保存時に除去する。

autocmd("BufWritePre", {
  group   = augroup("trim_whitespace", { clear = true }),
  pattern = { "*.lua", "*.yaml", "*.yml", "*.sh", "*.md", "*.toml" },
  callback = function()
    local cursor = vim.api.nvim_win_get_cursor(0)
    vim.cmd([[%s/\s\+$//e]])
    -- カーソル位置を元に戻す (行が減っていた場合のクランプ)
    local lcount = vim.api.nvim_buf_line_count(0)
    cursor[1] = math.min(cursor[1], lcount)
    vim.api.nvim_win_set_cursor(0, cursor)
  end,
})

-- ── Go 固有 ───────────────────────────────────────────────────────────────

-- Go はタブインデント (gofmt スタイル)
autocmd("FileType", {
  group   = augroup("go_indent", { clear = true }),
  pattern = "go",
  callback = function()
    vim.opt_local.expandtab  = false
    vim.opt_local.tabstop    = 4
    vim.opt_local.shiftwidth = 4
  end,
})

-- 保存時に LSP フォーマット (gofmt / gofumpt)
autocmd("BufWritePre", {
  group   = augroup("go_format_on_save", { clear = true }),
  pattern = "*.go",
  callback = function()
    -- LSP が起動していなければスキップ
    if #vim.lsp.get_clients({ bufnr = 0 }) == 0 then return end
    vim.lsp.buf.format({ timeout_ms = 3000 })
  end,
})

-- 保存時に goimports (import の整理を code action で実行)
autocmd("BufWritePre", {
  group   = augroup("go_imports_on_save", { clear = true }),
  pattern = "*.go",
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

-- ── TypeScript / JavaScript 固有 ─────────────────────────────────────────────

-- 2 スペースインデント
autocmd("FileType", {
  group   = augroup("ts_indent", { clear = true }),
  pattern = { "typescript", "typescriptreact", "javascript", "javascriptreact" },
  callback = function()
    vim.opt_local.tabstop     = 2
    vim.opt_local.shiftwidth  = 2
    vim.opt_local.softtabstop = 2
    vim.opt_local.expandtab   = true
  end,
})

-- JSON も 2 スペース
autocmd("FileType", {
  group   = augroup("json_indent", { clear = true }),
  pattern = { "json", "jsonc" },
  callback = function()
    vim.opt_local.tabstop     = 2
    vim.opt_local.shiftwidth  = 2
    vim.opt_local.softtabstop = 2
    vim.opt_local.expandtab   = true
  end,
})
