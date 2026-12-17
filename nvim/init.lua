vim.g.mapleader = " "
vim.g.maplocalleader = " "
vim.opt.termguicolors = true
vim.o.background = "dark"

vim.filetype.add({
  extension = {
    h = "c",
  },
})


require("vim-options")
require("keymaps")

vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1


vim.api.nvim_create_autocmd("FileType", {
  pattern = "*",
  callback = function()
    vim.opt_local.formatoptions:remove({ "c", "r", "o" })
  end,
})

-- Diagnostics: errors get a red squiggle and warnings a yellow one (colours
-- from catppuccin's native_lsp integration), plus a dot in the sign column; no
-- inline text. gl shows the line's messages, [d / ]d step through them.
-- :Errors / <leader>de put every error in a quickfix list, :Diagnostics /
-- <leader>dq errors and warnings, both with file and line. <leader>td toggles
-- the inline text.
vim.diagnostic.config({
  virtual_text = false,
  underline = { severity = { min = vim.diagnostic.severity.WARN } },
  update_in_insert = false,
  severity_sort = true,
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = "●",
      [vim.diagnostic.severity.WARN] = "●",
      [vim.diagnostic.severity.INFO] = "•",
      [vim.diagnostic.severity.HINT] = "•",
    },
  },
  float = { border = "rounded", source = "if_many" },
})

-- Every buffer's diagnostics at or above min_severity into the quickfix list.
-- Language servers report on the files they've analysed: rust-analyzer the
-- whole crate, most others only the files you have open.
local function diagnostics_to_qf(min_severity, title)
  vim.diagnostic.setqflist({
    severity = { min = min_severity },
    title = title,
    open = false,
  })
  if #vim.fn.getqflist() == 0 then
    vim.notify("No " .. title:lower())
    vim.cmd("cclose")
  else
    vim.cmd("copen")
  end
end

vim.api.nvim_create_user_command("Errors", function()
  diagnostics_to_qf(vim.diagnostic.severity.ERROR, "Errors")
end, { desc = "All errors to quickfix" })
vim.api.nvim_create_user_command("Diagnostics", function()
  diagnostics_to_qf(vim.diagnostic.severity.WARN, "Errors and warnings")
end, { desc = "All errors and warnings to quickfix" })
vim.keymap.set("n", "<leader>de", "<cmd>Errors<CR>", { desc = "Errors to quickfix" })
vim.keymap.set("n", "<leader>dq", "<cmd>Diagnostics<CR>", { desc = "Errors and warnings to quickfix" })

vim.keymap.set("n", "<leader>td", function()
  local on = not vim.diagnostic.config().virtual_text
  vim.diagnostic.config({ virtual_text = on })
  vim.notify("Inline diagnostic text " .. (on and "on" or "off"))
end, { desc = "Toggle inline diagnostic text" })


-- bootstrap lazy first
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

require("plugins")
require("theme")



-- =========================================
-- LSP
-- =========================================
local capabilities = require("blink.cmp").get_lsp_capabilities()

-- The nearest .venv at or above the working directory, so a worktree finds the
-- venv its main checkout shares from a parent directory. nil when there is none.
local function get_python_path()
  local dir = vim.fn.getcwd()

  while dir and dir ~= "" do
    local venv_python = dir .. "/.venv/bin/python"

    if vim.fn.executable(venv_python) == 1 then
      return venv_python
    end

    local parent = vim.fn.fnamemodify(dir, ":h")
    if parent == dir then
      break
    end

    dir = parent
  end
end

-- shared capabilities for all servers
vim.lsp.config("*", {
  capabilities = capabilities,
})

-- Python: ty rather than Pyright. On a large codebase Pyright grew to about
-- 3 GB per editor; ty stays around 300 MB and answers references and call
-- hierarchy faster. ty only looks in the project root for a .venv, so it is
-- told about one found further up. Diagnostics stop at what Pyright's
-- typeCheckingMode = "off" showed, missing imports and undefined names:
-- dynamic ORM attributes would make the full rule set mostly noise.
-- With no .venv, leave environment out: an empty table goes to ty as a JSON
-- list, which it rejects.
local venv_python = get_python_path()
vim.lsp.config("ty", {
  settings = {
    ty = {
      configuration = {
        environment = venv_python and { python = venv_python } or nil,
        rules = {
          all = "ignore",
          ["unresolved-import"] = "warn",
          ["unresolved-reference"] = "warn",
        },
      },
    },
  },
})

vim.lsp.config("clangd", {})
vim.lsp.config("gopls", {})
vim.lsp.config("ts_ls", {})
vim.lsp.config("rust_analyzer", {
  settings = {
    ["rust-analyzer"] = {
      cargo = { allFeatures = true },
      check = { command = "clippy" },
    },
  },
})

vim.lsp.config("lua_ls", {
  settings = {
    Lua = {
      diagnostics = {
        globals = { "vim" },
      },
      completion = {
        callSnippet = "Replace",
      },
    },
  },
})

vim.lsp.enable({
  "ty",
  "clangd",
  "gopls",
  "ts_ls",
  "lua_ls",
  "rust_analyzer",
})

-- Java: start jdtls only for Java buffers
vim.api.nvim_create_autocmd("FileType", {
  pattern = "java",
  callback = function()
    local jdtls = require("jdtls")
    local root_dir = require("jdtls.setup").find_root({
      "gradlew",
      "mvnw",
      ".git",
      "pom.xml",
      "build.gradle",
      "build.gradle.kts",
    })

    if not root_dir then
      return
    end

    local project_name = vim.fn.fnamemodify(root_dir, ":p:t")
    local workspace_dir = vim.fn.stdpath("data") .. "/jdtls-workspace/" .. project_name

    local config = {
      cmd = { "jdtls", "-data", workspace_dir },
      root_dir = root_dir,
      capabilities = capabilities,
    }

    jdtls.start_or_attach(config)
  end,
})

require("config.autocmds")
require("fulfil").setup()
