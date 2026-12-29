package zen0__parser

import "../shared"

// Returns whether a token of `kind` can begin an expression
is_expression_start :: proc(kind: shared.TokenKind) -> (is: bool) {
    #partial switch kind {
        case ._Identifier_Type, ._Identifier_Value, ._Identifier_Variant, ._Number, ._String_Opener, ._String_Line, ._Keyword_Raw, ._BuiltinLibrary, ._Underscore, ._Delimiter_Opener_Paren, ._Delimiter_Opener_Brace, ._Keyword_Block, ._Comptime_Label, ._Keyword_If, ._Keyword_Loop, ._Keyword_While, ._Keyword_For, ._Dot_Dot, ._Dot_Dot_LessThan, ._Dot_Dot_Equals, ._Minus, ._Minus_Percent, ._Minus_Pipe, ._Bang:
            is = true
    }

    return
}
