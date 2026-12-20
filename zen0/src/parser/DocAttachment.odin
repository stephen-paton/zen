package zen0__parser

// A doc comment and the node it documents
DocAttachment :: struct {
    token_index: int, // Index (of the doc comment) into the token list
    node_index: int,  // Index (of the item, or the root, for `|^`) into the node list
}
