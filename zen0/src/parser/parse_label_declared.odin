package zen0__parser

// Parses the label before a block, an `@if` chain or a loop (`$_name`), as the first child of the node being parsed
//
// Newlines between a label and what it names mean nothing (a label is always followed by what it names), unless a
// blank line lies among them
parse_label_declared :: proc(parser: ^Parser) {
    label := start_node(parser)

    consume_next_significant_token(parser)

    _ = finish_node(parser, label, ._Label_Declared)

    if find_labelled_kind(parser, 0) in LABELLED_TOKENS { skip_newlines(parser) }
}
