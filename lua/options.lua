-- options.lua: Neovim の基本設定
-- vim.opt.* を全て明示的に書く。デフォルト値でも意図を示すために残す。

local opt = vim.opt

-- ── 表示 ──────────────────────────────────────────────────────────────────

opt.number         = true          -- 行番号を表示
opt.relativenumber = true          -- 相対行番号 (j/k の移動量が直感的になる)
opt.signcolumn     = "yes"         -- サイン列を常に表示 (LSP 警告でレイアウトがズレない)
opt.cursorline     = true          -- カーソル行をハイライト
opt.wrap           = false         -- 行の折り返しをしない
opt.scrolloff      = 8             -- スクロール時に上下 8 行を確保
opt.sidescrolloff  = 8             -- 横スクロール時に左右 8 列を確保
opt.colorcolumn    = "80,120"      -- 80/120 列目にガイド線
opt.termguicolors  = true          -- 24bit カラーを有効化 (SSH でも大抵サポートされている)
opt.showmode       = false         -- モードはステータスラインに表示するので非表示
opt.laststatus     = 2             -- ステータスラインを常に表示
opt.cmdheight      = 1             -- コマンドラインの高さ
opt.pumheight      = 12            -- 補完ポップアップの最大行数
opt.list           = true          -- 不可視文字を表示
opt.listchars      = { tab = "→ ", trail = "·", nbsp = "·" }

-- ── インデント ─────────────────────────────────────────────────────────────
-- Go は autocmds.lua でタブに上書きする

opt.tabstop     = 4   -- タブ文字の見た目の幅
opt.shiftwidth  = 4   -- >> / << の幅
opt.softtabstop = 4   -- Tab キーで挿入するスペース数
opt.expandtab   = true  -- タブをスペースに展開 (Go は autocmds で false に戻す)
opt.smartindent = true  -- 新しい行のインデントを自動調整
opt.autoindent  = true  -- 前の行のインデントを引き継ぐ

-- ── 検索 ──────────────────────────────────────────────────────────────────

opt.ignorecase = true   -- 検索で大文字小文字を無視
opt.smartcase  = true   -- 大文字を含む場合はケースセンシティブに切り替え
opt.hlsearch   = true   -- 検索結果をハイライト (<Esc> で消す)
opt.incsearch  = true   -- インクリメンタル検索

-- ── ファイル ───────────────────────────────────────────────────────────────

opt.swapfile    = false   -- スワップファイルを作らない (SSH 環境でのノイズを避ける)
opt.backup      = false   -- バックアップファイルを作らない
opt.undofile    = true    -- アンドゥ履歴をファイルに保存 (セッション跨ぎで使える)
opt.undodir     = vim.fn.stdpath("state") .. "/undo"
opt.fileencoding = "utf-8"

-- ── ウィンドウ分割 ──────────────────────────────────────────────────────────

opt.splitbelow = true   -- 水平分割は下に開く
opt.splitright = true   -- 垂直分割は右に開く

-- ── パフォーマンス ─────────────────────────────────────────────────────────

opt.updatetime  = 250   -- CursorHold イベントの待機時間 (ms)。LSP のホバー等に影響する
opt.timeoutlen  = 300   -- キーシーケンスのタイムアウト (ms)
opt.redrawtime  = 1500  -- 構文ハイライトの再描画タイムアウト

-- ── 補完 ──────────────────────────────────────────────────────────────────

opt.completeopt = { "menu", "menuone", "noselect" }
-- Neovim 0.10+ の built-in LSP 補完を使う場合は "popup" も追加可能

-- ── その他 ──────────────────────────────────────────────────────────────────

opt.clipboard = "unnamedplus"  -- システムクリップボードと共有 (SSH では tmux 等と連携が必要な場合あり)
opt.mouse     = "a"            -- マウスを有効化 (SSH ターミナルでも大抵使える)
opt.hidden    = true           -- 未保存バッファのまま他バッファへ切り替え可能
opt.confirm   = true           -- 未保存の変更がある場合、エラーではなく確認を表示
opt.autoread  = true           -- ファイルが外部で変更されたら自動リロード

-- ── パス設定 (built-in ファイル検索用) ───────────────────────────────────────
-- <leader>ff の :find コマンドで再帰検索できるようにする

opt.path:append("**")          -- サブディレクトリを再帰的に検索
opt.wildignore:append({        -- :find / :e で無視するパターン
  "*/node_modules/*",
  "*/.git/*",
  "*/dist/*",
  "*/build/*",
  "*/__pycache__/*",
  "*.o", "*.a", "*.so",
})
opt.wildmenu   = true    -- コマンド補完メニューを表示
opt.wildmode   = "full"  -- Tab で全候補を表示
