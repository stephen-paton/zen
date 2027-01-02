package zen0__parser

// A finished node
FinishedMarker :: struct {
    event_index: EventIndex, // The index of the marker's `Event_Start` in `events`
}
