package zen0__parser

// Parses an operand followed by any number of binary operators that bind at least as tightly as `min_power`, each with
// the operand after it
//
// `**` groups from the right and every other operator from the left
//
// Each operation is completed only once its right side is parsed, so an unsettled right side (see `parse_arithmetic`)
// leaves it ungrouped
parse_binary :: proc(parser: ^Parser, min_power: int, in_condition: bool) -> (completed: CompletedMarker, shape: ExpressionShape, ok: bool, unsettled: bool) {
    completed, shape, ok, unsettled = parse_prefix(parser, in_condition)

    if !ok || unsettled { return }

    for {
        operator := current(parser)
        power := binding_power(operator)

        if power == 0 || power < min_power { break }

        bump(parser)

        right_min_power := power + 1

        if power == POWER_BINDING { right_min_power = power }

        _, _, right_ok, right_unsettled := parse_binary(parser, right_min_power, in_condition)

        if right_unsettled {
            ok = right_ok
            unsettled = true

            return
        }

        operation := precede(parser, completed)

        completed = complete(parser, operation, ._Operation_Binary_Arithmetic)
        shape = ._Value

        if !right_ok {
            ok = false

            return
        }
    }

    return
}
