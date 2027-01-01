package zen0__parser

import "../shared"

// Parses a break or a continue (`@break` or `@continue`, with any label after it), a whole line completed as `kind`
parse_loop_exit :: proc(parser: ^Parser, kind: shared.NodeKind) {
    exit := start(parser)

    bump(parser)

    if is_at(parser, ._Comptime_Label) {
        label := start(parser)

        bump(parser)

        _ = complete(parser, label, ._Label_Referenced)
    }

    _ = complete(parser, exit, kind)
}
