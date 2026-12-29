package zen0__parser

import "../shared"

// Returns whether a node of `kind` can be documented
is_item :: proc(kind: shared.NodeKind) -> (is: bool) {
    #partial switch kind {
        case ._Declaration, ._Unsettled_BraceListItem:
            is = true
    }

    return
}
