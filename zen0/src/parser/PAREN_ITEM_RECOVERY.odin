package zen0__parser

import "../lexer"

// Where recovery stops in a parenthesised item (the next `,`, the closing `)`, or an enclosing `}` or `]` when the `)` is missing)
PAREN_ITEM_RECOVERY :: bit_set[lexer.TokenKind] { ._Comma, ._Paren_Close, ._Brace_Close, ._Bracket_Close }
