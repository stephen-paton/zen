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
    branch := start(parser)

    bump(parser)

    ok := true

    for {
        is_mut := is_at(parser, ._Keyword_Mut)

        if is_mut { bump(parser) }

        if is_at(parser, ._Identifier_Type) || is_at(parser, ._Identifier_Value) {
            name := start(parser)

            bump(parser)

            _ = complete(parser, name, ._Name_Declared)
        }
        else if !is_mut && is_at(parser, ._Underscore) {
            discard := start(parser)

            bump(parser)

            _ = complete(parser, discard, ._Discard)
        }
        else {
            if is_mut { record_expected(parser, categories = { ._Name }) }
            else { record_expected(parser, tokens = { ._Underscore }, categories = { ._Name }) }

            recover(parser, FOR_NAME_RECOVERY)

            ok = false

            break
        }

        if !is_at(parser, ._Comma) { break }

        bump(parser)
    }

    skip_newlines_before(parser, { ._Keyword_In })

    if ok && !is_at(parser, ._Keyword_In) {
        record_expected(parser, tokens = { ._Comma, ._Keyword_In })
        recover(parser, FOR_NAME_RECOVERY)
        skip_newlines_before(parser, { ._Keyword_In })

        ok = false
    }

    if is_at(parser, ._Keyword_In) {
        bump(parser)

        for {
            if _, _, source_ok := parse_expression(parser); !source_ok {
                recover(parser, BEFORE_BODY_RECOVERY)

                ok = false

                break
            }

            if !is_at(parser, ._Comma) { break }

            bump(parser)
        }
    }

    skip_newlines_before(parser, { ._Keyword_Do })

    if !is_at(parser, ._Keyword_Do) {
        if ok { record_expected(parser, tokens = { ._Comma, ._Keyword_Do }) }

        recover(parser, BEFORE_BODY_RECOVERY)
    }

    if is_at(parser, ._Keyword_Do) { parse_block(parser) }

    _ = complete(parser, branch, ._Branch_For)
}

// Where recovery stops among a `@for`'s names (its `@in`, so the sources still parse, its `@do`, so the body still
// parses, or the end of the line)
@(private="file")
FOR_NAME_RECOVERY :: bit_set[shared.TokenKind] { ._Keyword_In, ._Keyword_Do, ._Newline }
