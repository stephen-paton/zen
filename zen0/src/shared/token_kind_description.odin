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
        case ._Dot_Dot:
            description = "`..`"
        case ._Dot_Dot_LessThan:
            description = "`..<`"
        case ._Dot_Dot_Equals:
            description = "`..=`"
        case ._Underscore:
            description = "`_`"
        case ._Colon:
            description = "`:`"
        case ._Equals:
            description = "`=`"
        case ._Comma:
            description = "`,`"
        case ._Delimiter_Opener_Paren:
            description = "`(`"
        case ._Delimiter_Closer_Paren:
            description = "`)`"
        case ._Delimiter_Opener_Brace:
            description = "`{`"
        case ._Delimiter_Closer_Brace:
            description = "`}`"
        case ._Delimiter_Opener_Bracket:
            description = "`[`"
        case ._Delimiter_Closer_Bracket:
            description = "`]`"
        case ._Equals_Equals:
            description = "`==`"
        case ._Bang_Equals:
            description = "`!=`"
        case ._LessThan:
            description = "`<`"
        case ._LessThan_Equals:
            description = "`<=`"
        case ._GreaterThan:
            description = "`>`"
        case ._GreaterThan_Equals:
            description = "`>=`"
        case ._Bang:
            description = "`!`"
        case ._Plus:
            description = "`+`"
        case ._Plus_Percent:
            description = "`+%`"
        case ._Plus_Pipe:
            description = "`+|`"
        case ._Plus_Equals:
            description = "`+=`"
        case ._Plus_Percent_Equals:
            description = "`+%=`"
        case ._Plus_Pipe_Equals:
            description = "`+|=`"
        case ._Minus:
            description = "`-`"
        case ._Minus_Percent:
            description = "`-%`"
        case ._Minus_Pipe:
            description = "`-|`"
        case ._Minus_Equals:
            description = "`-=`"
        case ._Minus_Percent_Equals:
            description = "`-%=`"
        case ._Minus_Pipe_Equals:
            description = "`-|=`"
        case ._Minus_GreaterThan:
            description = "`->`"
        case ._Star:
            description = "`*`"
        case ._Star_Percent:
            description = "`*%`"
        case ._Star_Pipe:
            description = "`*|`"
        case ._Star_Equals:
            description = "`*=`"
        case ._Star_Percent_Equals:
            description = "`*%=`"
        case ._Star_Pipe_Equals:
            description = "`*|=`"
        case ._Star_Star:
            description = "`**`"
        case ._Star_Star_Percent:
            description = "`**%`"
        case ._Star_Star_Pipe:
            description = "`**|`"
        case ._Star_Star_Equals:
            description = "`**=`"
        case ._Star_Star_Percent_Equals:
            description = "`**%=`"
        case ._Star_Star_Pipe_Equals:
            description = "`**|=`"
        case ._Slash:
            description = "`/`"
        case ._Slash_Percent:
            description = "`/%`"
        case ._Slash_Pipe:
            description = "`/|`"
        case ._Slash_Equals:
            description = "`/=`"
        case ._Slash_Percent_Equals:
            description = "`/%=`"
        case ._Slash_Pipe_Equals:
            description = "`/|=`"
        case ._Slash_Slash:
            description = "`//`"
        case ._Slash_Slash_Percent:
            description = "`//%`"
        case ._Slash_Slash_Pipe:
            description = "`//|`"
        case ._Slash_Slash_Equals:
            description = "`//=`"
        case ._Slash_Slash_Percent_Equals:
            description = "`//%=`"
        case ._Slash_Slash_Pipe_Equals:
            description = "`//|=`"
        case ._Percent:
            description = "`%`"
        case ._Percent_Equals:
            description = "`%=`"
        case ._Percent_Percent:
            description = "`%%`"
        case ._Percent_Percent_Equals:
            description = "`%%=`"
        case ._BuiltinLibrary:
            description = "`@`"
        case ._Keyword:
            description = "a keyword"
        case ._Keyword_Do:
            description = "`@do`"
        case ._Keyword_Block:
            description = "`@block`"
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
        case ._Keyword_And:
            description = "`@and`"
        case ._Keyword_Or:
            description = "`@or`"
        case ._Keyword_Give:
            description = "`@give`"
        case ._Keyword_Loop:
            description = "`@loop`"
        case ._Keyword_While:
            description = "`@while`"
        case ._Keyword_For:
            description = "`@for`"
        case ._Keyword_In:
            description = "`@in`"
        case ._Keyword_Break:
            description = "`@break`"
        case ._Keyword_Continue:
            description = "`@continue`"
        case ._Keyword_Return:
            description = "`@return`"
        case ._Whitespace:
            description = "whitespace"
        case ._Newline:
            description = "a newline"
        case ._Identifier_Type:
            description = "a type identifier"
        case ._Identifier_Value:
            description = "a value identifier"
        case ._Identifier_Variant:
            description = "a variant identifier"
        case ._Comptime_Type:
            description = "a compile-time type name"
        case ._Comptime_Value:
            description = "a compile-time value name"
        case ._Comptime_Label:
            description = "a label"
        case ._Number:
            description = "a number"
        case ._String_Opener:
            description = "`\"`"
        case ._String_Closer:
            description = "`\"`"
        case ._String_Line:
            description = "`|\"`"
        case ._String_Text:
            description = "string text"
        case ._Interpolation_Opener:
            description = "`@(`"
        case ._Interpolation_Closer:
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
