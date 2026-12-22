package zen0__parser

// Something the parser records, for `build_tree` to turn into the tree
Event :: union #no_nil {
    Event_Tombstone,
    Event_Start,
    Event_Finish,
    Event_Token,
    Event_Error,
}
