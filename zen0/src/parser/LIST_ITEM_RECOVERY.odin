package zen0__parser

import "../shared"

// Where recovery stops in a list item (the next `,`)
LIST_ITEM_RECOVERY :: bit_set[shared.TokenKind] { ._Comma }
