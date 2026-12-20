package zen0__parser

import "../shared"

// Parse a whole file (declarations, one per line, with any number of blank lines around them)
parse_file :: proc(parser: ^Parser) -> (completed: CompletedMarker) {
    file := start(parser)

    skip_newlines(parser)

    for !at(parser, ._EOF) {
        if at(parser, ._Keyword_Mut) || at(parser, ._Identifier_Type) || at(parser, ._Identifier_Value) { parse_declaration(parser, FILE_LINE_RECOVERY) }
        else {
            error(parser, shared.Problem_Expected { categories = { ._Declaration } })
            recover(parser, FILE_LINE_RECOVERY)
        }

        if !at(parser, ._Newline) && !at(parser, ._EOF) {
            error(parser, shared.Problem_Expected { tokens = { ._Newline } })
            recover(parser, FILE_LINE_RECOVERY)
        }

        skip_newlines(parser)
    }

    completed = complete(parser, file, ._File)

    return
}
