package zen0__parser

import "../shared"

// What a label can stand before (a block, an `@if` chain or a loop)
LABELLED_TOKENS :: bit_set[shared.TokenKind] { ._Keyword_Block, ._Keyword_If, ._Keyword_Loop, ._Keyword_While, ._Keyword_For }
