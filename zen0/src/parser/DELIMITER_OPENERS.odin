package zen0__parser

import "../shared"

// The openers of delimited regions (`(`, `{` and `[`)
DELIMITER_OPENERS :: bit_set[shared.TokenKind] { ._Delimiter_Opener_Paren, ._Delimiter_Opener_Brace, ._Delimiter_Opener_Bracket }
