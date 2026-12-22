package zen0__parser

import "../shared"

// The operators that make a line a compound assignment (`target += value`)
COMPOUND_ASSIGNMENT_OPERATORS :: bit_set[shared.TokenKind] {
    ._Plus_Equals, ._Plus_Percent_Equals, ._Plus_Pipe_Equals,
    ._Minus_Equals, ._Minus_Percent_Equals, ._Minus_Pipe_Equals,
    ._Star_Equals, ._Star_Percent_Equals, ._Star_Pipe_Equals,
    ._Star_Star_Equals, ._Star_Star_Percent_Equals, ._Star_Star_Pipe_Equals,
    ._Slash_Equals, ._Slash_Percent_Equals, ._Slash_Pipe_Equals,
    ._Slash_Slash_Equals, ._Slash_Slash_Percent_Equals, ._Slash_Slash_Pipe_Equals,
    ._Percent_Equals, ._Percent_Percent_Equals,
}
