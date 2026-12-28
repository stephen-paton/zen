package zen0__lexer

import "../shared"

// Returns the kind of the keyword `text` (including its `@`), or `_Keyword` if it has no kind of its own
keyword_kind :: proc(text: string) -> (kind: shared.TokenKind) {
    switch text {
        case "@do":
            kind = ._Keyword_Do
        case "@block":
            kind = ._Keyword_Block
        case "@if":
            kind = ._Keyword_If
        case "@elif":
            kind = ._Keyword_Elif
        case "@else":
            kind = ._Keyword_Else
        case "@mut":
            kind = ._Keyword_Mut
        case "@raw":
            kind = ._Keyword_Raw
        case "@and":
            kind = ._Keyword_And
        case "@or":
            kind = ._Keyword_Or
        case "@give":
            kind = ._Keyword_Give
        case "@loop":
            kind = ._Keyword_Loop
        case "@while":
            kind = ._Keyword_While
        case "@for":
            kind = ._Keyword_For
        case "@in":
            kind = ._Keyword_In
        case "@break":
            kind = ._Keyword_Break
        case "@continue":
            kind = ._Keyword_Continue
        case "@return":
            kind = ._Keyword_Return
        case:
            kind = ._Keyword
    }

    return
}
