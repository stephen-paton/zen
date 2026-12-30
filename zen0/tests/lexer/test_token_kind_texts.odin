package zen0__tests__lexer

import "core:testing"

import "../../src/lexer"
import "../../src/shared"

@(test)
test_token_kind_texts :: proc(t: ^testing.T) {
    // every spelling but those in `IN_CONTEXT` lexes, by itself, to one token of its kind holding the whole spelling
    for text, kind in shared.TOKEN_KIND_TEXTS {
        spelling, is_spelling := text.(shared.TokenKindText_Spelling)

        if !is_spelling || kind in IN_CONTEXT { continue }

        token_list, diagnostics := lexer.lex_all(spelling.spelling)
        defer delete(token_list)
        defer delete(diagnostics)

        first := token_list[0]

        testing.expectf(t, first.kind == kind && shared.slice_token_text(spelling.spelling, token_list[:], 0) == spelling.spelling, "`%s` lexes to %v, not %v", spelling.spelling, first.kind, kind)
    }

    // and those, inside a string with an interpolation
    src := "\"@(x)\""

    token_list, diagnostics := lexer.lex_all(src)
    defer delete(token_list)
    defer delete(diagnostics)

    for kind in IN_CONTEXT {
        spelling := shared.TOKEN_KIND_TEXTS[kind].(shared.TokenKindText_Spelling).spelling

        is_found := false

        for token, i in token_list {
            if token.kind == kind { is_found = shared.slice_token_text(src, token_list[:], shared.TokenIndex(i)) == spelling }
        }

        testing.expectf(t, is_found, "`%s` doesn't lex to %v in `%s`", spelling, kind, src)
    }
}

// The kinds whose spelling is another kind's (or more than one kind's) where it stands alone, so they are checked where
// they have their own kind
@(private="file")
IN_CONTEXT :: bit_set[shared.TokenKind] { ._String_Closer, ._Interpolation_Opener, ._Interpolation_Closer }
