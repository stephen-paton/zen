package zen0__parser

// Starts a node whose kind is decided when it is finished
start_node :: proc(parser: ^Parser) -> (marker: Marker) {
    ensure(len(parser.events) < int(max(i32)), "too many events for 32-bit indices")

    marker = { event_index = EventIndex(len(parser.events)) }

    append(&parser.events, Event_Tombstone {})

    append(&parser.unfinished_marker_event_indices, marker.event_index)

    return
}
