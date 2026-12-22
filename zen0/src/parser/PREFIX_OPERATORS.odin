package zen0__parser

import "../shared"

// The operators that can begin an expression (`-a`, `-%a` and `-|a`)
PREFIX_OPERATORS :: bit_set[shared.TokenKind] { ._Minus, ._Minus_Percent, ._Minus_Pipe }
