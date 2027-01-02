package zen0__parser

// Starts a new node that becomes the parent of the already finished node
start_parent_node :: proc(parser: ^Parser, finished: FinishedMarker) -> (marker: Marker) {
    marker = start_node(parser)

    (&parser.events[finished.event_index].(Event_Start)).forward_parent_distance = EventDistance(marker.event_index - finished.event_index)

    marker.forward_child_event_index = finished.event_index

    return
}
