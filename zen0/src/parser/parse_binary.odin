package zen0__parser

import "../shared"

// Parses an operand followed by any number of binary operators that bind at least as tightly as `min_power`, each with
// the operand after it
//
// `**` groups from the right and every other operator from the left
//
// Each operation is finished only once its right side is parsed, so an unsettled right side (see `parse_arithmetic`)
// leaves it ungrouped
//
// Every expression nested in another passes through here, so this is where nesting is limited (one nested deeper than
// `NESTING_DEPTH_MAX` is reported and skipped, up to the end of its line or a `,`)
parse_binary :: proc(parser: ^Parser, min_power: int) -> (finished: FinishedMarker, shape: ExpressionShape, is_intact: bool, unsettled: bool) {
    parser.nesting_depth += 1
    defer parser.nesting_depth -= 1

    // an expression past the limit is reported and skipped (so no input can run the parser out of stack)
    if parser.nesting_depth > NESTING_DEPTH_MAX {
        skip_ignored_newlines(parser)

        token_index := parser.significant_token_indices[parser.pos]

        record_error(parser, shared.Diagnostic_NestingTooDeep { token_index = token_index }, token_index)
        wrap_in_error_node_until(parser, NESTING_RECOVERY)

        return
    }

    finished, shape, is_intact, unsettled = parse_prefix(parser)

    if !is_intact || unsettled { return }

    for {
        operator := get_next_significant_token_kind(parser)
        power := get_binding_power(operator)

        if power == 0 || power < min_power { break }

        consume_next_significant_token(parser)

        right_min_power := power + 1

        if power == POWER_BINDING { right_min_power = power }

        _, _, right_is_intact, right_unsettled := parse_binary(parser, right_min_power)

        if right_unsettled {
            is_intact = right_is_intact
            unsettled = true

            return
        }

        operation := start_parent_node(parser, finished)

        finished = finish_node(parser, operation, ._Operation_Binary_Arithmetic)
        shape = ._Value

        if !right_is_intact {
            is_intact = false

            return
        }
    }

    return
}

// Where recovery stops past an expression nested too deeply (the end of the line, or a `,`, so the list items after
// it still parse)
@(private="file")
NESTING_RECOVERY :: bit_set[shared.TokenKind] { ._Newline, ._Comma }
