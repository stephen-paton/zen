package zen0__parser

import "../shared"

// Parses a block (`@block { line\n line }`), with any label before it (`$_name @block { line\n line }`), or a body
// (`@do { line\n line }`, after the header of an `@if` arm or a loop)
//
// A label not followed by what it names is an error here (a label before an `@if`, a `@loop`, a `@while` or a `@for` is
// parsed with them), and a `@do` after one is taken as the `@block` it should be, so its lines still parse
//
// Lines are separated by newlines, and blank lines mean nothing
parse_block :: proc(parser: ^Parser) -> (finished: FinishedMarker) {
    block := start_node(parser)

    kind := shared.NodeKind._Block

    if is_at(parser, ._Keyword_Do) { kind = ._Body }

    if is_at(parser, ._Comptime_Label) {
        parse_label_declared(parser)

        if !is_at(parser, ._Keyword_Block) {
            record_expected(parser, tokens = LABELLED_TOKENS)

            if !is_at(parser, ._Keyword_Do) {
                finished = finish_node(parser, block, ._Block)

                return
            }
        }
    }

    consume_next_significant_token(parser)

    if !is_at(parser, ._Delimiter_Opener_Brace) {
        record_expected(parser, tokens = { ._Delimiter_Opener_Brace })

        finished = finish_node(parser, block, kind)

        return
    }

    consume_next_significant_token(parser)

    outer_bound := enter_delimited_region(parser, is_block = true)

    outer_is_ignoring_newlines := parser.is_ignoring_newlines

    parser.is_ignoring_newlines = false

    skip_newlines(parser)

    for (get_next_significant_token_kind(parser) not_in DELIMITER_CLOSERS || is_at_ignored_closer(parser)) && !is_at(parser, ._EOF) {
        parse_line(parser)

        if (get_next_significant_token_kind(parser) in DELIMITER_CLOSERS && !is_at_ignored_closer(parser)) || is_at(parser, ._EOF) { break }

        if !is_at(parser, ._Newline) {
            record_expected(parser, tokens = { ._Newline })
            wrap_in_error_node_until(parser, BLOCK_LINE_RECOVERY)
        }

        skip_newlines(parser)
    }

    if is_at(parser, ._Delimiter_Closer_Brace) { consume_next_significant_token(parser) }

    leave_delimited_region(parser, outer_bound)

    parser.is_ignoring_newlines = outer_is_ignoring_newlines

    finished = finish_node(parser, block, kind)

    return
}
