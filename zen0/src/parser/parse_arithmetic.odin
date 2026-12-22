package zen0__parser

// Parses an expression up to any comparison (operands joined by arithmetic operators)
//
// If something that may be either a type or a value is followed by `-`, `-%` or `-|`, the operator may be binary (the
// left is a value) or begin the value of a construction (the left is a type), and the two readings group the rest
// differently, so all of it becomes one `_Unsettled_Operators` node, its operators and operands left ungrouped for the
// checker (any grouping already closed off before that point is kept)
//
// In a condition, `@do` never begins a value (it begins the body instead)
parse_arithmetic :: proc(parser: ^Parser, in_condition: bool) -> (completed: CompletedMarker, shape: ExpressionShape, ok: bool) {
    expression := start(parser)

    unsettled: bool

    completed, shape, ok, unsettled = parse_binary(parser, 1, in_condition)

    if unsettled {
        completed = complete(parser, expression, ._Unsettled_Operators)
        shape = ._Unsettled
    }
    else { abandon(parser, expression) }

    return
}
