-- keymaps.lua: キーマップ
-- LSP 固有のキーマップは lsp.lua の on_attach に書く。
-- ここには LSP に依存しない汎用のキーマップを書く。

-- mapleader は init.lua でも設定しているが、このファイル単体での
-- コピペ改変を想定して冗長に記載する
vim.g.mapleader      = " "
vim.g.maplocalleader = " "

local map = vim.keymap.set

-- ── 移動 ──────────────────────────────────────────────────────────────────

-- 折り返し行を自然に上下移動する (wrap = false なら実質同じ動作だが明示)
map("n", "j", "gj", { desc = "Down (display line)" })
map("n", "k", "gk", { desc = "Up (display line)" })

-- ウィンドウ間の移動
map("n", "<C-h>", "<C-w>h", { desc = "Move to left window" })
map("n", "<C-j>", "<C-w>j", { desc = "Move to lower window" })
map("n", "<C-k>", "<C-w>k", { desc = "Move to upper window" })
map("n", "<C-l>", "<C-w>l", { desc = "Move to right window" })

-- ウィンドウサイズ変更
map("n", "<C-Up>",    ":resize +2<CR>",          { desc = "Increase window height" })
map("n", "<C-Down>",  ":resize -2<CR>",           { desc = "Decrease window height" })
map("n", "<C-Left>",  ":vertical resize -2<CR>",  { desc = "Decrease window width" })
map("n", "<C-Right>", ":vertical resize +2<CR>",  { desc = "Increase window width" })

-- ── バッファ ───────────────────────────────────────────────────────────────

map("n", "<Tab>",   ":bnext<CR>",   { desc = "Next buffer" })
map("n", "<S-Tab>", ":bprev<CR>",   { desc = "Previous buffer" })
map("n", "<leader>bd", ":bdelete<CR>", { desc = "Delete buffer" })
map("n", "<leader>bl", ":ls<CR>",      { desc = "List buffers" })

-- ── 検索 ──────────────────────────────────────────────────────────────────

-- Esc でハイライトを消す
map("n", "<Esc>", ":nohlsearch<CR>", { desc = "Clear search highlight" })

-- ── 保存・終了 ─────────────────────────────────────────────────────────────

map("n", "<leader>w", ":write<CR>",   { desc = "Save file" })
map("n", "<leader>q", ":quit<CR>",    { desc = "Quit" })
map("n", "<leader>Q", ":qall!<CR>",   { desc = "Quit all (no save)" })

-- ── インデント ─────────────────────────────────────────────────────────────

-- ビジュアルモードでインデントしてもビジュアル選択を維持する
map("v", "<", "<gv", { desc = "Indent left (keep selection)" })
map("v", ">", ">gv", { desc = "Indent right (keep selection)" })

-- ── 行の移動 ──────────────────────────────────────────────────────────────

map("n", "<A-j>", ":move .+1<CR>==",        { desc = "Move line down" })
map("n", "<A-k>", ":move .-2<CR>==",        { desc = "Move line up" })
map("v", "<A-j>", ":move '>+1<CR>gv=gv",   { desc = "Move selection down" })
map("v", "<A-k>", ":move '<-2<CR>gv=gv",   { desc = "Move selection up" })

-- ── ファイル検索 (built-in) ────────────────────────────────────────────────

-- netrw (built-in ファイルブラウザ)
map("n", "<leader>e", ":Explore<CR>",   { desc = "Open file explorer (netrw)" })
-- :find はパス補完が効く。options.lua で opt.path に ** を設定済み
map("n", "<leader>ff", ":find ",        { desc = "Find file" })
-- :grep はシステムの grep を使う。:setlocal grepprg で変更可能
map("n", "<leader>fg", ":grep ",        { desc = "Grep (populate quickfix)" })
-- バッファ内検索
map("n", "<leader>fb", ":ls<CR>:b ",   { desc = "Find buffer" })

-- ── Quickfix ──────────────────────────────────────────────────────────────

map("n", "<leader>co", ":copen<CR>",  { desc = "Open quickfix" })
map("n", "<leader>cc", ":cclose<CR>", { desc = "Close quickfix" })
map("n", "]q",         ":cnext<CR>",  { desc = "Next quickfix item" })
map("n", "[q",         ":cprev<CR>",  { desc = "Previous quickfix item" })
map("n", "]Q",         ":clast<CR>",  { desc = "Last quickfix item" })
map("n", "[Q",         ":cfirst<CR>", { desc = "First quickfix item" })

-- ── Location list ─────────────────────────────────────────────────────────

map("n", "<leader>lo", ":lopen<CR>",  { desc = "Open location list" })
map("n", "<leader>lc", ":lclose<CR>", { desc = "Close location list" })
map("n", "]l",         ":lnext<CR>",  { desc = "Next location list item" })
map("n", "[l",         ":lprev<CR>",  { desc = "Previous location list item" })

-- ── ターミナル ─────────────────────────────────────────────────────────────

map("n", "<leader>t",  ":split | terminal<CR>",  { desc = "Open terminal (horizontal split)" })
map("n", "<leader>tv", ":vsplit | terminal<CR>", { desc = "Open terminal (vertical split)" })
-- ターミナルモードから抜ける
map("t", "<Esc>",      "<C-\\><C-n>",            { desc = "Exit terminal mode" })

-- ── ユーティリティ ─────────────────────────────────────────────────────────

-- ファイルパスをクリップボードにコピー
map("n", "<leader>cp", function()
  local path = vim.fn.expand("%:p")
  vim.fn.setreg("+", path)
  vim.notify("Copied: " .. path, vim.log.levels.INFO)
end, { desc = "Copy file path to clipboard" })

-- 現在の単語を検索してから置換しやすくする
map("n", "<leader>sr", ":%s/\\<<C-r><C-w>\\>//g<Left><Left>",
  { desc = "Search and replace word under cursor" })
