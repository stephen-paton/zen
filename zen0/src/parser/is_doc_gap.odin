package zen0__parser

import "../lexer"

// Whether a token of `kind` may sit between a doc comment and the item it documents
is_doc_gap :: proc(kind: lexer.TokenKind) -> (is: bool) {
    #partial switch kind {
        case ._Whitespace, ._Newline, ._Comment, ._Comment_Doc_File, ._Comment_Doc_Next, ._Comment_Doc_Prev:
            is = true
    }

    return
}
