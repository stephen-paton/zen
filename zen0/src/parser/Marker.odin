package zen0__parser

// A started node
Marker :: struct {
    event_index: EventIndex,                      // The index of the marker's `Event_Tombstone` placeholder in `events`
    forward_child_event_index: Maybe(EventIndex), // The index of the finished node's `Event_Start` in `events` (if `start_parent_node` started the marker over it)
}
