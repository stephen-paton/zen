package zen0__parser

// Parses an expression
//
// Tightest first, an expression is arithmetic (with any constructions), then `!`, then ranges, then comparisons, then
// `@and`, then `@or`
parse_expression :: proc(parser: ^Parser) -> (completed: CompletedMarker, shape: ExpressionShape, ok: bool) {
    completed, shape, ok = parse_logic(parser, 1)

    return
}
