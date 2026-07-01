//
//  BM25.swift
//  Quantal
//
//  Created by Petr Homola on 01/07/2026.
//

import Foundation

struct Document: Identifiable {
    let id: String
    let text: String
    let length: Int
    let tf: [String: Int]
    
    init(id: String, text: String) {
        var l = 0
        var tf = [String: Int]()
        for t in tokenise(text: text) {
            if !t.isAlphanum {
                continue
            }
            let f = t.form
            tf[f] = tf[f, default: 0] + 1
            l += 1
        }
        self.id = id
        self.text = text
        self.length = l
        self.tf = tf
    }
    
    func getTF(_ q: String) -> Double? {
        if let f = tf[q] {
            return Double(f)
        }
        return nil
    }
    
    func score(_ q: String, idf: Double, k1: Double, b: Double, avgDocLen: Double) -> Double {
        guard let f = getTF(q) else { return 0 }
        return idf * f * (k1 + 1) / (f + k1*(1-b+b*Double(length)/avgDocLen))
    }
}

struct ScoredDocument {
    let score: Double
    let document: Document
}

class Corpus {
    var documents = [Document]()
    var fullLength = 0
    var avgDocLength = 0.0
    var nq = [String: Int]()
    
    func add(document doc: Document) {
        documents.append(doc)
        fullLength += doc.length
        avgDocLength = Double(fullLength) / Double(documents.count)
        for q in doc.tf.keys {
            nq[q] = nq[q, default: 0] + 1
        }
    }
    
    func getIDF(_ q: String) -> Double {
        let nqCount = Double(nq[q, default: 0])
        return log((Double(documents.count) - nqCount + 0.5) / (nqCount + 0.5) + 1)
    }
    
    func score(document doc: Document, q: String, k1: Double, b: Double) -> Double {
        return doc.score(q, idf: getIDF(q), k1: k1, b: b, avgDocLen: avgDocLength)
    }
    
    func searchOne(_ q: String, k1: Double, b: Double) -> [ScoredDocument] {
        var scoredDocs = [ScoredDocument]()
        for doc in documents {
            let score = score(document: doc, q: q, k1: k1, b: b)
            scoredDocs.append(ScoredDocument(score: score, document: doc))
        }
        scoredDocs.sort {
            $0.score > $1.score
        }
        return scoredDocs
    }
    
    func searchMore(_ qs: [String], k1: Double, b: Double) -> [ScoredDocument] {
        var scoredDocs = [ScoredDocument]()
        for doc in documents {
            var score: Double = 0.0
            for q in qs {
                score += self.score(document: doc, q: q, k1: k1, b: b)
            }
            scoredDocs.append(ScoredDocument(score: score, document: doc))
        }
        scoredDocs.sort {
            $0.score > $1.score
        }
        return scoredDocs
    }
}
