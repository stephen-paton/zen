package zen0__parser

import "../shared"

// Where recovery stops before a body (its `@do`, so the body still parses, the end of the line, or an enclosing
// block's `}`)
BEFORE_BODY_RECOVERY :: bit_set[shared.TokenKind] { ._Keyword_Do, ._Newline, ._Delimiter_Closer_Brace }
