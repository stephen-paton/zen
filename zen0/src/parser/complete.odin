package zen0__parser

// Close the node opened at `marker`, as a node of `kind`
complete :: proc(parser: ^Parser, marker: Marker, kind: NodeKind) -> (completed: CompletedMarker) {
    parser.events[marker.pos] = EventStart { kind = kind }

    append(&parser.events, EventFinish {})

    completed = { pos = marker.pos }

    return
}
