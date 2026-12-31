package zen0__parser

// Opens a node whose kind is decided when it is completed
start :: proc(parser: ^Parser) -> (marker: Marker) {
    pass_blind_newlines(parser)

    ensure(len(parser.events) < int(max(i32)), "too many events for 32-bit indices")

    marker = { event_index = EventIndex(len(parser.events)) }

    append(&parser.events, Event_Tombstone {})

    append(&parser.open_marker_event_indices, marker.event_index)

    return
}
