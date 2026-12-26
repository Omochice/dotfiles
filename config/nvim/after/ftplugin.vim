" Enabled from here because `:filetype plugin on` sources this file last each time.
" An autocmd defined once would run before the default ftplugins after dpp.vim resets them.
lua require("omochice.pack.ftplugin").enable()
