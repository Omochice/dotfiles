setlocal foldmethod=syntax

setlocal foldtext=omochice#difffold#foldtext()

" The staged file list is the part worth reading while writing the message.
let s:selected = search('\C^[#;@!$%^&|:] Changes to be committed:$', 'cnW')
if s:selected && foldlevel(s:selected) > 0
  execute s:selected .. 'foldopen'
endif
unlet s:selected

let b:undo_ftplugin = get(b:, 'undo_ftplugin', '') .. '|setl foldmethod< foldtext<'

setlocal spell
setlocal formatoptions=q

nnoremap <buffer><expr> <C-x> omochice#checkbox#is_checkbox() ? '<CMD>call omochice#checkbox#toggle_checkbox()<CR>' : '<C-x>'
nnoremap <buffer>- <Cmd>call omochice#listitem#toggle_listitem('-')<CR>
inoreabbrev <buffer> ;; ->
