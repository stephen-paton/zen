package zen0__parser

import "../shared"

// Where recovery stops on a line of a file (the end of the line)
FILE_LINE_RECOVERY :: bit_set[shared.TokenKind] { ._Newline }
