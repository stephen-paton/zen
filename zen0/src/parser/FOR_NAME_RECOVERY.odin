package zen0__parser

import "../shared"

// Where recovery stops among a `@for`'s names (its `@in`, so the sources still parse, its `@do`, so the body still
// parses, or the end of the line)
FOR_NAME_RECOVERY :: bit_set[shared.TokenKind] { ._Keyword_In, ._Keyword_Do, ._Newline, ._Delimiter_Closer_Brace }
