package zen0__parser

// A closed node
CompletedMarker :: struct {
    event_index: EventIndex, // The index of the marker's `Event_Start` in `events`
}
