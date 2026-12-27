set nocompatible
set nomore
let &runtimepath = getcwd() . ',' . &runtimepath
runtime autoload/repeat.vim
new
let g:events = 0
augroup repeat_test_events
  autocmd!
  autocmd CmdlineLeave * let g:events += 1
augroup END
call feedkeys("ione\<Esc>", 'xt')
call repeat#set("\<Plug>(RepeatTest)", 1)
let g:events = 0
call feedkeys('u', 'xt')
call assert_equal('', getline(1), 'undo')
call assert_equal(0, g:events, 'undo should not enter command line')
call feedkeys("\<C-R>", 'xt')
call assert_equal('one', getline(1), 'redo')
call assert_equal(0, g:events, 'redo should not enter command line')
nnoremap <silent> <Plug>(RepeatTest) A!<Esc>
call repeat#set("\<Plug>(RepeatTest)", 1)
let g:events = 0
call feedkeys('.', 'xt')
call assert_equal('one!', getline(1), 'repeat registered mapping')
call assert_equal(0, g:events, 'repeat should not enter command line')
call feedkeys('2.', 'xt')
call assert_equal('one!!!', getline(1), 'explicit repeat count')
call assert_equal(0, g:events, 'counted repeat should not enter command line')
call feedkeys('u', 'xt')
call assert_equal('one!', getline(1), 'undo counted repeat')
call feedkeys("\<C-R>", 'xt')
call assert_equal('one!!!', getline(1), 'redo counted repeat')
call assert_equal(0, g:events, 'undo and redo should not enter command line')
enew!
call setline(1, 'x')
call setreg('a', 'A')
call setreg('b', 'B')
nnoremap <silent> <Plug>(RepeatPut) p<Cmd>call repeat#set("\<Plug>(RepeatPut)", v:count)<CR>
call repeat#set("\<Plug>(RepeatPut)", 1)
call repeat#setreg("\<Plug>(RepeatPut)", 'a')
let g:events = 0
call feedkeys('.', 'xt')
call assert_equal('xA', getline(1), 'repeat saved register')
call feedkeys('2.', 'xt')
call assert_equal('xAAA', getline(1), 'repeat saved register with count')
call feedkeys('"b.', 'xt')
call assert_equal('xAAAB', getline(1), 'override saved register')
call assert_equal(0, g:events, 'register repeats should not enter command line')
if !empty(v:errors)
  call writefile(v:errors, '/dev/stderr')
  cquit
endif
qa!
