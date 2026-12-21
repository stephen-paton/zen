package zen0__shared

TokenKind :: enum u8 {
    _Unknown,
    _EOF,
    _Dot,                // `.`
    _Underscore,         // `_`
    _Colon,              // `:`
    _Equals,             // `=`
    _Comma,              // `,`
    _Paren_Open,         // `(`
    _Paren_Close,        // `)`
    _Brace_Open,         // `{`
    _Brace_Close,        // `}`
    _Bracket_Open,       // `[`
    _Bracket_Close,      // `]`
    _BuiltinLibrary,     // `@`
    _Keyword,            // `@[A-Za-z0-9_]+` (any keyword without a kind of its own)
    _Keyword_Do,         // `@do`
    _Keyword_If,         // `@if`
    _Keyword_Elif,       // `@elif`
    _Keyword_Else,       // `@else`
    _Keyword_Mut,        // `@mut`
    _Whitespace,
    _Continuation,       // `|:` a newline followed by this is treated as whitespace
    _Newline,
    _Identifier_Type,    // `[A-Z][A-Za-z0-9_]*`
    _Identifier_Value,   // `[a-z][A-Za-z0-9_]*`
    _Identifier_Variant, // `_[A-Za-z0-9_]+`
    _Number,             // `[0-9]` then letters, digits and `_`, a `.` before a letter or digit, and a `+` or `-` directly after a `p` (judged by `validate_number`)
    _Comment,            // `|-` to end of line (or optional closer `-|`)
    _Comment_Doc_File,   // `|^` to end of line
    _Comment_Doc_Next,   // `|>` to end of line
    _Comment_Doc_Prev,   // `|<` to end of line
}
