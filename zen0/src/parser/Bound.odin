package zen0__parser

import "../shared"

// Where the parser is bounded (restored when it leaves a delimited region)
Bound :: struct {
    end_pos: Maybe(shared.SignificantTokenIndex),    // Where what is being parsed ends
    delimited_region: DelimitedRegion,               // The innermost delimited region around it (nil outside every region)
}
