-- autocmds.lua: 汎用の自動コマンド
--
-- filetype 固有の設定は after/ftplugin/<filetype>.lua に書く。
-- ここにはファイルタイプに依存しないエディタ動作のみを書く。

local autocmd = vim.api.nvim_create_autocmd
local augroup = vim.api.nvim_create_augroup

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

-- 末尾の空白を保存時に除去
-- Go / TS / JS / JSON はフォーマッターに任せるため対象外。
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
