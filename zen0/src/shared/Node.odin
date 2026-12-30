package zen0__shared

// A node of the syntax tree, stored in preorder
//
// It owns every token in `token_start..<token_end` that no child node covers, trivia included
Node :: struct {
    kind: NodeKind,          // The node's kind
    token_start: TokenIndex, // The index of the token the node starts at
    token_end: TokenIndex,   // The index of the token one after the node's last (`token_start` if the node has no tokens)
    subtree_end: NodeIndex,  // The index of the node one after the node's subtree
}
