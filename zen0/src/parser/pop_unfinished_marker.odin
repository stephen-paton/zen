package zen0__parser

// Removes `marker` from the unfinished markers (it must be the innermost)
pop_unfinished_marker :: proc(parser: ^Parser, marker: Marker) {
    ensure(len(parser.unfinished_marker_event_indices) > 0 && parser.unfinished_marker_event_indices[len(parser.unfinished_marker_event_indices) - 1] == marker.event_index, "finished or abandoned a marker that isn't the innermost unfinished one")

    pop(&parser.unfinished_marker_event_indices)
}
