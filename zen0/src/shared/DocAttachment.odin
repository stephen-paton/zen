package zen0__shared

// A doc comment and the node it documents
DocAttachment :: struct {
    token_index: TokenIndex, // The index of the doc comment
    node_index: NodeIndex,   // The index of the node it documents (an item, or the root for `|^`)
}
