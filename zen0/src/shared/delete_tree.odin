package zen0__shared

delete_tree :: proc(tree: ^Tree) {
    delete(tree.nodes)
    delete(tree.diagnostics)
    delete(tree.docs)
}
