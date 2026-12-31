package zen0__parser

import "../shared"

// Closes the node opened at `marker`, as a node of `kind`
complete :: proc(parser: ^Parser, marker: Marker, kind: shared.NodeKind) -> (completed: CompletedMarker) {
    pop_open_marker(parser, marker)

    parser.events[marker.event_index] = Event_Start { kind = kind }

    append(&parser.events, Event_Finish {})

    completed = { event_index = marker.event_index }

    return
}
