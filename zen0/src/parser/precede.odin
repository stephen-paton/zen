package zen0__parser

// Opens a new node that becomes the parent of the already completed node
precede :: proc(parser: ^Parser, completed: CompletedMarker) -> (marker: Marker) {
    marker = start(parser)

    (&parser.events[completed.event_index].(Event_Start)).forward_parent_distance = EventDistance(marker.event_index - completed.event_index)

    marker.forward_child_event_index = completed.event_index

    return
}
