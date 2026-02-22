-- lsp.lua: LSP 設定 (nvim-lspconfig 不使用・built-in クライアントを直接使用)
--
-- Neovim >= 0.10 が必要。
--
-- 事前にインストールが必要な LSP サーバー:
--
--   Go:
--     go install golang.org/x/tools/gopls@latest
--
--   TypeScript / JavaScript:
--     npm install -g typescript-language-server typescript
--
--   JSON (任意):
--     npm install -g vscode-langservers-extracted
--
-- 各言語の設定は FileType autocmd 内で vim.lsp.start() を呼ぶ形にする。
-- lspconfig を使わない分、設定が冗長になるが、コピペ改変しやすくなる。

-- ── 診断表示の設定 ───────────────────────────────────────────────────────────

vim.diagnostic.config({
  virtual_text = {
    prefix  = "●",
    source  = "if_many",   -- 複数のソースがある場合のみソース名を表示
  },
  signs           = true,
  underline       = true,
  update_in_insert = false,  -- インサートモード中は診断を更新しない
  severity_sort   = true,    -- エラー > 警告 > 情報 > ヒントの順で表示
  float = {
    border = "rounded",
    source = "always",     -- 常にソース名を表示
    header = "",
    prefix = "",
  },
})

-- サイン列のアイコン
vim.fn.sign_define("DiagnosticSignError", { text = " ", texthl = "DiagnosticSignError" })
vim.fn.sign_define("DiagnosticSignWarn",  { text = " ", texthl = "DiagnosticSignWarn"  })
vim.fn.sign_define("DiagnosticSignInfo",  { text = " ", texthl = "DiagnosticSignInfo"  })
vim.fn.sign_define("DiagnosticSignHint",  { text = " ", texthl = "DiagnosticSignHint"  })

-- ── LSP アタッチ時の共通処理 ─────────────────────────────────────────────────
-- すべての言語サーバーで共通して設定するキーマップと機能をここに書く。

local function on_attach(client, bufnr)
  local function map(mode, lhs, rhs, desc)
    vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc })
  end

  -- ナビゲーション
  map("n", "gd",  vim.lsp.buf.definition,      "Go to definition")
  map("n", "gD",  vim.lsp.buf.declaration,      "Go to declaration")
  map("n", "gy",  vim.lsp.buf.type_definition,  "Go to type definition")
  map("n", "gi",  vim.lsp.buf.implementation,   "Go to implementation")
  map("n", "gr",  vim.lsp.buf.references,        "List references")

  -- ドキュメント
  map("n", "K",    vim.lsp.buf.hover,          "Hover documentation")
  map("n", "<C-k>", vim.lsp.buf.signature_help, "Signature help")
  map("i", "<C-k>", vim.lsp.buf.signature_help, "Signature help")

  -- リファクタリング
  map("n", "<leader>rn", vim.lsp.buf.rename,       "Rename symbol")
  map("n", "<leader>ca", vim.lsp.buf.code_action,  "Code action")
  map("v", "<leader>ca", vim.lsp.buf.code_action,  "Code action (selection)")

  -- フォーマット
  map("n", "<leader>f", function()
    vim.lsp.buf.format({ async = true, timeout_ms = 5000 })
  end, "Format file")
  map("v", "<leader>f", function()
    vim.lsp.buf.format({ async = true, timeout_ms = 5000 })
  end, "Format selection")

  -- 診断
  map("n", "[d",         vim.diagnostic.goto_prev,   "Previous diagnostic")
  map("n", "]d",         vim.diagnostic.goto_next,   "Next diagnostic")
  map("n", "<leader>dl", vim.diagnostic.open_float,  "Show diagnostic detail")
  map("n", "<leader>dq", vim.diagnostic.setloclist,  "Send diagnostics to loclist")

  -- ワークスペース
  map("n", "<leader>wa", vim.lsp.buf.add_workspace_folder,    "Add workspace folder")
  map("n", "<leader>wr", vim.lsp.buf.remove_workspace_folder, "Remove workspace folder")
  map("n", "<leader>wl", function()
    vim.notify(vim.inspect(vim.lsp.buf.list_workspace_folders()), vim.log.levels.INFO)
  end, "List workspace folders")

  -- インレイヒント (Neovim 0.10+)
  if vim.lsp.inlay_hint and client.server_capabilities.inlayHintProvider then
    vim.lsp.inlay_hint.enable(true, { bufnr = bufnr })
    map("n", "<leader>ih", function()
      vim.lsp.inlay_hint.enable(
        not vim.lsp.inlay_hint.is_enabled({ bufnr = bufnr }),
        { bufnr = bufnr }
      )
    end, "Toggle inlay hints")
  end

  -- Built-in 補完を有効化 (Neovim 0.10+)
  -- autotrigger = true で入力中に自動的に補完候補を表示する
  if vim.lsp.completion and client.server_capabilities.completionProvider then
    vim.lsp.completion.enable(true, client.id, bufnr, { autotrigger = true })
  end
end

-- ── Go (gopls) ───────────────────────────────────────────────────────────────
--
-- gopls は Go の公式 LSP サーバー。
-- gofumpt (より厳格な gofmt) を使う場合は別途インストール:
--   go install mvdan.cc/gofumpt@latest

