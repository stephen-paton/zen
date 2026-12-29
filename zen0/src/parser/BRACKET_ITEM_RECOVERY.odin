package zen0__parser

import "../shared"

// Where recovery stops in a bracketed item (the next `,`, the closing `]`, or an enclosing `)` or `}` when the `]` is
// missing)
BRACKET_ITEM_RECOVERY :: bit_set[shared.TokenKind] { ._Comma, ._Bracket_Close, ._Paren_Close, ._Brace_Close }
