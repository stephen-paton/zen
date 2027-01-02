package zen0__parser

import "../shared"

// Returns how tightly a binary operator of `kind` binds (higher binds tighter), or `0` if `kind` is not a binary
// operator
get_binding_power :: proc(kind: shared.TokenKind) -> (power: int) {
    #partial switch kind {
        case ._Plus, ._Plus_Percent, ._Plus_Pipe, ._Minus, ._Minus_Percent, ._Minus_Pipe:
            power = 1
        case ._Star, ._Star_Percent, ._Star_Pipe, ._Slash, ._Slash_Percent, ._Slash_Pipe, ._Slash_Slash, ._Slash_Slash_Percent, ._Slash_Slash_Pipe, ._Percent, ._Percent_Percent:
            power = 2
        case ._Star_Star, ._Star_Star_Percent, ._Star_Star_Pipe:
            power = POWER_BINDING
    }

    return
}
