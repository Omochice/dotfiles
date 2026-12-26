nnoremap <buffer><expr> <C-x> omochice#checkbox#is_checkbox() ? '<CMD>call omochice#checkbox#toggle_checkbox()<CR>' : '<C-x>'
nnoremap <buffer>- <Cmd>call omochice#listitem#toggle_listitem('-')<CR>
inoreabbrev <buffer> ;; ->
