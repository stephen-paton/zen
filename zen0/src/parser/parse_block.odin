package zen0__parser

// Parses a block (`@do { line\n line }`), with any label before it (`$_name @do { line\n line }`)
//
// Newlines between a label and its `@do` mean nothing (a label is always followed by its block), unless a blank line
// lies among them
//
// Lines are separated by newlines, and blank lines mean nothing
parse_block :: proc(parser: ^Parser) -> (completed: CompletedMarker) {
    block := start(parser)

    if at(parser, ._Comptime_Label) {
        label := start(parser)

        bump(parser)

        _ = complete(parser, label, ._Label_Declared)

        offset := 0

        for peek(parser, offset) == ._Newline { offset += 1 }

        if peek(parser, offset) == ._Keyword_Do && !is_blank_line_ahead(parser, offset) { skip_newlines(parser) }

        if !at(parser, ._Keyword_Do) {
            error_expected(parser, tokens = { ._Keyword_Do })

            completed = complete(parser, block, ._Block)

            return
        }
    }

    bump(parser)

    if !at(parser, ._Brace_Open) {
        error_expected(parser, tokens = { ._Brace_Open })

        completed = complete(parser, block, ._Block)

        return
    }

    bump(parser)

    outer_is_newline_blind := parser.is_newline_blind

    parser.is_newline_blind = false

    skip_newlines(parser)

    for !at(parser, ._Brace_Close) && !at(parser, ._EOF) {
        parse_line(parser)

        if at(parser, ._Brace_Close) || at(parser, ._EOF) { break }

        if !at(parser, ._Newline) {
            error_expected(parser, tokens = { ._Newline })
            recover(parser, BLOCK_LINE_RECOVERY)
        }

        skip_newlines(parser)
    }

    if at(parser, ._Brace_Close) { bump(parser) }
    else { error_expected(parser, tokens = { ._Brace_Close }) }

    parser.is_newline_blind = outer_is_newline_blind

    completed = complete(parser, block, ._Block)

    return
}
