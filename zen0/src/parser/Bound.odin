package zen0__parser

// Where the parser is bounded (restored when it leaves a delimited region)
Bound :: struct {
    end_pos: Maybe(int),    // Where what is being parsed ends
    closer_pos: Maybe(int), // The position of the closer of the innermost delimited region around it, if it has one
}
