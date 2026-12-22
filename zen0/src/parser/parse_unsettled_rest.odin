package zen0__parser

// Parses the rest of an unsettled expression (see `parse_expression`), from the operator that made it unsettled
//
// Each operator is left ungrouped, and so is each operand after it, apart from any prefix operators and `**` inside it
// (which both readings group the same way)
parse_unsettled_rest :: proc(parser: ^Parser, in_condition: bool) -> (ok: bool) {
    ok = true

    for binding_power(current(parser)) > 0 {
        bump(parser)

        _, _, operand_ok, operand_unsettled := parse_binary(parser, POWER_BINDING, in_condition)

        if !operand_ok {
            ok = false

            return
        }

        if operand_unsettled { return }
    }

    return
}
