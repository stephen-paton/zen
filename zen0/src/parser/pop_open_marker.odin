package zen0__parser

// Removes `marker` from the markers still open (it must be the innermost)
pop_open_marker :: proc(parser: ^Parser, marker: Marker) {
    ensure(len(parser.open_marker_event_indices) > 0 && parser.open_marker_event_indices[len(parser.open_marker_event_indices) - 1] == marker.event_index, "closed a marker that isn't the innermost open one")

    pop(&parser.open_marker_event_indices)
}
