package zen0__parser

// Parse a primary followed by any number of member accesses (`a.b.c`)
//
// `ends_in_type` is whether the last name is a type identifier (so the result is type-shaped)
parse_postfix :: proc(parser: ^Parser) -> (completed: CompletedMarker, ends_in_type: bool, ok: bool) {
    completed, ends_in_type, ok = parse_primary(parser)

    if !ok { return }

    for at(parser, ._Dot) {
        access := precede(parser, completed)

        bump(parser)

        ends_in_type = false

        if at(parser, ._Identifier_Type) || at(parser, ._Identifier_Value) {
            ends_in_type = at(parser, ._Identifier_Type)

            name := start(parser)

            bump(parser)

            _ = complete(parser, name, ._Name_Referenced)
        } else { error(parser, Problem_Expected { categories = { ._Name } }) }

        completed = complete(parser, access, ._MemberAccess)
    }

    return
}
