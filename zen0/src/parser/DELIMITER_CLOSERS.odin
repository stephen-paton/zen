package zen0__parser

import "../shared"

// The closers of delimited regions (`)`, `}` and `]`), where recovery stops in a group, and where any list ends (its
// own closer, or an enclosing one when its own is missing)
DELIMITER_CLOSERS :: bit_set[shared.TokenKind] { ._Delimiter_Closer_Paren, ._Delimiter_Closer_Brace, ._Delimiter_Closer_Bracket }
