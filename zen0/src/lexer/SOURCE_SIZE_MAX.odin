package zen0__lexer

// The most bytes a source can hold (any larger is rejected before lexing)
//
// It leaves every 32-bit index the stages build from a source room to spare (a source makes at most about 6 events per
// byte, and events outnumber the tokens and nodes)
SOURCE_SIZE_MAX :: 1 << 27
