package zen0__shared

// A doc comment and the node it documents
DocAttachment :: struct {
    token_index: i32, // Index (of the doc comment) into the token list
    node_index: i32,  // Index (of the item, or the root, for `|^`) into the node list
}
