package zen0__parser

import "../shared"

// Finishes the node started at `marker`, as a node of `kind`
finish_node :: proc(parser: ^Parser, marker: Marker, kind: shared.NodeKind) -> (finished: FinishedMarker) {
    pop_unfinished_marker(parser, marker)

    parser.events[marker.event_index] = Event_Start { kind = kind }

    append(&parser.events, Event_Finish {})

    finished = { event_index = marker.event_index }

    return
}
