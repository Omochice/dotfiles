command! Mdfmt call omochice#mdfmt#rumdl()

command! -range -buffer SplitSentences
      \ keeppatterns <line1>,<line2>substitute/。\s\?\ze./。\r/ge

nnoremap <buffer> gs <Cmd>SplitSentences<CR>
xnoremap <buffer> gs :SplitSentences<CR>

nnoremap <buffer><expr> <C-x> omochice#checkbox#is_checkbox() ? '<CMD>call omochice#checkbox#toggle_checkbox()<CR>' : '<C-x>'
nnoremap <buffer>- <Cmd>call omochice#listitem#toggle_listitem('-')<CR>
inoreabbrev <buffer> ;; ->

let b:undo_ftplugin ..= '|delcommand -buffer SplitSentences|nunmap <buffer> gs|xunmap <buffer> gs'
      \ .. '|nunmap <buffer> <C-x>|nunmap <buffer> -|iunabbrev <buffer> ;;'
