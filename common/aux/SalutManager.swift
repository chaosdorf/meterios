//
//  SalutManager.swift
//  meterios
//
//  (c) 2025 Martin "maride" Dessauer
//

/// **SalutManager** provides random salutes from all over the world.
class SalutManager {
    static let salutes: Array<String> = [
        "Prost!", "Guten!", "Kippis!", "Cheers!", "Chin-Chin!", "Zum Wohl!", "Salut!", "לחיים",
        "Jamas!", // thanks cocorilla
        "Budmo!", "за здоровье!", "Sláinte!", "乾杯", "Noroc!", // thanks ChaosAyumi
    ]
    
    static func getSalute() -> String {
        return salutes[Int.random(in: 0..<salutes.count)]
    }
}
