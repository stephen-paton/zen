package zen0__parser

Tree :: struct {
    nodes: [dynamic]Node,              // In preorder (each node comes before its descendants), so the root is always `nodes[0]`
    diagnostics: [dynamic]Diagnostic,
}
