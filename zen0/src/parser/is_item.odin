package zen0__parser

// Whether a node of `kind` can be documented
is_item :: proc(kind: NodeKind) -> (is: bool) {
    #partial switch kind {
        case ._Declaration, ._Unsettled_BraceItem:
            is = true
    }

    return
}
