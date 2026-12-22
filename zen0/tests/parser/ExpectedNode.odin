package zen0__tests__parser

import "../../src/shared"

// A node expected in the tree
ExpectedNode :: struct {
    depth: int,            // How many ancestors the node has (`0` for the root)
    kind: shared.NodeKind, // The node's kind
    text: string,          // The source text the node covers, trivia included
}
