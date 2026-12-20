package zen0__parser

// Parse a name (an identifier or `@`), a bare `_`, a brace literal, a block or an `@if`
//
// A bare `_` is completed as `_Unsettled_Blank` (and settled by `settle_blank` where its role is known)
//
// Reports an error without consuming anything if the next token cannot begin an expression
parse_primary :: proc(parser: ^Parser) -> (completed: CompletedMarker, is_type: bool, ok: bool) {
    if at(parser, ._Brace_Open) {
        completed = parse_brace_literal(parser)
        ok = true

        return
    }

    if at(parser, ._Keyword_Do) {
        completed = parse_block(parser)
        ok = true

        return
    }

    if at(parser, ._Keyword_If) {
        completed = parse_if(parser)
        ok = true

        return
    }

    if !is_expression_start(current(parser)) {
        error(parser, Problem_Expected { categories = { ._Expression } })

        return
    }

    is_type = at(parser, ._Identifier_Type)

    kind := NodeKind._Name_Referenced

    if at(parser, ._Underscore) { kind = ._Unsettled_Blank }

    name := start(parser)

    bump(parser)

    completed = complete(parser, name, kind)
    ok = true

    return
}
