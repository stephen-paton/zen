package zen0__parser

Event :: union #no_nil {
    Event_Tombstone,
    Event_Start,
    Event_Finish,
    Event_Token,
    Event_Error,
}
