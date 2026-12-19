package zen0__parser

// Open a node of `kind`
EventStart :: struct {
    kind: NodeKind,
    forward_parent_distance: int, // Distance forward to the `EventStart` that becomes this node's parent (`0` = none)
}
