package zen0__parser

import "../shared"

// If the node at `completed` is a bare `_` (`_Unsettled_Blank`), give it `kind` instead (`_Discard` or `_Infer`, once its role is known)
settle_blank :: proc(parser: ^Parser, completed: CompletedMarker, kind: shared.NodeKind) {
    if node, ok := &parser.events[completed.event_index].(Event_Start); ok && node.kind == ._Unsettled_Blank { node.kind = kind }
}
