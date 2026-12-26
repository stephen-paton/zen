package zen0__parser

// Parses a block (`@do { line\n line }`), with any label before it (`$_name @do { line\n line }`)
//
// A label not followed by what it names is an error here (a label before an `@if`, a `@loop` or a `@while` is parsed
// with them)
//
// Lines are separated by newlines, and blank lines mean nothing
parse_block :: proc(parser: ^Parser) -> (completed: CompletedMarker) {
    block := start(parser)

    if at(parser, ._Comptime_Label) {
        parse_label_declared(parser)

        if !at(parser, ._Keyword_Do) {
            error_expected(parser, tokens = LABELLED_TOKENS)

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
