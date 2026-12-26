package zen0__parser

// Parses an expression
//
// Tightest first, an expression is arithmetic (with any constructions), then `!`, then comparisons, then `@and`, then
// `@or`
//
// In a condition, `@do` or a label never begins a value (it begins the body instead)
parse_expression :: proc(parser: ^Parser, in_condition := false) -> (completed: CompletedMarker, shape: ExpressionShape, ok: bool) {
    completed, shape, ok = parse_logic(parser, 1, in_condition)

    return
}
