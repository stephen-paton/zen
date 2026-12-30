package zen0__tests__lexer

import "core:testing"

import "../../src/lexer"
import "../../src/shared"

// Expects `src` to lex to a list of contiguous non-empty tokens, ending with an empty `_EOF` token at the end of `src`
expect_lossless :: proc(t: ^testing.T, src: string, loc := #caller_location) {
    token_list, diagnostics := lexer.lex_all(src)
    defer delete(token_list)
    defer delete(diagnostics)

    for token, i in token_list[:len(token_list) - 1] {
        testing.expect(t, token_list[i + 1].start > token.start, "non-EOF token is empty", loc = loc)
    }

    testing.expect_value(t, token_list[0].start, 0, loc)
    testing.expect_value(t, token_list[len(token_list) - 1].start, shared.ByteOffset(len(src)), loc)
    testing.expect_value(t, token_list[len(token_list) - 1].kind, ._EOF, loc)
}
