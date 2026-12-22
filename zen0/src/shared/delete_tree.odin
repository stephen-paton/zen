package zen0__shared

// Frees everything `tree` owns
delete_tree :: proc(tree: ^Tree) {
    delete(tree.nodes)
    delete(tree.diagnostics)
    delete(tree.docs)
}
