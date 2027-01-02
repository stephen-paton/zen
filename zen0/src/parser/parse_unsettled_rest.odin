package zen0__parser

// Parses the rest of an unsettled expression (see `parse_arithmetic`), from the operator that made it unsettled
//
// Each operator is left ungrouped, and so is each operand after it, apart from any prefix operators and `**` inside it
// (which both readings group the same way)
parse_unsettled_rest :: proc(parser: ^Parser) -> (is_intact: bool) {
    is_intact = true

    for get_binding_power(get_next_significant_token_kind(parser)) > 0 {
        consume_next_significant_token(parser)

        _, _, operand_is_intact, operand_unsettled := parse_binary(parser, POWER_BINDING)

        if !operand_is_intact {
            is_intact = false

            return
        }

        if operand_unsettled { return }
    }

    return
}
