package zen0__shared

// How a kind of token is written: its fixed spelling, or a description where it has none (a name, a number)
TokenKindText :: union #no_nil {
    TokenKindText_Spelling,
    TokenKindText_Description,
}
