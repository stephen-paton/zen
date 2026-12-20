package zen0__parser

// Open a node of `kind`
Event_Start :: struct {
    kind: NodeKind,
    forward_parent_distance: int, // Distance forward to the `Event_Start` that becomes this node's parent (`0` = none)
}
