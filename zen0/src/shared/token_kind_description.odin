package zen0__shared

// Returns how `kind` reads in a message
token_kind_description :: proc(kind: TokenKind) -> (description: string) {
    switch kind {
        case ._Unknown:
            description = "an unknown character"
        case ._EOF:
            description = "the end of the file"
        case ._Dot:
            description = "`.`"
        case ._Underscore:
            description = "`_`"
        case ._Colon:
            description = "`:`"
        case ._Equals:
            description = "`=`"
        case ._Comma:
            description = "`,`"
        case ._Paren_Open:
            description = "`(`"
        case ._Paren_Close:
            description = "`)`"
        case ._Brace_Open:
            description = "`{`"
        case ._Brace_Close:
            description = "`}`"
        case ._Bracket_Open:
            description = "`[`"
        case ._Bracket_Close:
            description = "`]`"
        case ._BuiltinLibrary:
            description = "`@`"
        case ._Keyword:
            description = "a keyword"
        case ._Keyword_Do:
            description = "`@do`"
        case ._Keyword_If:
            description = "`@if`"
        case ._Keyword_Elif:
            description = "`@elif`"
        case ._Keyword_Else:
            description = "`@else`"
        case ._Keyword_Mut:
            description = "`@mut`"
        case ._Keyword_Raw:
            description = "`@raw`"
        case ._Whitespace:
            description = "whitespace"
        case ._Continuation:
            description = "`|:`"
        case ._Newline:
            description = "a newline"
        case ._Identifier_Type:
            description = "a type identifier"
        case ._Identifier_Value:
            description = "a value identifier"
        case ._Identifier_Variant:
            description = "a variant identifier"
        case ._Number:
            description = "a number"
        case ._String_Open:
            description = "`\"`"
        case ._String_Close:
            description = "`\"`"
        case ._String_Line:
            description = "`|\"`"
        case ._String_Text:
            description = "string text"
        case ._Interpolation_Open:
            description = "`@(`"
        case ._Interpolation_Close:
            description = "`)`"
        case ._Comment:
            description = "a comment"
        case ._Comment_Doc_File:
            description = "a `|^` doc comment"
        case ._Comment_Doc_Next:
            description = "a `|>` doc comment"
        case ._Comment_Doc_Prev:
            description = "a `|<` doc comment"
    }

    return
}
