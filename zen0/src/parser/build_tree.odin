package zen0__parser

import "../shared"

// Build the tree from the parser's events, consuming them in the process
//
// An `Event_Start` reached through a `forward_parent_distance` is turned into a tombstone
build_tree :: proc(parser: ^Parser) -> (tree: shared.Tree) {
    stack: [dynamic]OpenNode
    defer delete(stack)

    // a node and its forward parents, innermost first
    kinds: [dynamic]shared.NodeKind
    defer delete(kinds)

    significant_pos := 0

    for i in 0..<len(parser.events) {
        switch event in parser.events[i] {
            case Event_Tombstone:
            case Event_Start:
                clear(&kinds)

                append(&kinds, event.kind)

                {
                    j := i
                    distance := event.forward_parent_distance
                
                    for distance != 0 {
                        j += distance

                        parent := parser.events[j].(Event_Start)

                        append(&kinds, parent.kind)

                        distance = parent.forward_parent_distance

                        parser.events[j] = Event_Tombstone {}
                    }
                }

                #reverse for kind in kinds {
                    token_start := i32(0)

                    if len(stack) == 0 { assert(len(tree.nodes) == 0, "more than one root node") }
                    else { token_start = parser.significant_indices[significant_pos] }

                    assert(len(tree.nodes) < int(max(i32)), "too many nodes for 32-bit indices")

                    append(&tree.nodes, { kind = kind, token_start = token_start })
                    append(&stack, { node_index = len(tree.nodes) - 1, significant_start = significant_pos })
                }
            case Event_Finish:
                assert(len(stack) > 0, "finish without start")

                open := pop(&stack)
                node := &tree.nodes[open.node_index]

                if len(stack) == 0 { node.token_end = i32(len(parser.token_list)) }
                else if significant_pos == open.significant_start { node.token_end = node.token_start }
                else { node.token_end = parser.significant_indices[significant_pos - 1] + 1 }

                node.subtree_end = i32(len(tree.nodes))
            case Event_Token:
                significant_pos += 1
            case Event_Error:
                append(&tree.diagnostics, { problem = event.problem, token_index = parser.significant_indices[significant_pos] })
        }
    }

    assert(len(stack) == 0, "start without finish")

    return
}
