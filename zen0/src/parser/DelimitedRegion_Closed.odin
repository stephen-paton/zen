package zen0__parser

import "../shared"

// A delimited region with a closer (so no other closer ends anything in it)
DelimitedRegion_Closed :: struct {
    closer_pos: shared.SignificantTokenIndex, // The position of its closer
}
