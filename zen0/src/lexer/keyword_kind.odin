package zen0__lexer

// The kind of the keyword `text` (including its `@`), or `_Keyword` if it has no kind of its own
keyword_kind :: proc(text: string) -> (kind: TokenKind) {
    switch text {
        case "@do":
            kind = ._Keyword_Do
        case "@if":
            kind = ._Keyword_If
        case "@elif":
            kind = ._Keyword_Elif
        case "@else":
            kind = ._Keyword_Else
        case "@mut":
            kind = ._Keyword_Mut
        case:
            kind = ._Keyword
    }

    return
}
