package zen0__parser

// An open node
Marker :: struct {
    event_index: EventIndex,                      // The index of the marker's `Event_Tombstone` placeholder in `events`
    forward_child_event_index: Maybe(EventIndex), // The index of the completed node's `Event_Start` in `events`, if `precede` opened the marker over it
}
