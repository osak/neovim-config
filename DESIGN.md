# Neovim 設定の設計思想

このドキュメントは、設定を変更・拡張する際のガイドラインです。
「なぜこう書いてあるのか」が分かれば、変更の影響範囲も判断しやすくなります。

---

## 基本方針

### プラグインは最小限に

外部プラグインは **2つだけ** に絞っています。

| プラグイン | 目的 | 代替手段がない理由 |
|---|---|---|
| `nvim-lspconfig` | LSP サーバーの設定コレクション | 各サーバーの起動コマンド・root_dir 検出を自分で書くと数百行になる |
| `nvim-treesitter` | 構文ハイライト・インデント | 組み込みの regex ハイライトより正確で、多言語対応が容易 |

それ以外の機能は **Neovim の組み込みで賄います**。

| 機能 | 使っているもの |
|---|---|
| LSP クライアント | `vim.lsp`（Neovim 組み込み） |
| 補完 | `vim.lsp.completion`（Neovim 0.10+） |
| 診断表示 | `vim.diagnostic`（Neovim 組み込み） |
| ファイラー | `netrw`（Neovim 組み込み） |
| Fuzzy Finder | `:find` + `wildmenu` |
| ステータスライン | `statusline.lua`（手書き） |
| Git 情報 | `.git/HEAD` を直接読む（外部コマンド不要） |

**「あると便利そう」という理由ではプラグインを追加しない。** 組み込みで代替できるなら組み込みを使う。

### 1つの設定は必ず1箇所に

同じ設定を複数のファイルに書かない。「A を変えたのに B のほうが生き残っていた」というバグを防ぐため。

```
# NG: init.lua と keymaps.lua の両方に mapleader を書く
# OK: init.lua にだけ書き、keymaps.lua は「init.lua で設定済み」とコメントする
```

### SSH 環境を第一に考える

- スワップファイル・バックアップファイルを作らない（ネットワーク越しのファイルシステムでのノイズを避ける）
- Git ブランチは `.git/HEAD` を直接読む（`git` コマンドの起動コストを避ける）
- `termguicolors = true`（SSH ターミナルでも 24bit カラーはほぼサポートされている）
- プラグインの初回インストール以降はネットワーク接続不要

---

## ファイル構成と責任範囲

```
~/.config/nvim/
├── init.lua                  ← エントリーポイント。require の順序だけを管理する
├── lua/
│   ├── options.lua           ← vim.opt の設定のみ
│   ├── keymaps.lua           ← LSP 非依存の汎用キーマップのみ
│   ├── plugins.lua           ← lazy.nvim の初期化とプラグイン定義
│   ├── lsp.lua               ← LSP サーバーの設定（lspconfig 使用）
│   ├── autocmds.lua          ← filetype 非依存の汎用 autocmd のみ
│   └── statusline.lua        ← ステータスライン
└── after/ftplugin/
    ├── go.lua                ← Go 固有の設定
    ├── typescript.lua        ← TypeScript 固有の設定
    └── ...                   ← 言語を追加するときはここにファイルを追加する
```

### init.lua

`require` の呼び出し順序の管理だけが役割です。設定の中身はここに書きません。

`mapleader` だけは例外で、`lazy.nvim` より前に設定する必要があるためここに置いています（`lazy.nvim` がキーマップを登録する際に参照するため）。

### lua/options.lua

`vim.opt.*` の設定のみを書きます。関数・autocmd・キーマップはここに書きません。
デフォルト値であっても、意図を示すために明示的に書いています。

### lua/keymaps.lua

LSP に依存しない汎用キーマップを書きます。
LSP 固有のキーマップ（`gd`、`K` 等）は `lsp.lua` の `on_attach` に書きます。
理由: LSP が起動していないバッファではキーマップが意味をなさないため、アタッチ時にのみ登録する。

### lua/lsp.lua

`lspconfig.<server>.setup({...})` の呼び出しのみを書きます。

- `on_attach`（キーマップ・補完の有効化）はすべてのサーバーで共通の関数を使う
- インデント設定・保存時フォーマットはここに書かない（`after/ftplugin/` に書く）
- サーバーが存在しない場合の `if vim.fn.executable(...) == 1` チェックは、インストールしていない環境でエラーを出さないため

### lua/autocmds.lua

**filetype に依存しない** autocmd のみを書きます。

現在ここにあるもの:
- ヤンク時ハイライト
- 外部変更の自動リロード
- ウィンドウリサイズ時の均等化
- カーソル位置の復元
- `q` で閉じられるヘルプ・quickfix 等のウィンドウ
- 末尾空白の除去（フォーマッターがない言語のみ）

filetype 固有の設定をここに追加しない。`after/ftplugin/` に書く。

### after/ftplugin/\<filetype\>.lua

**言語を追加・変更するときはここを触ります。**

`after/` プレフィックスにより、Neovim の組み込み ftplugin（`$VIMRUNTIME/ftplugin/go.vim` 等）の後に実行されるため、設定が確実に上書きされます。`FileType` autocmd や `augroup` は不要です。

ファイルを置くだけで Neovim が自動的に読み込みます。

`BufWritePre` 等の autocmd をここに書く場合は `buffer = 0` を指定してバッファローカルにします。グローバルで登録すると、ファイルを開くたびに autocmd が増殖します。

```lua
-- NG: グローバルに登録してしまう
vim.api.nvim_create_autocmd("BufWritePre", {
  pattern = "*.go",
  callback = function() ... end,
})

-- OK: このバッファにだけ登録する
vim.api.nvim_create_autocmd("BufWritePre", {
  buffer = 0,
  callback = function() ... end,
})
```

---

## 新しい言語を追加するとき

基本的に **2ファイルを追加または変更するだけ** です。既存のファイルを変更する必要は最小限に抑えます。

### 1. LSP サーバーを追加する（`lua/lsp.lua`）

```lua
-- 既存の lspconfig.gopls.setup({...}) の下に追加する例
lspconfig.rust_analyzer.setup({
  on_attach = on_attach,  -- 既存の on_attach をそのまま使う
  settings = {
    ["rust-analyzer"] = {
      -- サーバー固有の設定
    },
  },
})
```

`on_attach` はすべての言語で共通なので、キーマップを追加する必要はありません。

### 2. filetype 固有の設定を追加する（`after/ftplugin/<filetype>.lua`）

```lua
-- after/ftplugin/rust.lua を新規作成する
vim.opt_local.tabstop    = 4
vim.opt_local.shiftwidth = 4
vim.opt_local.expandtab  = true

-- 保存時フォーマットが必要な場合
vim.api.nvim_create_autocmd("BufWritePre", {
  buffer = 0,
  callback = function()
    if #vim.lsp.get_clients({ bufnr = 0 }) == 0 then return end
    vim.lsp.buf.format({ timeout_ms = 3000 })
  end,
})
```

### 3. treesitter のパーサを追加する（`lua/plugins.lua`）

`ensure_installed` のリストに言語名を追加します。

```lua
ensure_installed = {
  "go", "typescript", ...,
  "rust",  -- 追加
},
```

---

## やってはいけないこと

- **同じ設定を複数箇所に書く**（例: `mapleader` を `init.lua` と `keymaps.lua` の両方に書く）
- **filetype 固有の設定を `autocmds.lua` に追加する**（`after/ftplugin/` に書く）
- **LSP のキーマップを `keymaps.lua` に書く**（`lsp.lua` の `on_attach` に書く）
- **`after/ftplugin/` でグローバルな autocmd を登録する**（`buffer = 0` を付ける）
- **「便利そう」というだけでプラグインを追加する**（組み込みで代替できないか先に検討する）
