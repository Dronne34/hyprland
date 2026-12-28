" ============================================================================
" 1. Auto-instalare vim-plug
" ============================================================================
if empty(glob('~/.vim/autoload/plug.vim'))
  silent !curl -fLo ~/.vim/autoload/plug.vim --create-dirs
    \ https://githubusercontent.com
  autocmd VimEnter * PlugInstall --sync | source $MYVIMRC
endif

" ============================================================================
" 2. Setări generale (stil Neovim)
" ============================================================================
let mapleader = " "

syntax on
filetype plugin indent on

set clipboard=unnamedplus       " Sincronizare cu clipboard-ul Wayland/X11
set number                      " Numere de linie
set relativenumber              " Numere relative
set termguicolors               " Culori 24-bit reale
set hidden                      " Permite schimbarea bufferelor fără salvare
set nobackup
set noswapfile
set splitright
set splitbelow
set mouse=a
set tabstop=4
set shiftwidth=4
set expandtab
set laststatus=2
set incsearch
set hlsearch
set ignorecase
set smartcase
set nowrap
set cursorline
set wildmenu
set updatetime=300
set signcolumn=yes
set scrolloff=8
set spelllang=en

" ============================================================================
" 3. Pluginuri
" ============================================================================
call plug#begin('~/.vim/plugged')

" Aspect și teme
Plug 'drewtempelmeyer/palenight.vim'
Plug 'arcticicestudio/nord-vim'
Plug 'joshdick/onedark.vim'
Plug 'dracula/vim', { 'as': 'dracula' }
Plug 'tribela/vim-transparent'
Plug 'vim-airline/vim-airline'
Plug 'vim-airline/vim-airline-themes'

" Navigare și căutare (echivalent Telescope & Neo-tree)
Plug 'preservim/nerdtree'
Plug 'junegunn/fzf', { 'do': { -> fzf#install() } }
Plug 'junegunn/fzf.vim'

" LSP & Autocompletare (echivalent nvim-lspconfig + nvim-cmp)
Plug 'neoclide/coc.nvim', {'branch': 'release'}

" Editare, Git și culori
Plug 'tpope/vim-fugitive'
Plug 'airblade/vim-gitgutter'
Plug 'tpope/vim-commentary'
Plug 'junegunn/vim-easy-align'
Plug 'chrisbra/Colorizer'

call plug#end()

" ============================================================================
" 4. Temă și Airline
" ============================================================================
colorscheme palenight
let g:airline_theme = 'palenight'
let g:airline#extensions#tabline#enabled = 1

" ============================================================================
" 5. Configurare LSP & Autocompletare (coc.nvim)
" ============================================================================
" Folosește Tab și Shift-Tab pentru navigare prin sugestii
inoremap <silent><expr> <TAB>
      \ coc#pum#visible() ? coc#pum#next(1) :
      \ CheckBackspace() ? "\<Tab>" :
      \ coc#refresh()
inoremap <expr><S-TAB> coc#pum#visible() ? coc#pum#prev(1) : "\<C-h>"

" Enter confirmă sugestia selectată
inoremap <silent><expr> <CR> coc#pum#visible() ? coc#pum#confirm()
                              \: "\<C-g>u\<CR>\<c-r>=coc#on_enter()\<CR>"

function! CheckBackspace() abort
  let col = col('.') - 1
  return !col || getline('.')[col - 1]  =~# '\s'
endfunction

" Scurtături LSP identice cu Neovim
nmap <silent> gd <Plug>(coc-definition)
nmap <silent> gy <Plug>(coc-type-definition)
nmap <silent> gi <Plug>(coc-implementation)
nmap <silent> gr <Plug>(coc-references)
nmap <silent> [d <Plug>(coc-diagnostic-prev)
nmap <silent> ]d <Plug>(coc-diagnostic-next)
nmap <leader>rn <Plug>(coc-rename)
nmap <leader>ca <Plug>(coc-codeaction)
nmap <leader>fm :call CocActionAsync('format')<CR>

" Documentație flotantă cu Shift+K
nnoremap <silent> K :call ShowDocumentation()<CR>
function! ShowDocumentation()
  if CocAction('hasProvider', 'hover')
    call CocActionAsync('doHover')
  else
    call feedkeys('K', 'in')
  endif
endfunction

" ============================================================================
" 6. Scurtături generale de taste (Keymaps)
" ============================================================================
nnoremap <Esc> :nohlsearch<CR>

" FZF (stil Telescope)
nnoremap <leader>ff :Files<CR>
nnoremap <leader>fg :Rg<CR>
nnoremap <leader>fb :Buffers<CR>
nnoremap <leader>fh :History<CR>
let g:fzf_action = { 'enter': 'edit', 'ctrl-t': 'tab split', 'ctrl-v': 'vsplit' }

" NERDTree
autocmd StdinReadPre * let s:std_in=1
nnoremap <C-t> :NERDTreeToggle<CR>
nnoremap <leader>e :NERDTreeToggle<CR>

" Navigarea și redimensionarea ferestrelor
nnoremap <C-h> <C-w>h
nnoremap <C-j> <C-w>j
nnoremap <C-k> <C-w>k
nnoremap <C-l> <C-w>l

nnoremap <C-Left>  :vertical resize +5<CR>
nnoremap <C-Down>  :resize -5<CR>
nnoremap <C-Up>    :resize +5<CR>
nnoremap <C-Right> :vertical resize -5<CR>

" Navigare rapidă între buffere
nnoremap <S-l> :bnext<CR>
nnoremap <S-h> :bprevious<CR>
nnoremap <leader>bd :bdelete<CR>

" Mutare linii sus/jos
nnoremap <S-Up>   :m-2<CR>==
nnoremap <S-Down> :m+<CR>==
inoremap <S-Up>   <Esc>:m-2<CR>==gi
inoremap <S-Down> <Esc>:m+<CR>==gi
vnoremap <S-Up>   :m '<-2<CR>gv=gv
vnoremap <S-Down> :m '>+1<CR>gv=gv

" EasyAlign & Colorizer & Run script
nmap ga <Plug>(EasyAlign)
xmap ga <Plug>(EasyAlign)
nnoremap <C-c> :ColorHighlight<CR>
nnoremap <leader>s :setlocal spell!<CR>
noremap <C-b> <Esc>:w<CR>:!./%<CR>
" Închide fereastra/bufferul curent cu qq (fără salvare dacă nu sunt modificări)
nnoremap qq :q<CR>

" ============================================================================
" 7. Cursor (bară în Insert, bloc în Normal)
" ============================================================================
let &t_SI = "\e[5 q"
let &t_EI = "\e[2 q"
augroup CustomCursorLine
  autocmd!
  autocmd VimEnter * highlight CursorLine gui=underline cterm=underline
augroup END

