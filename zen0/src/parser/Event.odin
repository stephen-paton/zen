package zen0__parser

Event :: union #no_nil {
    EventTombstone,
    EventStart,
    EventFinish,
    EventToken,
    EventError,
}
