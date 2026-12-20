package zen0__parser

delete_tree :: proc(tree: ^Tree) {
    delete(tree.nodes)
    delete(tree.diagnostics)
    delete(tree.docs)
}
