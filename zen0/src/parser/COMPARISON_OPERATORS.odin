package zen0__parser

import "../shared"

// The operators that compare their operands (`==`, `!=`, `<`, `<=`, `>` and `>=`)
COMPARISON_OPERATORS :: bit_set[shared.TokenKind] { ._Equals_Equals, ._Bang_Equals, ._LessThan, ._LessThan_Equals, ._GreaterThan, ._GreaterThan_Equals }
