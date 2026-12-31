package zen0__parser

// A delimited region the parser is inside (one with a closer, or one without)
DelimitedRegion :: union {
    DelimitedRegion_Closed,
    DelimitedRegion_UnclosedBlock,
    DelimitedRegion_UnclosedInline,
}
