package zen0__lexer

// Something the lexer is inside of
LexerMode :: union #no_nil {
    LexerMode_String,
    LexerMode_Interpolation,
}
