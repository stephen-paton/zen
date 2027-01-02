package zen0__parser

import "../shared"

// Parses a break or a continue (`@break` or `@continue`, with any label after it), a whole line finished as `kind`
parse_loop_exit :: proc(parser: ^Parser, kind: shared.NodeKind) {
    exit := start_node(parser)

    consume_next_significant_token(parser)

    if is_at(parser, ._Comptime_Label) {
        label := start_node(parser)

        consume_next_significant_token(parser)

        _ = finish_node(parser, label, ._Label_Referenced)
    }

    _ = finish_node(parser, exit, kind)
}
