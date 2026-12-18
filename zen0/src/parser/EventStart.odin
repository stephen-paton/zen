package zen0__parser

// Open a node of `kind`
EventStart :: struct {
    kind: NodeKind,
    forward_parent: int, // distance forward to the `EventStart` that becomes this node's parent (`0` = none)
}
