package zen0__parser

import "../lexer"

// Whether a token of `kind` can begin an expression
is_expression_start :: proc(kind: lexer.TokenKind) -> (is: bool) {
    #partial switch kind {
        case ._Identifier_Type, ._Identifier_Value, ._Identifier_Variant, ._Builtin_Library, ._Underscore, ._Brace_Open, ._Keyword_Do, ._Keyword_If:
            is = true
    }

    return
}
