package zen0__parser

// Where the parser is bounded (restored when it leaves a bracket)
Bound :: struct {
    end_pos: Maybe(int),    // Where what is being parsed ends
    closer_pos: Maybe(int), // The position of the closer of the innermost bracket around it, if it has one
}
