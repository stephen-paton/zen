package zen0__parser

Tree :: struct {
    nodes: [dynamic]Node,              // In preorder (each node comes before its descendants), so the root is always `nodes[0]`
    diagnostics: [dynamic]Diagnostic,
    docs: [dynamic]DocAttachment,      // In source order (filled in by `attach_docs`)
}