vim.api.nvim_create_autocmd("FileType", {
  pattern  = "go",
  group    = vim.api.nvim_create_augroup("lsp_go", { clear = true }),
  callback = function()
    vim.lsp.start({
      name     = "gopls",
      cmd      = { "gopls" },
      -- go.mod または go.work を探してルートディレクトリを決める
      root_dir = vim.fs.root(0, { "go.mod", "go.work", ".git" }),
      on_attach = on_attach,
      capabilities = vim.lsp.protocol.make_client_capabilities(),
      settings = {
        gopls = {
          -- 解析
          analyses = {
            unusedparams    = true,  -- 未使用の関数パラメータを警告
            unusedvariable  = true,  -- 未使用の変数を警告
            shadow          = true,  -- 変数のシャドウを警告
            nilness         = true,  -- nil ポインタの誤用を検出
            fieldalignment  = false, -- 構造体のフィールド配置最適化提案 (うるさければ false)
          },
          staticcheck = true,    -- staticcheck による追加の解析を有効化
          gofumpt     = true,    -- gofumpt スタイルのフォーマット (要 gofumpt インストール)
          -- gofumpt = false,   -- gofumpt がない場合はこちら

          -- インレイヒント
          hints = {
            assignVariableTypes     = true,
            compositeLiteralFields  = true,
            compositeLiteralTypes   = true,
            constantValues          = true,
            functionTypeParameters  = true,
            parameterNames          = true,
            rangeVariableTypes      = true,
          },

          -- 補完
          usePlaceholders = true,   -- 関数の引数プレースホルダーを補完に含める
          completeUnimported = true, -- インポートされていないパッケージも補完候補に出す

          -- コードレンズ (任意。有効にすると run/test ボタンが表示される)
          codelenses = {
            gc_details        = false,
            generate          = true,
            regenerate_cgo    = false,
            run_govulncheck   = false,
            test              = true,
            tidy              = true,
            upgrade_dependency = true,
            vendor            = false,
          },
        },
      },
    })
  end,
})

-- ── TypeScript / JavaScript (typescript-language-server) ────────────────────
--
-- tsx / jsx も含む。tsconfig.json が見つかる場所をルートにする。

vim.api.nvim_create_autocmd("FileType", {
  pattern  = { "typescript", "typescriptreact", "javascript", "javascriptreact" },
  group    = vim.api.nvim_create_augroup("lsp_ts", { clear = true }),
  callback = function()
    vim.lsp.start({
      name     = "tsserver",
      cmd      = { "typescript-language-server", "--stdio" },
      root_dir = vim.fs.root(0, { "tsconfig.json", "jsconfig.json", "package.json", ".git" }),
      on_attach = on_attach,
      capabilities = vim.lsp.protocol.make_client_capabilities(),
      init_options = {
        preferences = {
          -- インポートのスタイル
          importModuleSpecifierPreference   = "relative",
          importModuleSpecifierEnding       = "minimal",

          -- インレイヒント
          includeInlayParameterNameHints              = "all",
          includeInlayParameterNameHintsWhenArgumentMatchesName = false,
          includeInlayFunctionParameterTypeHints      = true,
          includeInlayVariableTypeHints               = true,
          includeInlayPropertyDeclarationTypeHints    = true,
          includeInlayFunctionLikeReturnTypeHints     = true,
          includeInlayEnumMemberValueHints            = true,

          -- 補完
          includeCompletionsForModuleExports = true,
          includeCompletionsWithInsertText   = true,
        },
      },
    })
  end,
})

-- ── JSON (vscode-json-language-server) ───────────────────────────────────────
--
-- npm install -g vscode-langservers-extracted でインストール

vim.api.nvim_create_autocmd("FileType", {
  pattern  = { "json", "jsonc" },
  group    = vim.api.nvim_create_augroup("lsp_json", { clear = true }),
  callback = function()
    -- サーバーが存在しない場合はスキップ (vim.fn.executable でチェック)
    if vim.fn.executable("vscode-json-language-server") == 0 then return end

    vim.lsp.start({
      name     = "jsonls",
      cmd      = { "vscode-json-language-server", "--stdio" },
      root_dir = vim.fs.root(0, { ".git", "package.json" }) or vim.fn.getcwd(),
      on_attach = on_attach,
      capabilities = (function()
        local caps = vim.lsp.protocol.make_client_capabilities()
        -- JSON スキーマのサポートを明示的に有効化
        caps.textDocument.completion.completionItem.snippetSupport = true
        return caps
      end)(),
      settings = {
        json = {
          validate = { enable = true },
          -- schemas は https://www.schemastore.org/api/json/catalog.json から自動取得も可能
          -- ここでは手動でよく使うものだけ設定する例:
          schemas = {
            {
              fileMatch = { "package.json" },
              url       = "https://json.schemastore.org/package.json",
            },
            {
              fileMatch = { "tsconfig.json", "tsconfig.*.json" },
              url       = "https://json.schemastore.org/tsconfig.json",
            },
          },
        },
      },
    })
  end,
})

-- ── Lua (lua-language-server) ───────────────────────────────────────────────
--
-- Neovim の設定ファイルを書くための Lua LSP。
-- インストール: https://github.com/LuaLS/lua-language-server/releases
--   (バイナリを PATH に置く)

vim.api.nvim_create_autocmd("FileType", {
  pattern  = "lua",
  group    = vim.api.nvim_create_augroup("lsp_lua", { clear = true }),
  callback = function()
    if vim.fn.executable("lua-language-server") == 0 then return end

    vim.lsp.start({
      name     = "lua_ls",
      cmd      = { "lua-language-server" },
      root_dir = vim.fs.root(0, { ".luarc.json", ".git" }) or vim.fn.getcwd(),
      on_attach = on_attach,
      capabilities = vim.lsp.protocol.make_client_capabilities(),
      settings = {
        Lua = {
          runtime = { version = "LuaJIT" },  -- Neovim は LuaJIT を使う
          workspace = {
            -- Neovim のランタイムファイルを認識させる
            library = vim.api.nvim_get_runtime_file("", true),
            checkThirdParty = false,
          },
          diagnostics = {
            globals = { "vim" },  -- vim グローバルを認識させる
          },
          telemetry = { enable = false },
        },
      },
    })
  end,
})
