package zen0__shared

// A parsed file (its nodes, the diagnostics found while parsing it, and its doc attachments)
Tree :: struct {
    nodes: [dynamic]Node,             // In preorder (each node comes before its descendants), so the root is always `nodes[0]`
    diagnostics: [dynamic]Diagnostic, // The diagnostics reported by the parser and by `attach_docs`, in the order found
    docs: [dynamic]DocAttachment,     // In source order (filled in by `attach_docs`)
}
