//
//  Drink.swift
//  meterios
//
//  (c) 2025 Martin "maride" Dessauer
//

import SwiftUI

struct Drink: Identifiable, Decodable {
    var id: Int
    var name: String
    var logoURL: String = ""
    var price: Float = 0.00
    var bottle_size: Float = 0.00
    var caffeine: Int = 0
    var active: Bool = true
    
    // KeyMap is an enum covering the field names as used by SpaceMarket API
    private enum KeyMap : String, CodingKey { case id, name, bottle_size, caffeine, price, active, logo_url }

    // Init function to be used with JSONDecoder, converting from SpaceMarket API's strange types to proper types
    init(from decoder : Decoder) throws {
        let container = try decoder.container(keyedBy: KeyMap.self)
        self.id = try container.decode(Int.self, forKey: .id)
        self.name = try container.decode(String.self, forKey: .name)
        self.bottle_size = Float(try container.decode(String.self, forKey: .bottle_size)) ?? 0.00
        self.caffeine = (try? container.decode(Int.self, forKey: .caffeine)) ?? 0
        self.price = Float(try container.decode(String.self, forKey: .price)) ?? 9999.99
        self.active = (try? container.decode(Bool.self, forKey: .active)) ?? false
        self.logoURL = (try? container.decode(String.self, forKey: .logo_url)) ?? ""
    }
}
