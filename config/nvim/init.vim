lua vim.loader.enable()
execute $'source {expand('<script>:h')}/rc/vimrc'
lua require("omochice.pack").setup()
