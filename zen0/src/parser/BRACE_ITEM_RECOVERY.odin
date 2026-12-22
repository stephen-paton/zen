package zen0__parser

import "../shared"

// Where recovery stops in a brace literal item (the next `,`, the literal's `}`, or an enclosing `)` or `]` when the
// `}` is missing)
BRACE_ITEM_RECOVERY :: bit_set[shared.TokenKind] { ._Comma, ._Brace_Close, ._Paren_Close, ._Bracket_Close }
