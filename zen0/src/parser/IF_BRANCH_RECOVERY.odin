package zen0__parser

import "../shared"

// Where recovery stops in an `@if` branch (its `@do` or label, so the block still parses, or the end of the line)
IF_BRANCH_RECOVERY :: bit_set[shared.TokenKind] { ._Keyword_Do, ._Comptime_Label, ._Newline, ._Brace_Close }
