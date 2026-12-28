package zen0__parser

import "../shared"

// The tokens that join what comes before them to what comes after (`..` included, though it takes nothing after it), so
// a line that starts with one continues the line before it
INFIX_TOKENS :: bit_set[shared.TokenKind] {
    ._Plus, ._Plus_Percent, ._Plus_Pipe,
    ._Minus, ._Minus_Percent, ._Minus_Pipe,
    ._Star, ._Star_Percent, ._Star_Pipe,
    ._Star_Star, ._Star_Star_Percent, ._Star_Star_Pipe,
    ._Slash, ._Slash_Percent, ._Slash_Pipe,
    ._Slash_Slash, ._Slash_Slash_Percent, ._Slash_Slash_Pipe,
    ._Percent, ._Percent_Percent,
    ._Plus_Equals, ._Plus_Percent_Equals, ._Plus_Pipe_Equals,
    ._Minus_Equals, ._Minus_Percent_Equals, ._Minus_Pipe_Equals,
    ._Star_Equals, ._Star_Percent_Equals, ._Star_Pipe_Equals,
    ._Star_Star_Equals, ._Star_Star_Percent_Equals, ._Star_Star_Pipe_Equals,
    ._Slash_Equals, ._Slash_Percent_Equals, ._Slash_Pipe_Equals,
    ._Slash_Slash_Equals, ._Slash_Slash_Percent_Equals, ._Slash_Slash_Pipe_Equals,
    ._Percent_Equals, ._Percent_Percent_Equals,
    ._Equals_Equals, ._Bang_Equals, ._LessThan, ._LessThan_Equals, ._GreaterThan, ._GreaterThan_Equals,
    ._Keyword_And, ._Keyword_Or,
    ._Dot_Dot, ._Dot_Dot_LessThan, ._Dot_Dot_Equals,
    ._Dot, ._Equals, ._Colon, ._Comma,
}
