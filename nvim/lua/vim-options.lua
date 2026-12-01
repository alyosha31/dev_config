vim.g.mapleader = " "
vim.g.background = "light"

-- =========================================
-- Basic options
-- =========================================
vim.opt.number = true
vim.opt.relativenumber = true

vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.softtabstop = 4
vim.opt.expandtab = true

vim.opt.smartindent = true
vim.opt.autoindent = true
vim.opt.wrap = false
vim.opt.termguicolors = true
vim.opt.scrolloff = 8
vim.opt.sidescrolloff = 8
vim.opt.signcolumn = "yes"
vim.opt.updatetime = 200
-- Long enough to reach for shift mid-chord: <leader>gB and friends were
-- timing out at 300ms and falling through as literal keys. It is also how
-- long a key that begins a longer mapping waits before firing on its own --
-- `gr` (Telescope) against the built-in grn/grr/..., <leader>w against
-- <leader>ws -- so no longer than that needs. Terminal escape sequences use
-- ttimeoutlen (50ms), so this costs nothing there.
vim.opt.timeoutlen = 500
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.splitright = true
vim.opt.splitbelow = true
vim.opt.cursorline = true
-- lualine_a already shows the mode. Without this, Vim also draws its own
-- "-- INSERT --" in the command line under the statusline.
vim.opt.showmode = false
vim.opt.clipboard = "unnamedplus"
-- Over SSH (the VPS) there is no system clipboard to reach, so yanks go to the
-- local terminal as OSC 52 instead. Locally, Neovim's own provider (pbcopy)
-- already works.
if vim.env.SSH_TTY then
  vim.g.clipboard = {
    name = "OSC 52",
    copy = {
      ["+"] = require("vim.ui.clipboard.osc52").copy("+"),
      ["*"] = require("vim.ui.clipboard.osc52").copy("*"),
    },
    -- Paste from nvim's own register; OSC 52 reads hang when the terminal doesn't reply.
    paste = {
      ["+"] = function() return { vim.fn.split(vim.fn.getreg(""), "\n"), vim.fn.getregtype("") } end,
      ["*"] = function() return { vim.fn.split(vim.fn.getreg(""), "\n"), vim.fn.getregtype("") } end,
    },
  }
end
vim.opt.mouse = "a"
vim.opt.swapfile = false
vim.opt.backup = false
vim.opt.undofile = true
-- The default adds -uu, which also searches git-ignored files: in fulfil-io
-- that means all of .venv.
vim.opt.grepprg = "rg --vimgrep --smart-case"
