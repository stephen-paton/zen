package zen0__parser

// Restores the bound the parser had before it entered a delimited region (`outer`, from `enter_delimited`), once its
// closer (if any) has been consumed
leave_delimited :: proc(parser: ^Parser, outer: Bound) {
    parser.end_pos = outer.end_pos
    parser.delimited_region = outer.delimited_region
}
