package zen0__tests__parser

import "../../src/shared"

ExpectedDoc :: struct {
    comment: string,       // The doc comment's text
    kind: shared.NodeKind, // The documented node's kind
    text: string,          // The documented node's text
}
