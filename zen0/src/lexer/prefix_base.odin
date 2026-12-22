package zen0__lexer

// Returns the base that the prefix of `text` names (`0b`, `0o`, `0d` or `0h`, in either case), or `ok` is false if it
// has none
prefix_base :: proc(text: string) -> (base: u8, ok: bool) {
    if len(text) < 2 || text[0] != '0' { return }

    ok = true

    switch text[1] {
        case 'b', 'B':
            base = 2
        case 'o', 'O':
            base = 8
        case 'd', 'D':
            base = 10
        case 'h', 'H':
            base = 16
        case:
            ok = false
    }

    return
}
