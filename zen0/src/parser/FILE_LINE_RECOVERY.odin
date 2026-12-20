package zen0__parser

import "../lexer"

// Where recovery stops on a line of a file (the end of the line)
FILE_LINE_RECOVERY :: bit_set[lexer.TokenKind] { ._Newline }
