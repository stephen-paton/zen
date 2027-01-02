package zen0__parser

import "../shared"

// Builds the tree from the parser's events and diagnostics, consuming them in the process
//
// An `Event_Start` reached through a `forward_parent_distance` is turned into a tombstone
//
// Newlines at a node's edges belong to its parent, so every node but the root begins and ends with a token that isn't a
// newline (a node that took only newlines is empty, where it started)
build_tree :: proc(parser: ^Parser) -> (tree: shared.Tree) {
    ensure(len(parser.unfinished_marker_event_indices) == 0, "a marker was never finished")

    stack: [dynamic]UnfinishedNode
    defer delete(stack)

    // a node and its forward parents, innermost first
    kinds: [dynamic]shared.NodeKind
    defer delete(kinds)

    significant_pos := shared.SignificantTokenIndex(0)

    for i in 0..<len(parser.events) {
        switch event in parser.events[i] {
            case Event_Tombstone:
            case Event_Start:
                clear(&kinds)

                append(&kinds, event.kind)

                {
                    j := EventIndex(i)
                    distance := event.forward_parent_distance

                    for distance != EVENT_DISTANCE_NONE {
                        j += EventIndex(distance)

                        parent := parser.events[j].(Event_Start)

                        append(&kinds, parent.kind)

                        distance = parent.forward_parent_distance

                        parser.events[j] = Event_Tombstone {}
                    }
                }

                #reverse for kind in kinds {
                    if len(stack) == 0 { ensure(len(tree.nodes) == 0, "more than one root node") }

                    ensure(len(tree.nodes) < int(max(i32)), "too many nodes for 32-bit indices")

                    append(&tree.nodes, { kind = kind })
                    append(&stack, { node_index = shared.NodeIndex(len(tree.nodes) - 1), significant_start = significant_pos })
                }
            case Event_Finish:
                ensure(len(stack) > 0, "finish without start")

                unfinished := pop(&stack)
                node := &tree.nodes[unfinished.node_index]

                // the node's first and last tokens that aren't newlines (as positions, `last_pos` one past the last)
                first_pos := unfinished.significant_start
                last_pos := significant_pos

                for first_pos < last_pos && is_newline_at(parser, first_pos) { first_pos += 1 }
                for last_pos > first_pos && is_newline_at(parser, last_pos - 1) { last_pos -= 1 }

                if len(stack) == 0 {
                    node.token_start = 0
                    node.token_end = shared.TokenIndex(len(parser.token_list))
                }
                else if first_pos == last_pos {
                    node.token_start = parser.significant_token_indices[unfinished.significant_start]
                    node.token_end = node.token_start
                }
                else {
                    node.token_start = parser.significant_token_indices[first_pos]
                    node.token_end = parser.significant_token_indices[last_pos - 1] + 1
                }

                node.subtree_end = shared.NodeIndex(len(tree.nodes))
            case Event_Token:
                significant_pos += 1
        }
    }

    ensure(len(stack) == 0, "start without finish")

    tree.diagnostics = parser.diagnostics
    parser.diagnostics = {}

    return
}

// A node that `build_tree` has started and not yet finished
@(private="file")
UnfinishedNode :: struct {
    node_index: shared.NodeIndex,                    // The index of the node
    significant_start: shared.SignificantTokenIndex, // The parser position when the node started
}

// Returns whether the significant token at `pos` is a newline
@(private="file")
is_newline_at :: proc(parser: ^Parser, pos: shared.SignificantTokenIndex) -> (is: bool) {
    is = parser.token_list[parser.significant_token_indices[pos]].kind == ._Newline

    return
}
