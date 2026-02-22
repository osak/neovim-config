-- statusline.lua: プラグイン不要のカスタムステータスライン
--
-- 表示内容: モード | Git ブランチ | ファイル名 [修正/読み取り専用] …右… LSP名 | 診断 | 行:列 | %
--
-- .git/HEAD を直接読むことで git コマンドの起動コストを避ける。

-- ── モード表示 ────────────────────────────────────────────────────────────

local mode_labels = {
  n        = "NORMAL",
  no       = "N-OP",
  nov      = "N-OP",
  noV      = "N-OP",
  ["no\22"] = "N-OP",
  niI      = "NORMAL",
  niR      = "NORMAL",
  niV      = "NORMAL",
  nt       = "NORMAL",
  v        = "VISUAL",
  vs       = "VISUAL",
  V        = "V-LINE",
  Vs       = "V-LINE",
  ["\22"]  = "V-BLOCK",
  ["\22s"] = "V-BLOCK",
  s        = "SELECT",
  S        = "S-LINE",
  ["\19"]  = "S-BLOCK",
  i        = "INSERT",
  ic       = "INSERT",
  ix       = "INSERT",
  R        = "REPLACE",
  Rc       = "REPLACE",
  Rx       = "REPLACE",
  Rv       = "V-REPLACE",
  Rvc      = "V-REPLACE",
  Rvx      = "V-REPLACE",
  c        = "COMMAND",
  cv       = "EX",
  r        = "PROMPT",
  rm       = "MORE",
  ["r?"]   = "CONFIRM",
  ["!"]    = "SHELL",
  t        = "TERMINAL",
}

local function mode_label()
  return mode_labels[vim.fn.mode(1)] or "UNKNOWN"
end

-- ── Git ブランチ (.git/HEAD を直接読む) ────────────────────────────────────

local function git_branch()
  -- カレントバッファのディレクトリから .git を探す
  local git_root = vim.fs.root(0, ".git")
  if not git_root then return "" end

  local head_path = git_root .. "/.git/HEAD"
  local f = io.open(head_path, "r")
  if not f then return "" end

  local content = f:read("*l")
  f:close()

  if not content then return "" end

  -- "ref: refs/heads/main" のような形式からブランチ名を取り出す
  local branch = content:match("^ref: refs/heads/(.+)$")
  if branch then
    return "  " .. branch
  end

  -- デタッチド HEAD の場合はコミットハッシュの先頭 7 文字を表示
  return "  " .. content:sub(1, 7)
end

-- ── LSP クライアント名 ────────────────────────────────────────────────────

local function lsp_clients()
  local clients = vim.lsp.get_clients({ bufnr = 0 })
  if #clients == 0 then return "" end

  local names = {}
  for _, c in ipairs(clients) do
    table.insert(names, c.name)
  end
  return "[" .. table.concat(names, ",") .. "]"
end

-- ── 診断サマリー ───────────────────────────────────────────────────────────

local function diagnostics_summary()
  local e = #vim.diagnostic.get(0, { severity = vim.diagnostic.severity.ERROR })
  local w = #vim.diagnostic.get(0, { severity = vim.diagnostic.severity.WARN  })
  local i = #vim.diagnostic.get(0, { severity = vim.diagnostic.severity.INFO  })
  local h = #vim.diagnostic.get(0, { severity = vim.diagnostic.severity.HINT  })

  local parts = {}
  if e > 0 then table.insert(parts, " " .. e) end
  if w > 0 then table.insert(parts, " " .. w) end
  if i > 0 then table.insert(parts, " " .. i) end
  if h > 0 then table.insert(parts, " " .. h) end

  if #parts == 0 then return "" end
  return table.concat(parts, " ")
end

-- ── ステータスライン本体 ──────────────────────────────────────────────────

function _G.my_statusline()
  local branch = git_branch()
  local lsp    = lsp_clients()
  local diag   = diagnostics_summary()

  local left = table.concat({
    " ",
    mode_label(),
    " ",
    branch ~= "" and (" " .. branch .. " ") or " ",
    "%<",      -- ここから右を切り捨てる
    "%f",      -- ファイル名
    " %m%r",   -- [+] (変更あり) / [RO] (読み取り専用)
  })

  local right = table.concat({
    lsp  ~= "" and (" " .. lsp)  or "",
    diag ~= "" and (" " .. diag) or "",
    " %l:%c",  -- 行:列
    " %p%%",   -- ファイル内の位置 (%)
    " ",
  })

  return left .. "%=" .. right
end

vim.opt.statusline = "%!v:lua.my_statusline()"
