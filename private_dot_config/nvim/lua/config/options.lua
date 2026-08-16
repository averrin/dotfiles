-- Options are automatically loaded before lazy.nvim startup.
-- Remote clipboard (Omarchy) is loaded only when present.
pcall(require, "config.remote_clipboard")
if package.loaded["config.remote_clipboard"] then
  require("config.remote_clipboard").setup()
end

vim.opt.relativenumber = false
vim.g.autoformat = false
