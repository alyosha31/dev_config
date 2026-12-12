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

vim.api.nvim_create_user_command("Trouble", function()
  local enabled = vim.b.diagnostics_enabled ~= false
  vim.diagnostic.enable(not enabled, { bufnr = 0 })
  vim.b.diagnostics_enabled = not enabled
  vim.notify("Diagnostics " .. (not enabled and "enabled" or "hidden"))
end, { desc = "Toggle diagnostics for the current buffer" })

-- Keep C/C++ diagnostics available without displaying visual noise.
vim.api.nvim_create_autocmd("FileType", {
  pattern = "*",
  callback = function()
    local quiet = vim.bo.filetype == "c" or vim.bo.filetype == "cpp"
    if vim.b.diagnostics_enabled == nil then
      vim.b.diagnostics_enabled = false
      vim.diagnostic.enable(false, { bufnr = 0 })
    end
    vim.diagnostic.config({
      virtual_text = quiet and false or true,
      signs = quiet and false or true,
      underline = quiet and false or true,
    })
  end,
})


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
vim.lsp.config("ty", {
  settings = {
    ty = {
      configuration = {
        environment = { python = get_python_path() },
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
