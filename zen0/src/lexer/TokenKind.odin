package zen0__lexer

TokenKind :: enum u8 {
    _Whitespace,
    _Newline,
    _Comment,          // `|-` to end of line (or optional closer `-|`)
    _Comment_Doc_File, // `|^` to end of line
    _Comment_Doc_Next, // `|>` to end of line
    _Comment_Doc_Prev, // `|<` to end of line
    _Unknown,
    _EOF,
}
