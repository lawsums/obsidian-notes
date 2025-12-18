

" --- 快速退出插入/可视模式 ---
imap jk <Esc>
vmap jk <Esc>

" 重做 (撤销"撤销")
nnoremap U <C-r>

" 修正版本3：两步替换，最可靠
" nnoremap gf :s/\\\(/$/g<CR>:s/\\\)/$/g<CR>
" vnoremap gf :s/\\\(/$/g<CR>:s/\\\)/$/g<CR>
" nnoremap gF :%s/\\\(/$/g<CR>:%s/\\\)/$/g<CR>
"
"

" 映射说明：
" gf = 处理圆括号 -> $...$
" gd = 处理中括号 -> $$...$$

" 原有映射保持不变
nnoremap gf :s/\\\(/$/g<CR>:s/\\\)/$/g<CR>
vnoremap gf :s/\\\(/$/g<CR>:s/\\\)/$/g<CR>
nnoremap gF :%s/\\\(/$/g<CR>:%s/\\\)/$/g<CR>

" 新增专门处理中括号的映射
" 分步处理中括号
nnoremap gb :s/\\\[/$$/ <Bar> s/\\\]/$$/<CR>
vnoremap gb :s/\\\[/$$/ <Bar> s/\\\]/$$/<CR>
nnoremap gB :%s/\\\[/$$/ <Bar> %s/\\\]/$$/<CR>


" --- 行首/行尾导航 ---
" 更快的移动光标
nnoremap gj J
nnoremap J 6gj
nnoremap K 6gk

" Home 键到行首第一个非空白字符
nmap H ^
" End 键到行尾
nmap L $

" 使用系统剪贴板
set clipboard=unnamed

" Ctrl+A - 全选
" nnoremap <C-a> ggVG
" inoremap <C-a> <C-o>gg<C-o>VG
" vnoremap <C-a> <Esc>ggVG

" Ctrl+X - 剪切选中内容
vnoremap <C-x> +d  
" 兼容大小写
vnoremap <C-X> +d



" 打开文本编辑菜单 = 鼠标右键
exmap contextMenu obcommand editor:context-menu
nmap zl :contextMenu<CR>

" 移动到下一段落
nmap [ {
nmap ] }

" 实现括号的surrend功能 
exmap surround_wiki surround [[ ]]
exmap surround_double_quotes surround " "
exmap surround_single_quotes surround ' '
exmap surround_backticks surround ` `
exmap surround_brackets surround ( )
exmap surround_square_brackets surround [ ]
exmap surround_curly_brackets surround { }
exmap surround_italic surround * *
exmap surround_bold surround ** **
exmap surround_delete surround ~~ ~~
exmap surround_mark surround == ==
exmap surround_math surround $ $

" 快速添加下划线
exmap surround_underline surround <u> </u>

" 必须使用 'map'
map [[ :surround_wiki<CR>
nunmap s
vunmap s
map s" :surround_double_quotes<CR>
map s' :surround_single_quotes<CR>
map s` :surround_backticks<CR>
map sb :surround_brackets<CR>
map s( :surround_brackets<CR>
map s) :surround_brackets<CR>
map s[ :surround_square_brackets<CR>
map s] :surround_square_brackets<CR>
map s{ :surround_curly_brackets<CR>
map s} :surround_curly_brackets<CR>
map si :surround_italic<CR>
map sb :surround_bold<CR>
map sd :surround_delete<CR>
map sm :surround_mark<CR>
map s$ :surround_math<CR>
map su :surround_underline<CR>



" 使用th和tl实现tab的切换 
exmap tabnext obcommand cycle-through-panes:cycle-through-panes
nmap tl :tabnext<CR>
exmap tabprev obcommand cycle-through-panes:cycle-through-panes-reverse
nmap th :tabprev<CR>

" 实现工作区的横向分割
exmap vsp obcommand workspace:split-vertical
" 实现工作区的纵向分割
exmap ssp obcommand workspace:split-horizontal

" 聚焦
exmap focusLeft obcommand editor:focus-left
exmap focusRight obcommand editor:focus-right
exmap focusBottom obcommand editor:focus-bottom
exmap focusTop obcommand editor:focus-top
nmap <C-h> :focusLeft<CR>
nmap <C-l> :focusRight<CR>
nmap <C-j> :focusBottom<CR>
nmap <C-k> :focusTop<CR>

" 关闭工作区
exmap q obcommand workspace:close

" 模拟折叠标题的功能
exmap unfoldall obcommand editor:unfold-all
exmap togglefold obcommand editor:toggle-fold
exmap foldall obcommand editor:fold-all
nmap zo :togglefold<CR>
nmap za :foldall<CR>
nmap zr :unfoldall<CR>

" 一个没用的注释
