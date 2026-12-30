package zen0__parser

import "../shared"

// Where the parser is bounded (restored when it leaves a delimited region)
Bound :: struct {
    end_pos: Maybe(shared.SignificantTokenIndex),    // Where what is being parsed ends
    closer_pos: Maybe(shared.SignificantTokenIndex), // The position of the closer of the innermost delimited region around it, if it has one
}
