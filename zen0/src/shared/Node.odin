package zen0__shared

// A node of the syntax tree, stored in preorder
//
// It owns every token in `token_start..<token_end` that no child node covers, trivia included
Node :: struct {
    kind: NodeKind,   // The node's kind
    token_start: i32, // Index into the token list
    token_end: i32,   // Exclusive
    subtree_end: i32, // Index into the node list, just past this node's descendants
}
