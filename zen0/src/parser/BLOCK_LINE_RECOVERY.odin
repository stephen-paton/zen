package zen0__parser

import "../shared"

// Where recovery stops on a line of a block (the end of the line)
BLOCK_LINE_RECOVERY :: bit_set[shared.TokenKind] { ._Newline }
