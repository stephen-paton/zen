package zen0__lexer

import "../shared"

// Returns the kind of the operator `text` (which must be one of the operators `lex_operator` consumes)
//
// The operators are `_Equals` and the kinds from `_Equals_Equals` to `_Percent_Percent_Equals`
operator_kind :: proc(text: string) -> (kind: shared.TokenKind) {
    if text == shared.TOKEN_KIND_TEXTS[._Equals].(shared.TokenKindText_Spelling).spelling {
        kind = ._Equals

        return
    }

    for candidate in shared.TokenKind._Equals_Equals..=shared.TokenKind._Percent_Percent_Equals {
        if shared.TOKEN_KIND_TEXTS[candidate].(shared.TokenKindText_Spelling).spelling == text {
            kind = candidate

            return
        }
    }

    panic("not an operator")
}
