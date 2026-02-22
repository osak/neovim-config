-- plugins.lua: プラグイン管理 (lazy.nvim)
--
-- インストールするプラグイン:
--   - nvim-lspconfig   … LSP サーバーの設定を簡潔に書くためのコレクション
--   - nvim-treesitter  … シンタックスハイライト
--
-- LSP・補完・診断・ファイラー・statusline はすべて Neovim 組み込みで賄う。
--
-- 初回起動時に自動で lazy.nvim 自体を git clone する。
-- インターネット接続が必要なのは初回のみ。

-- ── lazy.nvim のブートストラップ ─────────────────────────────────────────────

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"

if not vim.uv.fs_stat(lazypath) then
  vim.fn.system({
    "git", "clone",
    "--filter=blob:none",
    "--branch=stable",
    "https://github.com/folke/lazy.nvim.git",
    lazypath,
  })
end

vim.opt.rtp:prepend(lazypath)

-- ── プラグイン定義 ────────────────────────────────────────────────────────

require("lazy").setup({

  -- ── LSP 設定コレクション ──────────────────────────────────────────────
  -- lspconfig は各 LSP サーバーの起動コマンド・root_dir 検出・
  -- filetypes の対応をまとめて提供する。
  -- 実際の設定は lsp.lua に書く。
  -- lazy = false にして起動時にロードし、lsp.lua から即 require できるようにする。
  {
    "neovim/nvim-lspconfig",
    lazy = false,
  },

  -- ── シンタックスハイライト ────────────────────────────────────────────
  -- Neovim 組み込みの regex ベースのハイライトより正確で速い。
  -- :TSInstall <language> で追加のパーサをインストールできる。
  {
    "nvim-treesitter/nvim-treesitter",
    build = ":TSUpdate",    -- プラグイン更新時にパーサも更新する
    event = { "BufReadPost", "BufNewFile" },  -- 起動時ではなくファイルを開いたときにロード
    config = function()
      require("nvim-treesitter.configs").setup({

        -- 自動インストールするパーサの一覧
        ensure_installed = {
          -- Go
          "go", "gomod", "gowork", "gosum",
          -- TypeScript / JavaScript
          "typescript", "tsx", "javascript", "jsdoc",
          -- Web
          "html", "css",
          -- データ
          "json", "jsonc", "yaml", "toml",
          -- スクリプト
          "bash",
          -- Lua (Neovim 設定用)
          "lua", "luadoc",
          -- ドキュメント
          "markdown", "markdown_inline",
          -- その他
          "sql", "regex", "comment",
        },

        -- パーサが不足していても自動でインストールしない
        -- (SSH 環境でネットワークがない場合を考慮。必要なら true に変更)
        auto_install = false,

        -- ハイライトを有効化
        highlight = {
          enable = true,
          -- Neovim の組み込みシンタックスハイライトと共存させない
          -- (共存させると一部のファイルタイプで重複表示になることがある)
          additional_vim_regex_highlighting = false,
        },

        -- treesitter ベースのインデント
        indent = {
          enable  = true,
          -- Go は gopls のフォーマットに任せるため除外
          disable = { "go" },
        },

      })
    end,
  },

  -- ── カラースキーム (任意) ──────────────────────────────────────────────
  -- デフォルトは built-in の habamax を使う (下の colorscheme 設定を参照)。
  -- kanagawa を使いたい場合は以下のコメントを外す:
  --
  -- {
  --   "rebelot/kanagawa.nvim",
  --   priority = 1000,
  --   config = function()
  --     require("kanagawa").setup({
  --       theme = "wave",  -- "wave" / "dragon" / "lotus"
  --       compile = false,
  --     })
  --     vim.cmd.colorscheme("kanagawa")
  --   end,
  -- },

}, {
  -- ── lazy.nvim 自体の設定 ────────────────────────────────────────────────
  ui = {
    border = "rounded",
  },
  performance = {
    rtp = {
      -- 使わない組み込みプラグインを無効化して起動を速くする
      -- netrw は :Explore で使うので外してある
      disabled_plugins = {
        "gzip",
        "matchit",
        "matchparen",
        "tarPlugin",
        "tohtml",
        "tutor",
        "zipPlugin",
      },
    },
  },
})

-- ── カラースキーム ────────────────────────────────────────────────────────
-- kanagawa を使う場合はその config 内で colorscheme を設定するので、
-- ここでは built-in の habamax を fallback として設定する。

local ok = pcall(vim.cmd.colorscheme, "habamax")
if not ok then
  -- habamax は Neovim 0.9+ に同梱。それより古い場合は default にフォールバック
  vim.cmd.colorscheme("default")
end
