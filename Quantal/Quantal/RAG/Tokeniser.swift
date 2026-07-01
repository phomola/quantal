//
//  Tokeniser.swift
//  Quantal
//
//  Created by Petr Homola on 01/07/2026.
//

import Foundation

struct Token {
    let form: String
    let isAlphanum: Bool
}

func tokenise(text: String) -> [Token] {
    var tokens = [Token]()
    var i = text.startIndex
    var s = text.startIndex
    let l = text.endIndex
    while i < l {
        let c = text[i]
        if !(c.isLetter || c.isNumber) {
            if s < i {
                tokens.append(Token(form: String(text[s..<i]), isAlphanum: true))
            }
            s = text.index(after: i)
            if !c.isWhitespace {
                tokens.append(Token(form: String(text[i..<s]), isAlphanum: false))
            }
        }
        i = text.index(after: i)
    }
    if s < i {
        tokens.append(Token(form: String(text[s..<i]), isAlphanum: true))
    }
    return tokens
}

func getTerms(from tokens: [Token]) -> [String] {
    var ts = [String]()
    ts.reserveCapacity(tokens.count)
    for t in tokens {
        if t.isAlphanum {
            ts.append(t.form)
        }
    }
    return ts
}
