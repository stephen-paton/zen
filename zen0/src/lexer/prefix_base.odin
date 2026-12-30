package zen0__lexer

import "../shared"

// Returns the base that the prefix of `text` names (`0b`, `0o`, `0d` or `0h`, in either case), or `ok` is false if it
// has none
prefix_base :: proc(text: string) -> (base: shared.DigitBase, ok: bool) {
    if len(text) < 2 || text[0] != '0' { return }

    ok = true

    switch text[1] {
        case 'b', 'B':
            base = ._Binary
        case 'o', 'O':
            base = ._Octal
        case 'd', 'D':
            base = ._Decimal
        case 'h', 'H':
            base = ._Hex
        case:
            ok = false
    }

    return
}
