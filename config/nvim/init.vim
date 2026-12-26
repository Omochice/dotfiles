lua vim.loader.enable()

const g:config_dir = expand('<script>:p:h')
execute $'source {g:config_dir}/vimrc.core'
execute $'source {g:config_dir}/rc/disable_plugin.vim'

lua require("omochice.pack").setup()
