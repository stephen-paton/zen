package zen0__shared

// Something reported about the source (each variant holds where it points)
Diagnostic :: union #no_nil {
    Diagnostic_Expected,
    Diagnostic_DocOrphan,
    Diagnostic_DocFileLate,
}
