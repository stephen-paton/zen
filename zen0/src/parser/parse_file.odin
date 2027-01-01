package zen0__parser

import "../shared"

// Parses a whole file (declarations, one per line, with any number of blank lines around them)
parse_file :: proc(parser: ^Parser) -> (completed: CompletedMarker) {
    file := start(parser)

    skip_newlines(parser)

    for !is_at(parser, ._EOF) {
        if is_at(parser, ._Keyword_Mut) || is_at(parser, ._Identifier_Type) || is_at(parser, ._Identifier_Value) { parse_declaration(parser, FILE_LINE_RECOVERY) }
        else {
            record_expected(parser, categories = { ._Declaration })
            recover(parser, FILE_LINE_RECOVERY)
        }

        if !is_at(parser, ._Newline) && !is_at(parser, ._EOF) {
            record_expected(parser, tokens = { ._Newline })
            recover(parser, FILE_LINE_RECOVERY)
        }

        skip_newlines(parser)
    }

    completed = complete(parser, file, ._File)

    return
}

// Where recovery stops on a line of a file (the end of the line)
@(private="file")
FILE_LINE_RECOVERY :: bit_set[shared.TokenKind] { ._Newline }
