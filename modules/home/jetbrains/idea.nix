{
  pkgs,
  ...
}:

{
  home.packages = with pkgs; [
    jetbrains-toolbox
  ];

  home.file.".ideavimrc".text = ''
    " ── Leader ──────────────────────────────────────────────────────────────
    let mapleader = " "
    let maplocalleader = " "

    " ── Options (mirrors lua/options.lua) ───────────────────────────────────
    set noswapfile        " no swap files
    set undolevels=1000   " max undo steps
    set incsearch         " live preview while searching
    set ignorecase        " case-insensitive search by default
    set smartcase         " override ignorecase when pattern has uppercase
    set showmode          " IdeaVim shows mode in the status bar
    set number            " line numbers
    set relativenumber    " relative line numbers for j/k jumps
    set scrolloff=3       " keep 3 lines of context around the cursor
    set showmatch         " highlight matching bracket
    set nowrap            " don't wrap long lines
    set clipboard+=unnamed,unnamedplus " yank/paste through the system clipboard
    set timeoutlen=300    " ms to wait for the next key in a mapping

    " Highlight search results and clear them on <esc>
    set hlsearch

    " ── IdeaVim plugins ─────────────────────────────────────────────────────
    " mini.surround / mini.ai / commenting equivalents
    set surround
    set commentary
    set textobj-entire
    set highlightedyank
    set NERDTree

    " Use IDE refactorings/joins instead of vim's plain ones
    set ideajoin
    set idearefactormode=keep

    " ── Cyrillic langmap (mirrors lua/options.lua) ──────────────────────────
    " Run normal-mode commands without switching keyboard layout.
    set langmap=ёйцукенгшщзхъфывапролджэячсмить;`qwertyuiop[]asdfghjkl\\;'zxcvbnm,ЁЙЦУКЕНГШЩЗХЪФЫВАПРОЛДЖЭЯЧСМИТЬБЮ;~QWERTYUIOP{}ASDFGHJKL:\"ZXCVBNM<>

    " ── Basic mappings (mirrors lua/keymaps.lua) ────────────────────────────
    " Clear search highlight on <esc>
    nnoremap <esc> :nohlsearch<cr>

    " jk to leave insert mode
    inoremap jk <esc>

    " Treat wrapped lines as separate lines for j/k
    nnoremap j gj
    nnoremap k gk
    xnoremap j gj
    xnoremap k gk

    " Keep selection after indenting
    vnoremap < <gv
    vnoremap > >gv

    " Move selected lines up/down
    vnoremap <c-j> :m '>+1<cr>gv=gv
    vnoremap <c-k> :m '<-2<cr>gv=gv

    " ── Save / buffers (windows) ────────────────────────────────────────────
    nnoremap <leader>w :action SaveAll<cr>
    nnoremap <leader>q :action CloseContent<cr>
    nnoremap <leader>Q :action CloseAllEditors<cr>
    nnoremap <leader>wo :action HideAllWindows<cr>

    " Tab cycles editor tabs (buffers in nvim)
    nnoremap <Tab> :action NextTab<cr>
    nnoremap <S-Tab> :action PreviousTab<cr>
    nnoremap [b :action PreviousTab<cr>
    nnoremap ]b :action NextTab<cr>

    " ── LSP / navigation (mirrors keymaps.lua lsp_on_attach) ────────────────
    nnoremap gd :action GotoDeclaration<cr>
    nnoremap gD :action GotoTypeDeclaration<cr>
    nnoremap gi :action GotoImplementation<cr>
    nnoremap gr :action FindUsages<cr>
    nnoremap gt :action GotoTypeDeclaration<cr>
    nnoremap K :action QuickJavaDoc<cr>
    nnoremap <C-k> :action ParameterInfo<cr>
    nnoremap <leader>r :action RenameElement<cr>
    nnoremap <leader>a :action ShowIntentionActions<cr>
    nnoremap <leader>A :action ReformatCode<cr>
    nnoremap <leader>d :action ShowErrorDescription<cr>
    nnoremap [d :action GotoPreviousError<cr>
    nnoremap ]d :action GotoNextError<cr>

    " Navigate back/forward through jump history
    nnoremap [j :action Back<cr>
    nnoremap ]j :action Forward<cr>

    " ── Pickers (mirrors MiniPick mappings) ─────────────────────────────────
    nnoremap <leader>f :action GotoFile<cr>
    nnoremap <leader>/ :action FindInPath<cr>
    nnoremap <leader>b :action RecentFiles<cr>
    nnoremap <leader>S :action FileStructurePopup<cr>
    nnoremap <leader>s :action GotoSymbol<cr>

    " ── Format ──────────────────────────────────────────────────────────────
    nnoremap <leader>= :action ReformatCode<cr>
    vnoremap <leader>= :action ReformatCode<cr>

    " ── File tree / terminal ────────────────────────────────────────────────
    nnoremap <leader>n :action ActivateProjectToolWindow<cr>
    nnoremap <leader>N :action SelectInProjectView<cr>
    nnoremap <leader>c :action ActivateTerminalToolWindow<cr>

    " ── Run / Debug ─────────────────────────────────────────────────────────
    nnoremap <leader>x :action ToggleLineBreakpoint<cr>
    nnoremap <leader>R :action Run<cr>
    nnoremap <leader>D :action Debug<cr>
  '';
}
