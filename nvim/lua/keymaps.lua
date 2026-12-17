-- =========================================
-- Keymaps
-- =========================================
local map = vim.keymap.set

-- macOS terminals send Option+Delete as Meta+Backspace.
map("i", "<M-BS>", "<C-w>", { desc = "Delete previous word" })

-- Kitty passes Cmd+C/V/X through to Neovim whenever the terminal has no mouse
-- selection of its own. Neovim then drops the unmatched D- modifier and runs
-- the bare key, so Cmd+C over a visual block ran `c` and deleted it. Bind the
-- macOS clipboard keys to what they mean everywhere else.
map({ "n", "v" }, "<D-c>", '"+y', { desc = "Copy to system clipboard" })
map({ "n", "v" }, "<D-v>", '"+p', { desc = "Paste from system clipboard" })
map("i", "<D-v>", "<C-r>+", { desc = "Paste from system clipboard" })
map("c", "<D-v>", "<C-r>+", { desc = "Paste from system clipboard" })
map("v", "<D-x>", '"+d', { desc = "Cut to system clipboard" })

map("n", "<C-k>", "<C-w>k")
map("n", "<C-j>", "<C-w>j")
map("n", "<C-h>", "<C-w>h")
map("n", "<C-l>", "<C-w>l")

map("n", "<leader>h", ":nohlsearch<CR>", { silent = true })
map("n", "<Esc>", "<cmd>nohlsearch<CR>", { silent = true, desc = "Clear search highlight" })

-- yazi
map("n", "<leader>e", "<cmd>Yazi<CR>", { desc = "Open Yazi" })
map("n", "<leader>E", "<cmd>Yazi cwd<CR>", { desc = "Open Yazi in cwd" })


-- git
-- Diff/history entry points (<leader>gd/gl/gh/gm/gc/gq) live in plugins/diffview.lua.
map("n", "<leader>g?", "<cmd>GitKeys<CR>", { desc = "Git keymap cheatsheet" })
map("n", "<leader>gg", "<cmd>Git<CR>", { desc = "Git status" })
map("n", "<leader>gL", "<cmd>Git log --oneline --graph --decorate<CR>", { desc = "Git log graph" })
map("n", "<leader>gp", "<cmd>Gitsigns preview_hunk<CR>", { desc = "Preview Git hunk" })
map("n", "<leader>gr", "<cmd>Gitsigns reset_hunk<CR>", { desc = "Reset Git hunk" })
map("n", "<leader>gs", "<cmd>Gitsigns stage_hunk<CR>", { desc = "Stage Git hunk" })
map("n", "<leader>gS", "<cmd>Gitsigns stage_buffer<CR>", { desc = "Stage whole file" })
map("n", "<leader>gu", "<cmd>Gitsigns undo_stage_hunk<CR>", { desc = "Undo last hunk stage" })
map("n", "<leader>gt", "<cmd>Gitsigns toggle_current_line_blame<CR>", { desc = "Toggle Git line blame" })
map("n", "<leader>gw", "<cmd>Gitsigns toggle_word_diff<CR>", { desc = "Toggle word diff" })
map("n", "<leader>gQ", "<cmd>Gitsigns setqflist all<CR>", { desc = "All repo hunks to quickfix" })
map("n", "<leader>gb", function()
  require("gitsigns").blame_line({ full = true })
end, { desc = "Show Git line blame" })

