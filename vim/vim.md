# Vim Configuration Manual

Source: `~/.dotfiles/vim/vimrc` (loaded as `~/.vimrc`). Leader key: `,`.

## Files

| Path | Purpose |
|------|---------|
| `vim/vimrc` | Main configuration. |
| `vim/colors/` | Custom colorscheme `romheat` (applied with `silent! colorscheme romheat`). |
| `vim/after/syntax/markdown.vim` | Markdown highlight overrides ported from py-hiz `atom_one_dark`. |
| `~/.vimrc.bundles` | Optional plugin list, sourced if readable. |
| `~/.vimrc.local` | Optional machine-local overrides, sourced near the end. |
| `~/.fzf` | fzf checkout added to `runtimepath` when the directory exists. |

## Core Behavior

| Setting | Effect |
|---------|--------|
| `encoding=utf-8` | UTF-8 internally and in the terminal. |
| `nocompatible` | Vim mode instead of Vi mode. |
| `backspace=indent,eol,start` | Backspace works across indent, line breaks and insert start. |
| `ruler`, `showcmd` | Cursor position and pending command displayed. |
| `incsearch`, `hlsearch` | Incremental search with highlighting. |
| `ignorecase`, `smartcase` | Case-insensitive unless the pattern contains uppercase. |
| `autowrite` | Writes the buffer before commands such as `:make`. |
| `autoread` | Reloads files changed outside Vim. |
| `hidden` | Buffers can be abandoned without saving. |
| `nobackup`, `noswapfile`, `nowritebackup` | No backup or swap files (Git is the safety net). |
| `undofile`, `undodir=~/.vim/undo` | Persistent undo across sessions; the directory is created on startup. |
| `nomodeline`, `modelines=0` | Modelines disabled for security. |
| `belloff=all` | No error bells. |
| `nospell` | Spell check off by default. |
| `history=1000` | Command history length. |
| `ffs=unix,mac,dos` | File format detection order. |
| `path+=**` | `:find` and `gf` search recursively under the current directory. |
| `nojoinspaces` | `J` inserts one space after punctuation. |
| `clipboard=unnamedplus` | Yank and paste use the system clipboard. |
| `foldenable` | Folding enabled. |
| `mousehide` | Pointer hidden while typing. |
| `showmatch` | Briefly jumps to the matching bracket. |
| `timeout timeoutlen=1000 ttimeoutlen=500` | Mapping timeout 1 s, key code timeout 0.5 s. |
| `t_Co=256` | Forced when `$TERM` is `xterm-256color`. |

## Display

| Setting | Effect |
|---------|--------|
| `number` + `relativenumber` | Hybrid line numbers. |
| `scrolloff=8` | Eight lines of context above and below the cursor. |
| `sidescrolloff=10`, `sidescroll=1` | Horizontal scrolling by one column with 10 columns of margin. |
| `background=dark` | Dark background. |
| `cursorline` | On at startup; then only in the active window (`WinEnter` / `WinLeave`). |
| `splitbelow`, `splitright` | New splits open below and to the right. |
| `syntax on` | Enabled when the terminal has colors. |

## Indentation

| Setting | Value |
|---------|-------|
| `tabstop`, `shiftwidth`, `softtabstop` | 2 |
| `expandtab` | On |

Filetype overrides:

| Filetype | Setting |
|----------|---------|
| `make` | `ts=8 sts=8 sw=8 noexpandtab` |
| `yaml` | 2 spaces, expandtab |
| `*.py` | 2 spaces, expandtab |
| `markdown` | `textwidth=100` |

## Key Mappings

### General

