package zen0__parser

import "../shared"

// A node that `build_tree` has opened and not yet closed
OpenNode :: struct {
    node_index: shared.NodeIndex,                    // The index of the node
    significant_start: shared.SignificantTokenIndex, // The parser position when the node opened
}
