package zen0__parser

// Open a new node that becomes the parent of the already completed node
precede :: proc(parser: ^Parser, completed: CompletedMarker) -> (marker: Marker) {
    marker = start(parser)

    if child, ok := &parser.events[completed.pos].(EventStart); ok { child.forward_parent = marker.pos - completed.pos }

    return
}
