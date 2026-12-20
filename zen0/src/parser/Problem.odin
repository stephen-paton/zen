package zen0__parser

// What a diagnostic is about
Problem :: union #no_nil {
    Problem_Expected,
    Problem_DocOrphan,
    Problem_DocFileLate,
}
