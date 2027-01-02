package zen0__parser

// Abandons the node started at `marker` (its tokens stay in the parent)
abandon_node :: proc(parser: ^Parser, marker: Marker) {
    pop_unfinished_marker(parser, marker)

    // if `start_parent_node` started the node, undo it (so the finished node stays in the parent)
    if child_index, has_child := marker.forward_child_event_index.?; has_child { (&parser.events[child_index].(Event_Start)).forward_parent_distance = EVENT_DISTANCE_NONE }

    // remove the node if it is the last event, otherwise leave it as a tombstone (removing an earlier one would move
    // the events after it, which markers point at by index)
    if marker.event_index == EventIndex(len(parser.events) - 1) { pop(&parser.events) }
}
