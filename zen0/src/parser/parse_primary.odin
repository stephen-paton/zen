package zen0__parser

import "../shared"

// Parses a name (an identifier or `@`), a bare `_`, a number, a string, a signature or a procedure literal, a group, a
// brace literal, a block, an `@if` chain or a loop (each with any label before it)
//
// A `(` opens a signature (and any procedure literal it begins) when what follows it says so (see
// `is_procedure_literal_ahead`), and a group otherwise
//
// A range operator begins an expression but not a primary (a range is never an operand of arithmetic), so it is
// reported here like anything else that can't begin one
//
// A bare `_` is finished as `_Unsettled_Blank` (and settled by `settle_blank` where its role is known)
//
// Reports an error without consuming anything if the next token cannot begin an expression
parse_primary :: proc(parser: ^Parser) -> (finished: FinishedMarker, shape: ExpressionShape, is_intact: bool) {
    if is_at(parser, ._Delimiter_Opener_Paren) && is_procedure_literal_ahead(parser) {
        finished = parse_procedure_literal(parser)
        shape = ._Value
        is_intact = true

        return
    }

    if is_at(parser, ._Delimiter_Opener_Paren) {
        finished, shape = parse_group(parser)
        is_intact = true

        return
    }

    if is_at(parser, ._Number) {
        literal := start_node(parser)

        consume_next_significant_token(parser)

        finished = finish_node(parser, literal, ._Literal_Number)
        shape = ._Value
        is_intact = true

        return
    }

    if is_at(parser, ._String_Opener) || is_at(parser, ._String_Line) || is_at(parser, ._Keyword_Raw) {
        finished = parse_string(parser)
        shape = ._Value
        is_intact = true

        return
    }

    if is_at(parser, ._Delimiter_Opener_Brace) {
        finished = parse_brace_literal(parser)
        shape = ._Value
        is_intact = true

        return
    }

    labelled := get_next_significant_token_kind(parser)

    if labelled == ._Comptime_Label { labelled = find_labelled_kind(parser, 1) }

    if labelled == ._Keyword_If || labelled == ._Keyword_While || labelled == ._Keyword_For {
        finished = parse_if(parser)
        shape = ._Unsettled
        is_intact = true

        return
    }

    if labelled == ._Keyword_Loop {
        finished = parse_loop(parser)
        shape = ._Unsettled
        is_intact = true

        return
    }

    if is_at(parser, ._Keyword_Block) || is_at(parser, ._Comptime_Label) {
        finished = parse_block(parser)
        shape = ._Unsettled
        is_intact = true

        return
    }

    if !is_expression_start(get_next_significant_token_kind(parser)) || get_next_significant_token_kind(parser) in RANGE_OPERATORS {
        record_expected(parser, categories = { ._Expression })

        return
    }

    shape = ._Value

    if is_at(parser, ._Identifier_Type) { shape = ._Type }

    kind := shared.NodeKind._Name_Referenced

    if is_at(parser, ._Underscore) { kind = ._Unsettled_Blank }

    name := start_node(parser)

    consume_next_significant_token(parser)

    finished = finish_node(parser, name, kind)
    is_intact = true

    return
}

// Returns whether the `(` at the parser's position opens a signature (and any procedure literal it begins) rather than
// a group, which it does when the next significant token past it (and past any newlines) is `)` or `@mut`, or a name
// followed by `:`
//
// None of those can begin a group (a group holds one expression, and `name :` only ever begins a declaration)
@(private="file")
is_procedure_literal_ahead :: proc(parser: ^Parser) -> (is: bool) {
    offset := 1

    for peek(parser, offset) == ._Newline { offset += 1 }

    next := peek(parser, offset)

    if next == ._Delimiter_Closer_Paren || next == ._Keyword_Mut {
        is = true

        return
    }

    is_name := next == ._Identifier_Type || next == ._Identifier_Value

    is = is_name && peek(parser, offset + 1) == ._Colon

    return
}
