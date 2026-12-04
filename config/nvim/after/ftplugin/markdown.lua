-- Markdown: 79 columns; a wrapped list line continues under the text after the
-- marker ("- ", "1. ", "- [ ] "), when typing past column 79 and with gw.
-- (gq goes through conform/prettier: LazyVim sets formatexpr.)
-- ftplugin/markdown.vim keeps the rest.
vim.opt_local.textwidth = 79
vim.opt_local.formatoptions:append("n") -- indent wrapped lines by formatlistpat
vim.opt_local.formatlistpat = [[^\s*\%(\d\+[.)]\|[-*+]\)\s\+\%(\[[ xX]\]\s\+\)\=]]
-- the runtime's fb:- fb:* fb:+ make list markers comment leaders, which wins
-- over formatoptions n (continuation lands in column 0); keep only quotes
vim.opt_local.comments = "n:>"
vim.opt_local.shiftwidth = 2 -- nested lists indent 2 (markdownlint MD007)
vim.opt_local.softtabstop = 2
vim.opt_local.breakindent = true -- soft-wrapped lines too
vim.opt_local.breakindentopt = "list:-1"
-- No format on save: prettier would rewrap every Markdown file saved in a repo
-- without its own prettier config (upstream READMEs, docs). <leader>cf formats;
-- <leader>uf turns autoformat back on for the buffer.
vim.b.autoformat = false
