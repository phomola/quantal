//
//  RRF.swift
//  Quantal
//
//  Created by Petr Homola on 01/07/2026.
//

import Foundation

func rrf(ranks: [Int], k: Double) -> Double {
    var score: Double = 0.0
    for r in ranks {
        score += 1 / (k + Double(r))
    }
    return score
}
