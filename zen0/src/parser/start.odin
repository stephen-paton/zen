package zen0__parser

// Opens a node whose kind is decided when it is completed
start :: proc(parser: ^Parser) -> (marker: Marker) {
    pass_blind_newlines(parser)

    marker = { event_index = len(parser.events) }

    append(&parser.events, Event_Tombstone {})

    return
}
