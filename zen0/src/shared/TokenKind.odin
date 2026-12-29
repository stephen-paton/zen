package zen0__shared

// The kind of a token
TokenKind :: enum u8 {
    _Unknown,                    // A character that no token can begin with here (one character, decoded as UTF-8), or a `$` run that is not a compile-time name (`$9x`, `$_`)
    _EOF,                        // The end of the file (zero length)
    _Dot,                        // `.`
    _Dot_Dot,                    // `..`
    _Dot_Dot_LessThan,           // `..<`
    _Dot_Dot_Equals,             // `..=`
    _Underscore,                 // `_`
    _Colon,                      // `:`
    _Equals,                     // `=`
    _Comma,                      // `,`
    _Delimiter_Opener_Paren,     // `(`
    _Delimiter_Closer_Paren,     // `)`
    _Delimiter_Opener_Brace,     // `{`
    _Delimiter_Closer_Brace,     // `}`
    _Delimiter_Opener_Bracket,   // `[`
    _Delimiter_Closer_Bracket,   // `]`
    _Equals_Equals,              // `==`
    _Bang_Equals,                // `!=`
    _LessThan,                   // `<`
    _LessThan_Equals,            // `<=`
    _GreaterThan,                // `>`
    _GreaterThan_Equals,         // `>=`
    _Bang,                       // `!`
    _Plus,                       // `+`
    _Plus_Percent,               // `+%`
    _Plus_Pipe,                  // `+|`
    _Plus_Equals,                // `+=`
    _Plus_Percent_Equals,        // `+%=`
    _Plus_Pipe_Equals,           // `+|=`
    _Minus,                      // `-`
    _Minus_Percent,              // `-%`
    _Minus_Pipe,                 // `-|`
    _Minus_Equals,               // `-=`
    _Minus_Percent_Equals,       // `-%=`
    _Minus_Pipe_Equals,          // `-|=`
    _Minus_GreaterThan,          // `->`
    _Star,                       // `*`
    _Star_Percent,               // `*%`
    _Star_Pipe,                  // `*|`
    _Star_Equals,                // `*=`
    _Star_Percent_Equals,        // `*%=`
    _Star_Pipe_Equals,           // `*|=`
    _Star_Star,                  // `**`
    _Star_Star_Percent,          // `**%`
    _Star_Star_Pipe,             // `**|`
    _Star_Star_Equals,           // `**=`
    _Star_Star_Percent_Equals,   // `**%=`
    _Star_Star_Pipe_Equals,      // `**|=`
    _Slash,                      // `/`
    _Slash_Percent,              // `/%`
    _Slash_Pipe,                 // `/|`
    _Slash_Equals,               // `/=`
    _Slash_Percent_Equals,       // `/%=`
    _Slash_Pipe_Equals,          // `/|=`
    _Slash_Slash,                // `//`
    _Slash_Slash_Percent,        // `//%`
    _Slash_Slash_Pipe,           // `//|`
    _Slash_Slash_Equals,         // `//=`
    _Slash_Slash_Percent_Equals, // `//%=`
    _Slash_Slash_Pipe_Equals,    // `//|=`
    _Percent,                    // `%`
    _Percent_Equals,             // `%=`
    _Percent_Percent,            // `%%`
    _Percent_Percent_Equals,     // `%%=`
    _BuiltinLibrary,             // `@`
    _Keyword,                    // `@[A-Za-z0-9_]+` (any keyword without a kind of its own)
    _Keyword_Do,                 // `@do`
    _Keyword_Block,              // `@block`
    _Keyword_If,                 // `@if`
    _Keyword_Elif,               // `@elif`
    _Keyword_Else,               // `@else`
    _Keyword_Mut,                // `@mut`
    _Keyword_Raw,                // `@raw`
    _Keyword_And,                // `@and`
    _Keyword_Or,                 // `@or`
    _Keyword_Give,               // `@give`
    _Keyword_Loop,               // `@loop`
    _Keyword_While,              // `@while`
    _Keyword_For,                // `@for`
    _Keyword_In,                 // `@in`
    _Keyword_Break,              // `@break`
    _Keyword_Continue,           // `@continue`
    _Keyword_Return,             // `@return`
    _Whitespace,                 // `[ \t]+`
    _Newline,                    // `\n` or `\r\n`
    _Identifier_Type,            // `[A-Z][A-Za-z0-9_]*`
    _Identifier_Value,           // `[a-z][A-Za-z0-9_]*`
    _Identifier_Variant,         // `_[A-Za-z0-9_]+`
    _Comptime_Type,              // `$[A-Z][A-Za-z0-9_]*`
    _Comptime_Value,             // `$[a-z][A-Za-z0-9_]*`
    _Comptime_Label,             // `$_[A-Za-z0-9_]+`
    _Number,                     // `[0-9]` then letters, digits and `_`, a `.` before a letter or digit, and a `+` or `-` directly after a `p` (judged by `validate_number`)
    _String_Opener,              // `"` that opens an inline string
    _String_Closer,              // `"` that closes an inline string
    _String_Line,                // `|"` (a line of a string, running to the end of the line)
    _String_Text,                // A run of a string's text (with any escapes, judged by `validate_string_text`)
    _Interpolation_Opener,       // `@(` in a string's text (an expression follows)
    _Interpolation_Closer,       // `)` that closes an interpolation
    _Comment,                    // `|-` to end of line (or optional closer `-|`)
    _Comment_Doc_File,           // `|^` to end of line
    _Comment_Doc_Next,           // `|>` to end of line
    _Comment_Doc_Prev,           // `|<` to end of line
}
