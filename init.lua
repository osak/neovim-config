-- init.lua: エントリーポイント
--
-- ファイル構成:
--   lua/options.lua          … vim.opt 系の設定
--   lua/keymaps.lua          … キーマップ (mapleader の定義も含む)
--   lua/plugins.lua          … lazy.nvim + nvim-lspconfig + nvim-treesitter
--   lua/lsp.lua              … LSP サーバーの設定 (lspconfig 使用)
--   lua/autocmds.lua         … 汎用の自動コマンド (filetype 非依存)
--   lua/statusline.lua       … シンプルなステータスライン
--   after/ftplugin/<ft>.lua  … filetype 固有の設定 (インデント・保存時フォーマット等)
--
-- 必要な外部ツール:
--   Go:         go install golang.org/x/tools/gopls@latest
--   TypeScript: npm install -g typescript-language-server typescript

-- mapleader は lazy.nvim より前に設定する必要がある
vim.g.mapleader      = " "
vim.g.maplocalleader = " "

require("options")
require("keymaps")
require("plugins")   -- lazy.nvim の初期化 (treesitter 含む)
require("lsp")       -- LSP サーバーの設定 (lspconfig)
require("autocmds")  -- その他の autocmd
require("statusline")
