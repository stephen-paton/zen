package zen0__parser

import "../shared"

// Gives the node at `finished` `kind` instead (`_Discard` or `_Infer`, once its role is known) if it is a bare `_`
// (`_Unsettled_Blank`)
settle_blank :: proc(parser: ^Parser, finished: FinishedMarker, kind: shared.NodeKind) {
    if node := &parser.events[finished.event_index].(Event_Start); node.kind == ._Unsettled_Blank { node.kind = kind }
}
