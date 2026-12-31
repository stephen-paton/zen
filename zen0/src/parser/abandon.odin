package zen0__parser

// Discards the node opened at `marker` (its tokens stay in the parent)
abandon :: proc(parser: ^Parser, marker: Marker) {
    pop_open_marker(parser, marker)

    // if `precede` opened the node, undo it (so the completed node stays in the parent)
    if child_index, is_preceding := marker.forward_child_event_index.?; is_preceding { (&parser.events[child_index].(Event_Start)).forward_parent_distance = 0 }

    // remove the node ONLY if it is safe to do so (it is the last item), otherwise leave it as a tombstone
    if marker.event_index == EventIndex(len(parser.events) - 1) { pop(&parser.events) }
}
