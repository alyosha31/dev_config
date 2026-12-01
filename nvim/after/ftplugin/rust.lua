-- A ' in Rust usually starts a lifetime ('a, 'static), not a char literal, so
-- don't let mini.pairs close it.
vim.keymap.set("i", "'", "'", { buffer = true })
