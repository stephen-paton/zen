package zen0__parser

import "../lexer"

// Where recovery stops in a group (its `)`, or an enclosing `}` or `]` when the `)` is missing)
GROUP_RECOVERY :: bit_set[lexer.TokenKind] { ._Paren_Close, ._Brace_Close, ._Bracket_Close }
