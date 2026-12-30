package zen0__parser

import "../shared"

// Where recovery stops past an expression nested too deeply (the end of the line, or a `,`, so the list items after
// it still parse)
NESTING_RECOVERY :: bit_set[shared.TokenKind] { ._Newline, ._Comma }
