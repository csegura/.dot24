" Markdown highlight overrides, ported from py-hiz's atom-one-dark theme
" (~/prj/RH/py-hiz/src/py_hiz/themes/atom_one_dark.py), mapped onto the
" scopes py-hiz's markdown grammar assigns
" (~/prj/RH/py-hiz/src/py_hiz/languages/markdown.py):
"   # -> section, ## -> section2, ### -> section3 (also #### - ######)
"   **bold**/__bold__ -> strong, *italic*/_italic_ -> emphasis
"   `code`/```fences``` -> code, ![img](..) -> image, [link](..) -> link
"   - bullet/1. numbered -> bullet, > quote -> quote, |table| -> table
" Loaded automatically after syntax/markdown.vim and the colorscheme.

hi markdownH1 guifg=#e3e34d ctermfg=227 gui=bold cterm=bold
hi markdownH2 guifg=#dddd22 ctermfg=226 gui=bold cterm=bold
hi markdownH3 guifg=#b5b51c ctermfg=184 gui=bold cterm=bold
hi! link markdownH4 markdownH3
hi! link markdownH5 markdownH3
hi! link markdownH6 markdownH3
hi! link markdownHeadingDelimiter markdownH1
hi! link markdownHeadingRule markdownH1

hi markdownBold guifg=#ffaf00 ctermfg=220 gui=bold cterm=bold
hi markdownItalic guifg=#56b6c2 ctermfg=80 gui=italic cterm=italic
hi markdownBoldItalic guifg=#ffaf00 ctermfg=220 gui=bold,italic cterm=bold,italic

hi markdownCode guifg=#87afaf ctermfg=116
hi! link markdownCodeBlock markdownCode
hi! link markdownCodeDelimiter markdownCode

hi markdownLinkText guifg=#61afef ctermfg=81 gui=underline cterm=underline
hi! link markdownUrl markdownLinkText
hi! link markdownAutomaticLink markdownLinkText
hi! link markdownLinkDelimiter Delimiter
hi! link markdownLinkTextDelimiter Delimiter
hi markdownLinkImg guifg=#c678dd ctermfg=177 gui=bold,underline cterm=bold,underline

hi markdownListMarker guifg=#ffffff ctermfg=231
hi! link markdownOrderedListMarker markdownListMarker
hi! link markdownRule markdownListMarker

hi markdownBlockquote guifg=#ffaf00 ctermfg=220 gui=bold cterm=bold
