package zen0__parser

import "../shared"

// Attaches each doc comment to the item it documents, recording a diagnostic for any that documents nothing
//
// `|>` documents the next item (with whitespace, newlines and comments between them)
//
// `|<` documents the previous item (with whitespace, newlines, comments and commas between them)
//
// `|^` documents the file (and must come before the first item)
//
// Where several items start or end at the same token (which only happens after an error, such as an unclosed brace),
// the innermost one is documented
attach_docs :: proc(tree: ^shared.Tree, token_list: []shared.Token) {
    // the innermost item starting at, and ending just after, each token (or `NODE_INDEX_NONE`)
    starting := make([]shared.NodeIndex, len(token_list))
    defer delete(starting)

    ending := make([]shared.NodeIndex, len(token_list))
    defer delete(ending)

    for i in 0..<len(token_list) {
        starting[i] = NODE_INDEX_NONE
        ending[i] = NODE_INDEX_NONE
    }

    first_item_start := shared.TokenIndex(len(token_list))

    // in preorder, so an inner item overwrites any outer one at the same token
    for node, i in tree.nodes {
        if !is_documentable(node.kind) { continue }

        starting[node.token_start] = shared.NodeIndex(i)
        ending[node.token_end - 1] = shared.NodeIndex(i)

        first_item_start = min(first_item_start, node.token_start)
    }

    for token, i in token_list {
        token_index := shared.TokenIndex(i)
        node_index := NODE_INDEX_NONE

        #partial switch token.kind {
            case ._Comment_Doc_File:
                if token_index < first_item_start { node_index = 0 }
                else {
                    append(&tree.diagnostics, shared.Diagnostic_DocFileLate { token_index = token_index })

                    continue
                }
            case ._Comment_Doc_Next:
                j := i + 1

                for j < len(token_list) && is_allowed_between_doc_and_item(token_list[j].kind) { j += 1 }

                if j < len(token_list) { node_index = starting[j] }
            case ._Comment_Doc_Prev:
                j := i - 1

                for j >= 0 && (is_allowed_between_doc_and_item(token_list[j].kind) || token_list[j].kind == ._Comma) { j -= 1 }

                if j >= 0 { node_index = ending[j] }
            case:
                continue
        }

        if node_index == NODE_INDEX_NONE {
            append(&tree.diagnostics, shared.Diagnostic_DocOrphan { token_index = token_index })

            continue
        }

        append(&tree.docs, { token_index = token_index, node_index = node_index })
    }
}

// The node index that stands for none
@(private="file")
NODE_INDEX_NONE :: shared.NodeIndex(-1)

// Returns whether a node of `kind` can be documented
@(private="file")
is_documentable :: proc(kind: shared.NodeKind) -> (is: bool) {
    #partial switch kind {
        case ._Declaration, ._Unsettled_BraceListItem:
            is = true
    }

    return
}

// Returns whether a token of `kind` is allowed between a doc comment and the item it documents
@(private="file")
is_allowed_between_doc_and_item :: proc(kind: shared.TokenKind) -> (is: bool) {
    #partial switch kind {
        case ._Whitespace, ._Newline, ._Comment, ._Comment_Doc_File, ._Comment_Doc_Next, ._Comment_Doc_Prev:
            is = true
    }

    return
}
