package zen0__parser

import "../shared"

// The operators that make a range (`..`, `..<` and `..=`)
RANGE_OPERATORS :: bit_set[shared.TokenKind] { ._Dot_Dot, ._Dot_Dot_LessThan, ._Dot_Dot_Equals }
