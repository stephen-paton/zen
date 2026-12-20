package zen0__parser

// If the node at `completed` is a bare `_` (`_Blank`), give it `kind` instead (`_Discard` or `_Infer`, once its role is known)
retag_blank :: proc(parser: ^Parser, completed: CompletedMarker, kind: NodeKind) {
    if node, ok := &parser.events[completed.event_index].(Event_Start); ok && node.kind == ._Blank { node.kind = kind }
}
