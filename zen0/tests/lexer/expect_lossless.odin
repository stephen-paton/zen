package zen0__tests__lexer

import "core:testing"

import "../../src/lexer"

// Expects `src` to lex to a list of contiguous non-empty tokens, ending with an empty `_EOF` token at the end of `src`
expect_lossless :: proc(t: ^testing.T, src: string, loc := #caller_location) {
    token_list, diagnostics := lexer.lex_all(src)
    defer delete(token_list)
    defer delete(diagnostics)

    pos := i32(0)

    for token in token_list {
        testing.expect_value(t, token.start, pos, loc)

        if token.kind != ._EOF { testing.expect(t, token.length > 0, "non-EOF token has zero length", loc = loc) }

        pos = token.start + token.length
    }

    testing.expect_value(t, pos, i32(len(src)), loc)
    testing.expect_value(t, token_list[len(token_list) - 1].kind, ._EOF, loc)
}
