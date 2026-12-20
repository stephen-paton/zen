package zen0__parser

import "../lexer"

// Where recovery stops in a brace literal item (the next `,`, or the literal's `}`)
BRACE_ITEM_RECOVERY :: bit_set[lexer.TokenKind] { ._Comma, ._Brace_Close }
