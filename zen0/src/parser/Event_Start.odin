package zen0__parser

import "../shared"

// The opening of a node of `kind`
Event_Start :: struct {
    kind: shared.NodeKind,                  // The node's kind (set when the node is completed)
    forward_parent_distance: EventDistance, // Distance forward to the `Event_Start` that becomes this node's parent (`0` = none)
}