| Key | Mode | Action |
|-----|------|--------|
| `jj` | Insert | Leave insert mode. |
| `<F2>` | Any | Toggle paste mode. |
| `,i` | Normal | Toggle `list` (invisible characters). |
| `,/` | Normal | Clear search highlighting. |
| `,ev` | Normal | Open `$MYVIMRC` in a new tab. |
| `,V` | Normal | Reload `~/.vimrc` and redetect filetype. |
| `,r` | Normal | Start `:RunInInteractiveShell `. |
| `,o` | Visual | Run the selected lines in `bash` (`:w !bash`). |
| `\` | Normal | Reverse-find (`,` is the leader); same as the default `,` motion. |
| `_$` | Normal | Strip trailing whitespace in the file (cursor and search preserved). |
| `_=` | Normal | Reindent the whole file (cursor and search preserved). |
| `:Sw` | Command | Save the file with `sudo tee`. |

### Windows and buffers

| Key | Action |
|-----|--------|
| `Ctrl-h/j/k/l` | Move to the left/lower/upper/right split. |
| `,w` / `,W` | Next / previous split. |
| `,v` | Vertical split and focus it. |
| `,h` | Horizontal split and focus it. |
| `gn` / `gp` | Next / previous buffer. |
| `gd` | Delete the buffer. |

### Moving lines

| Key | Mode | Action |
|-----|------|--------|
| `,j` / `,k` | Normal | Move line down / up. |
| `J` / `K` | Visual | Move selection down / up and reselect (replaces `J` join). |

`Ctrl-j` / `Ctrl-k` are reserved for split navigation. `Alt` combinations are avoided because they are unreliable in Windows Terminal under WSL.

### Jumplist motion

Vim records the cursor position before every jump (`G`, `gg`, `/`, `n`, `%`, `{`, `}`, `` ` ``, `'`, tag and buffer jumps) in the jumplist. `Ctrl-o` moves back to the previous position and `Ctrl-i` moves forward again; `:jumps` lists the entries. In a terminal, `Ctrl-i` sends the same byte as `Tab`, so mapping `Tab` disables forward jumps. `Tab` is therefore left unmapped in Normal mode, and split cycling uses `,w` / `,W`.

### Completion

| Key | Mode | Action |
|-----|------|--------|
| `Tab` | Insert | Insert a tab at line start or after non-keyword; otherwise complete backward (`Ctrl-p`). |
| `Shift-Tab` | Insert | Complete forward (`Ctrl-n`). |

`wildmode=list:longest,list:full` governs command-line completion.

### fzf

The mappings are defined on `VimEnter`, and only when `:Files` exists, so Vim starts cleanly without `~/.fzf` or fzf.vim.

| Key | Command |
|-----|---------|
| `,f` | `:Files` |
| `,b` | `:Buffers` |
| `,rg` | `:Rg` |
| `,gc` | `:Commits` |
| `,gf` | `:GFiles?` |
| `,l` | `:BLines` |

Layout: bottom split at 40%. Inside fzf: `Ctrl-t` opens a tab, `Ctrl-x` a horizontal split, `Alt-v` a vertical split.

### Leader commands

`<Leader>` is `,`. Type the leader, then the keys in the table, within `timeoutlen` (500 ms) of each other.

| Keys | Mode | Command | What it does |
|------|------|---------|--------------|
| `,f` | Normal | `:Files` | Fuzzy-find a file under the current directory and open it. Requires fzf.vim. |
| `,b` | Normal | `:Buffers` | Fuzzy-pick among open buffers. Requires fzf.vim. |
| `,rg` | Normal | `:Rg` | Search file contents with ripgrep and jump to a match. Requires fzf.vim and `rg`. |
| `,gc` | Normal | `:Commits` | Browse the Git log of the repository. Requires fzf.vim. |
| `,gf` | Normal | `:GFiles?` | List files with uncommitted Git changes (`git status`). Requires fzf.vim. |
| `,l` | Normal | `:BLines` | Fuzzy-search the lines of the current buffer. Requires fzf.vim. |
| `,w` | Normal | `<C-w>w` | Move to the next split, wrapping around. |
| `,W` | Normal | `<C-w>W` | Move to the previous split, wrapping around. |
| `,v` | Normal | `<C-w>v<C-w>l` | Open a vertical split and move into the new window. |
| `,h` | Normal | `<C-w>s<C-w>j` | Open a horizontal split and move into the new window. |
| `,j` | Normal | `:m .+1` then `==` | Move the current line down and reindent it. |
| `,k` | Normal | `:m .-2` then `==` | Move the current line up and reindent it. |
| `,i` | Normal | `:set list!` | Toggle display of tabs, trailing spaces and other invisible characters. |
| `,/` | Normal | `:nohlsearch` | Clear the current search highlighting until the next search. |
| `,ev` | Normal | `:tabedit $MYVIMRC` | Open the vimrc in a new tab. |
| `,V` | Normal | `:source ~/.vimrc` | Reload the vimrc, redetect the filetype and print `vimrc reloaded`. |
| `,r` | Normal | `:RunInInteractiveShell ` | Prefill the command line to run a command in an interactive shell. Defined only when the command exists (external bundle). |
| `,o` | Visual | `:w !bash` | Pipe the selected lines to `bash` and show the output. The explicit selection is the confirmation step. |

