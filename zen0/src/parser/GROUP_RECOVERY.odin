package zen0__parser

import "../shared"

// Where recovery stops in a group (its `)`, or an enclosing `}` or `]` when the `)` is missing)
GROUP_RECOVERY :: bit_set[shared.TokenKind] { ._Paren_Close, ._Brace_Close, ._Bracket_Close }
