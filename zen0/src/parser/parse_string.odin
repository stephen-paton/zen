package zen0__parser

// Parses a string (an inline string, or a run of `|"` lines), with each `@( … )` in it as an `_Interpolation`
//
// A `@raw` before an opener belongs to the string, and a missing closing `"` was reported by the lexer, so it isn't
// reported again
parse_string :: proc(parser: ^Parser) -> (completed: CompletedMarker) {
    literal := start(parser)

    for {
        if is_at(parser, ._Keyword_Raw) { bump(parser) }

        is_line := is_at(parser, ._String_Line)

        bump(parser)

        for is_at(parser, ._String_Text) || is_at(parser, ._Interpolation_Opener) {
            if is_at(parser, ._String_Text) { bump(parser) }
            else { parse_interpolation(parser) }
        }

        if !is_line {
            if is_at(parser, ._String_Closer) { bump(parser) }

            break
        }

        if !is_at(parser, ._String_Line) && !is_at(parser, ._Keyword_Raw) { break }
    }

    completed = complete(parser, literal, ._Literal_String)

    return
}
