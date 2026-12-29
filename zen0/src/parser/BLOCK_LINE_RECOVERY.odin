package zen0__parser

import "../shared"

// Where recovery stops on a line of a block (the end of the line, or the block's `}`)
BLOCK_LINE_RECOVERY :: bit_set[shared.TokenKind] { ._Newline, ._Delimiter_Closer_Brace }
