package zen0__parser

import "../shared"

// The start of a node of `kind`
Event_Start :: struct {
    kind: shared.NodeKind,                  // The node's kind (set when the node is finished)
    forward_parent_distance: EventDistance, // The distance forward to the `Event_Start` that becomes this node's parent (`EVENT_DISTANCE_NONE` if there is none)
}
