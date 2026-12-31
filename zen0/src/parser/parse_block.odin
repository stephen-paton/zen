package zen0__parser

import "../shared"

// Parses a block (`@block { line\n line }`), with any label before it (`$_name @block { line\n line }`), or a body
// (`@do { line\n line }`, after the header of an `@if` arm or a loop)
//
// A label not followed by what it names is an error here (a label before an `@if`, a `@loop`, a `@while` or a `@for` is
// parsed with them), and a `@do` after one is taken as the `@block` it should be, so its lines still parse
//
// Lines are separated by newlines, and blank lines mean nothing
parse_block :: proc(parser: ^Parser) -> (completed: CompletedMarker) {
    block := start(parser)

    kind := shared.NodeKind._Block

    if at(parser, ._Keyword_Do) { kind = ._Body }

    if at(parser, ._Comptime_Label) {
        parse_label_declared(parser)

        if !at(parser, ._Keyword_Block) {
            error_expected(parser, tokens = LABELLED_TOKENS)

            if !at(parser, ._Keyword_Do) {
                completed = complete(parser, block, ._Block)

                return
            }
        }
    }

    bump(parser)

    if !at(parser, ._Delimiter_Opener_Brace) {
        error_expected(parser, tokens = { ._Delimiter_Opener_Brace })

        completed = complete(parser, block, kind)

        return
    }

    bump(parser)

    outer_bound := enter_delimited(parser, is_block = true)

    outer_is_newline_blind := parser.is_newline_blind

    parser.is_newline_blind = false

    skip_newlines(parser)

    for (current(parser) not_in DELIMITER_CLOSERS || is_at_ignored_closer(parser)) && !at(parser, ._EOF) {
        parse_line(parser)

        if (current(parser) in DELIMITER_CLOSERS && !is_at_ignored_closer(parser)) || at(parser, ._EOF) { break }

        if !at(parser, ._Newline) {
            error_expected(parser, tokens = { ._Newline })
            recover(parser, BLOCK_LINE_RECOVERY)
        }

        skip_newlines(parser)
    }

    if at(parser, ._Delimiter_Closer_Brace) { bump(parser) }

    leave_delimited(parser, outer_bound)

    parser.is_newline_blind = outer_is_newline_blind

    completed = complete(parser, block, kind)

    return
}