-- The follow-ups to <leader>gb: review that commit here, go read the
-- discussion around it, or go through its PR in tuicr. All work off the blame
-- for the cursor line, so the float does not have to be open -- and on a line
-- that already shows a hash (fugitive log/blame, diffview's log panel) they
-- use that hash instead.
map("n", "<leader>go", function()
  local sha = require("util.git").commit_at_cursor()
  if sha then
    -- `^!` is "this commit against its parent", the same as <leader>gc.
    vim.cmd("DiffviewOpen " .. sha .. "^!")
  end
end, { desc = "Open this line's commit in Diffview" })

map("n", "<leader>gO", function()
  local git = require("util.git")
  local sha = git.commit_at_cursor()
  if sha then
    git.browse_commit(sha)
  end
end, { desc = "Open this line's PR on GitHub" })

map("n", "<leader>gT", function()
  local git = require("util.git")
  local sha = git.commit_at_cursor()
  if sha then
    git.review_commit_pr(sha)
  end
end, { desc = "Open this line's PR in tuicr" })

-- Blame the whole file in a side window, scrollbound to it. Unlike the float
-- it is a real buffer you can move around in: `s`/`S`/`e` show the commit
-- under the cursor, `r` reblames at it, `d` diffs it, `<CR>` lists the lot.
map("n", "<leader>gA", "<cmd>Gitsigns blame<CR>", { desc = "Blame the whole file" })

-- Stage / reset just the selected lines.
map("v", "<leader>gs", function()
  require("gitsigns").stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
end, { desc = "Stage selected lines" })
map("v", "<leader>gr", function()
  require("gitsigns").reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
end, { desc = "Reset selected lines" })

-- Hunk as a text object: dih, yah, vih ...
map({ "o", "x" }, "ih", "<cmd>Gitsigns select_hunk<CR>", { desc = "Inside hunk" })
map({ "o", "x" }, "ah", "<cmd>Gitsigns select_hunk<CR>", { desc = "Around hunk" })

-- Same hunk motions as inside a diffview, so ]h/[h works everywhere.
map("n", "]h", "<cmd>Gitsigns nav_hunk next<CR>", { desc = "Next Git hunk" })
map("n", "[h", "<cmd>Gitsigns nav_hunk prev<CR>", { desc = "Previous Git hunk" })

-- The file as a unified diff, in place: each removed line drawn in red, with
-- its old line number, above the green lines that replaced it, and the words
-- that changed picked out on both. It diffs against what the signs do, which
-- is `git diff`'s unless <leader>gB set another base, and follows a base
-- change while it is open. Press again to close; switching buffers closes it.
map("n", "<leader>gi", function()
  require("gitsigns").diffthis(nil, { unified = true })
end, { desc = "Toggle inline diff: removed and added lines" })

-- One hunk, inline, without turning the whole mode on.
map("n", "<leader>gP", "<cmd>Gitsigns preview_hunk_inline<CR>", { desc = "Preview hunk inline" })

-- Review a commit or a whole branch inside the real files: point gitsigns at
-- another revision and its changes show as signs in the buffer on disk, where
-- gd/gr and treesitter still work. It fills in the commit this branch started
-- from, so Enter shows the branch's own work; empty input resets to the index.
map("n", "<leader>gB", function()
  local gs = require("gitsigns")

  vim.ui.input({
    prompt = "Gitsigns diff base (empty resets to index): ",
    default = require("util.git").branch_start() or "HEAD~1",
  }, function(rev)
    if rev == nil then
      return
    end

    if rev == "" then
      gs.change_base(nil, true)
      vim.notify("gitsigns base: index")
    else
      gs.change_base(rev, true)
      vim.notify("gitsigns base: " .. rev)
    end
  end)
end, { desc = "Set gitsigns diff base" })

local function git_revision_file(command, prompt)
  vim.ui.input({ prompt = prompt }, function(revision)
    if not revision or revision == "" then
      return
    end

    vim.api.nvim_cmd({ cmd = command, args = { revision .. ":%" } }, {})
  end)
end

map("n", "<leader>gD", function()
  git_revision_file("Gvdiffsplit", "Diff current file against revision: ")
end, { desc = "Diff current file against Git revision" })

map("n", "<leader>gE", function()
  git_revision_file("Gedit", "Open current file from revision: ")
end, { desc = "Open current file from Git revision" })


-- telescope
map("n", "<leader>ff", "<cmd>Telescope find_files<CR>", { desc = "Find files" })
map("n", "<leader>fg", "<cmd>Telescope live_grep<CR>", { desc = "Live grep" })
map("n", "<leader>fb", "<cmd>Telescope buffers<CR>", { desc = "Buffers" })
map("n", "<leader>fh", "<cmd>Telescope help_tags<CR>", { desc = "Help tags" })
map("n", "<leader>fd", "<cmd>Telescope diagnostics bufnr=0<CR>", { desc = "Buffer diagnostics" })
map("n", "<leader>fq", "<cmd>QfList<CR>", { desc = "Saved quickfix lists" })
-- Neovim's own ]q and [q, but printing each stop's note as they move.
map("n", "]q", function()
  require("util.qflists").step("cnext")
end, { desc = "Next quickfix stop" })
map("n", "[q", function()
  require("util.qflists").step("cprevious")
end, { desc = "Previous quickfix stop" })
map("n", "<leader>ds", "<cmd>Telescope lsp_document_symbols<CR>", { desc = "Document symbols" })
map("n", "<leader>dm", function()
  require("telescope.builtin").lsp_document_symbols({ symbols = { "method", "function" } })
end, { desc = "Document methods/functions" })
map("n", "<leader>dc", function()
  require("telescope.builtin").lsp_document_symbols({ symbols = { "class" } })
end, { desc = "Document classes" })
map("n", "<leader>ws", "<cmd>Telescope lsp_workspace_symbols<CR>", { desc = "Workspace symbols" })

-- file ops
map("n", "<leader>w", "<cmd>w<CR>", { desc = "Write file" })
map("n", "<leader>q", "<cmd>q<CR>", { desc = "Quit window" })
map("n", "<leader>x", "<cmd>x<CR>", { desc = "Save and quit" })

-- manual format only
map("n", "<leader>fm", function()
  require("conform").format({ async = true, lsp_format = "fallback" })
end, { desc = "Format file" })

-- terminal
map("n", "<leader>tt", "<cmd>belowright split | terminal<CR>", { desc = "Open terminal" })
map("t", "<C-]>", [[<C-\><C-n>]])
map("t", "<C-h>", [[<C-\><C-n><C-w>h]])
map("t", "<C-j>", [[<C-\><C-n><C-w>j]])
map("t", "<C-k>", [[<C-\><C-n><C-w>k]])
map("t", "<C-l>", [[<C-\><C-n><C-w>l]])

-- buffer nav
map("n", "<S-l>", "<cmd>bnext<CR>", { desc = "Next buffer" })
map("n", "<S-h>", "<cmd>bprevious<CR>", { desc = "Previous buffer" })

-- structural navigation
local function jump_to_enclosing_type()
  local node = vim.treesitter.get_node()
  if not node then
    vim.notify("No syntax node under the cursor", vim.log.levels.WARN)
    return
  end

  local type_nodes = {
    -- Python / JavaScript / TypeScript
    class_definition = true,
    class_declaration = true,
    class = true,
    interface_declaration = true,
    type_alias_declaration = true,

    -- C / C++ / C# / Java
    class_specifier = true,
    struct_specifier = true,
    union_specifier = true,
    enum_specifier = true,
    struct_declaration = true,
    enum_declaration = true,
    record_declaration = true,
    annotation_type_declaration = true,

    -- Rust
    impl_item = true,
    struct_item = true,
    enum_item = true,
    trait_item = true,

    -- Kotlin / PHP / Ruby and similar parsers
    object_declaration = true,
    trait_declaration = true,
    module = true,
  }

  while node do
    if type_nodes[node:type()] then
      local row, col = node:start()
      vim.cmd("normal! m'")
      vim.api.nvim_win_set_cursor(0, { row + 1, col })
      vim.cmd("normal! zz")
      return
    end
    node = node:parent()
  end

  vim.notify("No enclosing class/type found", vim.log.levels.INFO)
end

map("n", "gC", jump_to_enclosing_type, { desc = "Jump to enclosing type" })

-- diagnostics
vim.keymap.set("n", "gl", vim.diagnostic.open_float, { desc = "Line diagnostics" })
vim.keymap.set("n", "[d", vim.diagnostic.goto_prev, { desc = "Previous diagnostic" })
vim.keymap.set("n", "]d", vim.diagnostic.goto_next, { desc = "Next diagnostic" })
map("n", "<leader>lr", vim.lsp.buf.rename, { desc = "Rename symbol" })
map("n", "<leader>la", vim.lsp.buf.code_action, { desc = "Code action" })
map("n", "gd", vim.lsp.buf.definition, { desc = "Go to definition" })
map("n", "gr", "<cmd>Telescope lsp_references<CR>", { desc = "References" })
map("n", "<leader>ci", "<cmd>Telescope lsp_incoming_calls<CR>", { desc = "Calls in: who calls this" })
map("n", "<leader>co", "<cmd>Telescope lsp_outgoing_calls<CR>", { desc = "Calls out: what this calls" })
map("n", "K", vim.lsp.buf.hover, { desc = "Hover docs" })
