package zen0__parser

import "../lexer"

// Where recovery stops on a line of a block (the end of the line, or the block's `}`)
BLOCK_LINE_RECOVERY :: bit_set[lexer.TokenKind] { ._Newline, ._Brace_Close }