Notes:

- `,r` and `,rg` share a prefix, so `,r` fires after the 500 ms timeout unless `g` follows.
- The fzf mappings are absent when fzf.vim is not installed.
- All leader mappings are non-recursive and Normal-mode, except `,o`.
- `,` is also Vim's reverse-find motion; that motion is available on `\`.

## Autocommands

All autocommands live in named augroups (`focus_save`, `cursorline_active`, `vimrc_reload`, `fzf_mappings`, `ft_settings`, `ui`), each starting with `autocmd!`, so re-sourcing the vimrc does not duplicate them.

| Trigger | Action |
|---------|--------|
| `FocusLost` | `silent! wall` writes all buffers, ignoring unnamed and read-only ones. |
| `bufwritepost .vimrc` | Sources `$MYVIMRC`. |
| `COMMIT_EDITMSG` | Spell check (`en_us`) and start in insert mode. |
| `*.md`, `*.mkd`, `*.markdown` | Filetype markdown; `FileType markdown` sets `setlocal spell spelllang=en_us tw=100`. |
| `*.rss`, `*.atom` | Filetype xml. |
| `Gemfile`, `Guardfile`, `Thorfile`, `config.ru`, `Vagrantfile`, `Berksfile` | Filetype ruby. |
| `Rakefile`, `*.rake` | Filetype rake with ruby syntax. |
| `InsertEnter` / `InsertLeave` | Status line color: purple in insert, cyan otherwise. |

## Status Line

Left to right: buffer number, file path with flags (`%m%r%h%w`), filetype, encoding and file format, then on the right column, line/total (percent) and the current mode in upper case. Mode names come from `g:currentmode`; colors from `User1`..`User3`. `noshowmode` hides the default mode message; `laststatus=2` keeps the bar always visible.

## Markdown Highlighting

`after/syntax/markdown.vim` recolors headings (yellow shades), bold (orange), italic (cyan), code (teal), links (blue, underlined), images (purple), list markers (white) and blockquotes (orange).

## Improvements

Ordered by impact. Former items 1 to 19 are fixed in `vimrc`; numbering starts at 20.

### Missing settings worth adding

| Setting | Reason |
|---------|--------|
| `filetype plugin indent on` | Only `filetype on` is set, so ftplugin and indent scripts are not loaded. |
| `set wildmenu` | Enhanced command-line completion menu. |
| `set autoindent smartindent` or rely on `indent on` | Predictable indentation. |
| `set updatetime=250` | Faster `CursorHold` and gitgutter-style plugins. |
| `set mouse=a` | Optional; `mousehide` implies the mouse is otherwise unused. |
| `set foldmethod=indent foldlevelstart=99` | `foldenable` currently has no method, so folds do nothing. |
| `set signcolumn=yes` | Prevents layout shift with linters and git signs. |
| `set lazyredraw` or `ttyfast` | Smoother macros and large files. |
| `set nowrap` or `linebreak` | Explicit wrapping policy for non-Markdown files. |
| `set listchars=tab:▸\ ,trail:·,nbsp:␣` | Makes `,i` useful. |

### Structure

17. **Split the file.** Move status line, autocommands and mappings into `vim/plugin/` or `vim/config/*.vim` files sourced from `vimrc`, matching the single-responsibility style used elsewhere in the dotfiles.
20. **Clipboard on WSL.** `clipboard=unnamedplus` requires `+clipboard`. Verify with `vim --version | rg clipboard`; if absent, use `win32yank.exe` or `clip.exe` via a `TextYankPost` autocommand.
21. **Move machine-specific values** (paths such as `~/.fzf`) behind `~/.vimrc.local` and keep the tracked file portable.
22. **Add a plugin manager section.** `~/.vimrc.bundles` is untracked; track a `bundles` file in the dotfiles or move to native `packpath` with `pack/*/start`.
23. **Lint the config** with `vint` (`uvx vint vimrc`) as part of dotfile checks.
