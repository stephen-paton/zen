package zen0__lexer

import "../shared"

// Returns the kind of the keyword `text` (including its `@`), or `_Keyword` if it has no kind of its own
//
// The keywords with kinds of their own are the kinds from `_Keyword_Do` to `_Keyword_Return`
keyword_kind :: proc(text: string) -> (kind: shared.TokenKind) {
    kind = ._Keyword

    for candidate in shared.TokenKind._Keyword_Do..=shared.TokenKind._Keyword_Return {
        if shared.TOKEN_KIND_TEXTS[candidate].(shared.TokenKindText_Spelling).spelling == text {
            kind = candidate

            return
        }
    }

    return
}
