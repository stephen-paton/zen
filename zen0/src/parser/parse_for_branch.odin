package zen0__parser

import "../shared"

// Parses the repeating arm of a `@for` (`@for name, name @in source, source @do { ... }`), each name an identifier
// (with any `@mut` before it) or a bare `_`, and each source an expression
//
// Newlines between the names and the `@in`, or between the sources and the `@do`, mean nothing (each always follows
// what comes before it), unless a blank line lies among them
//
// On an error among the names, everything up to the `@in` (or the `@do`, or the end of the line) is wrapped in an
// `_Error` node, so the sources still parse, and on one among the sources, everything up to the `@do` (or the end of
// the line), so the body still parses (a missing `@in` or `@do` is reported only if nothing before it was)
parse_for_branch :: proc(parser: ^Parser) {
    branch := start_node(parser)

    consume_next_significant_token(parser)

    is_intact := true

    for {
        is_mut := is_at(parser, ._Keyword_Mut)

        if is_mut { consume_next_significant_token(parser) }

        if is_at(parser, ._Identifier_Type) || is_at(parser, ._Identifier_Value) {
            name := start_node(parser)

            consume_next_significant_token(parser)

            _ = finish_node(parser, name, ._Name_Declared)
        }
        else if !is_mut && is_at(parser, ._Underscore) {
            discard := start_node(parser)

            consume_next_significant_token(parser)

            _ = finish_node(parser, discard, ._Discard)
        }
        else {
            if is_mut { record_expected(parser, categories = { ._Name }) }
            else { record_expected(parser, tokens = { ._Underscore }, categories = { ._Name }) }

            wrap_in_error_node_until(parser, FOR_NAME_RECOVERY)

            is_intact = false

            break
        }

        if !is_at(parser, ._Comma) { break }

        consume_next_significant_token(parser)
    }

    skip_newlines_before(parser, { ._Keyword_In })

    if is_intact && !is_at(parser, ._Keyword_In) {
        record_expected(parser, tokens = { ._Comma, ._Keyword_In })
        wrap_in_error_node_until(parser, FOR_NAME_RECOVERY)
        skip_newlines_before(parser, { ._Keyword_In })

        is_intact = false
    }

    if is_at(parser, ._Keyword_In) {
        consume_next_significant_token(parser)

        for {
            if _, _, source_is_intact := parse_expression(parser); !source_is_intact {
                wrap_in_error_node_until(parser, BEFORE_BODY_RECOVERY)

                is_intact = false

                break
            }

            if !is_at(parser, ._Comma) { break }

            consume_next_significant_token(parser)
        }
    }

    skip_newlines_before(parser, { ._Keyword_Do })

    if !is_at(parser, ._Keyword_Do) {
        if is_intact { record_expected(parser, tokens = { ._Comma, ._Keyword_Do }) }

        wrap_in_error_node_until(parser, BEFORE_BODY_RECOVERY)
    }

    if is_at(parser, ._Keyword_Do) { parse_block(parser) }

    _ = finish_node(parser, branch, ._Branch_For)
}

// Where recovery stops among a `@for`'s names (its `@in`, so the sources still parse, its `@do`, so the body still
// parses, or the end of the line)
@(private="file")
FOR_NAME_RECOVERY :: bit_set[shared.TokenKind] { ._Keyword_In, ._Keyword_Do, ._Newline }
