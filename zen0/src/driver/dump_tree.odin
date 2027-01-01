package zen0__driver

import "core:fmt"
import "core:io"

import "../shared"

// Prints `tree` to `writer` as a line per node and per token in source order, each token under the node that owns it,
// indented 2 spaces per level
//
// A node's line is its kind and where it starts (then `docs` and where each doc comment attached to it starts), and a
// token's line is its kind, where it starts and its text (quoted with `%q`)
dump_tree :: proc(writer: io.Writer, source_file: SourceFile, tree: shared.Tree) {
    // the doc comments attached to each node, as a chain in source order through `next_doc_indices` (-1 ends it)
    first_doc_indices := make([]int, len(tree.nodes))
    defer delete(first_doc_indices)

    next_doc_indices := make([]int, len(tree.docs))
    defer delete(next_doc_indices)

    for &doc_index in first_doc_indices { doc_index = -1 }

    #reverse for doc, i in tree.docs {
        next_doc_indices[i] = first_doc_indices[doc.node_index]
        first_doc_indices[doc.node_index] = i
    }

    // the nodes whose lines are printed and whose subtrees aren't yet, innermost last
    open_node_indices: [dynamic]int
    defer delete(open_node_indices)

    token_index := 0

    // a last step with no node, to print the tokens left after the last node starts
    for node_index in 0..=len(tree.nodes) {
        next_start := node_index < len(tree.nodes) ? int(tree.nodes[node_index].token_start) : len(source_file.token_list)

        // the tokens before the next node, each under the innermost open node that owns it (closing each node whose
        // subtree ends first)
        for {
            depth := len(open_node_indices)
            is_closing := depth > 0 && int(tree.nodes[open_node_indices[depth - 1]].subtree_end) <= node_index
            end := is_closing ? int(tree.nodes[open_node_indices[depth - 1]].token_end) : next_start

            for ; token_index < end; token_index += 1 {
                token := source_file.token_list[token_index]
                line, column := find_line_and_column(source_file, token.start)
                text := shared.slice_token_text(source_file.src, source_file.token_list, shared.TokenIndex(token_index))

                for _ in 0..<depth { io.write_string(writer, "  ") }

                fmt.wprintf(writer, "%v %d:%d %q\n", token.kind, line, column, text, flush = false)
            }

            if !is_closing { break }

            pop(&open_node_indices)
        }

        if node_index == len(tree.nodes) { break }

        node := tree.nodes[node_index]
        line, column := find_line_and_column(source_file, source_file.token_list[node.token_start].start)

        for _ in 0..<len(open_node_indices) { io.write_string(writer, "  ") }

        fmt.wprintf(writer, "%v %d:%d", node.kind, line, column, flush = false)

        if first_doc_indices[node_index] != -1 { io.write_string(writer, " docs") }

        for doc_index := first_doc_indices[node_index]; doc_index != -1; doc_index = next_doc_indices[doc_index] {
            doc_line, doc_column := find_line_and_column(source_file, source_file.token_list[tree.docs[doc_index].token_index].start)

            fmt.wprintf(writer, " %d:%d", doc_line, doc_column, flush = false)
        }

        io.write_byte(writer, '\n')

        append(&open_node_indices, node_index)
    }
}
