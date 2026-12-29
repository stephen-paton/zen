package zen0__parser

// Where recovery stops in a list item (the next `,`, the list's closer, or an enclosing closer when the list's own is
// missing)
LIST_ITEM_RECOVERY :: DELIMITER_CLOSERS + { ._Comma }
