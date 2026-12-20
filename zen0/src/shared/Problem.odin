package zen0__shared

// What a diagnostic is about
Problem :: union #no_nil {
    Problem_Expected,
    Problem_DocOrphan,
    Problem_DocFileLate,
}
