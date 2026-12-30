package zen0__parser

// Opens a new node that becomes the parent of the already completed node
precede :: proc(parser: ^Parser, completed: CompletedMarker) -> (marker: Marker) {
    marker = start(parser)

    if child, ok := &parser.events[completed.event_index].(Event_Start); ok { child.forward_parent_distance = marker.event_index - completed.event_index }

    marker.forward_child_event_index = completed.event_index

    return
}
