package zen0__tests__parser

import "../../src/parser"

ExpectedDoc :: struct {
    comment: string,       // The doc comment's text
    kind: parser.NodeKind, // The documented node's kind
    text: string,          // The documented node's text
}
