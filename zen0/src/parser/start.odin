package zen0__parser

// Opens a node whose kind is decided when it is completed
start :: proc(parser: ^Parser) -> (marker: Marker) {
    marker = { event_index = len(parser.events) }

    append(&parser.events, Event_Tombstone {})

    return
}
