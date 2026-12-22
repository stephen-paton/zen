package zen0__parser

// A node that `build_tree` has opened and not yet closed
OpenNode :: struct {
    node_index: int,        // Index into `tree.nodes`
    significant_start: int, // The parser position when the node opened
}
