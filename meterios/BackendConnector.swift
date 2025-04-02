//
//  BackendConnector.swift
//  meterios
//
//  (c) 2025 Martin "maride" Dessauer
//

import Foundation

enum BackendConnectorError: Error {
    case StatusCodeLooksBad(explanation: String)
}

class BackendConnector {
    // GetDrinks returns the list of drinks available at the backend
    func GetDrinks(baseAddr: String) async throws -> Array<Drink> {
        // Send HTTP request to the drinks endpoint
        let url = URL(string: "https://\(baseAddr)/api/v1/drinks")
        let (data, _) = try await URLSession.shared.data(from: url!)
        
        // Decode JSON to array of drinks
        let decoder = JSONDecoder()
        let drinks = try decoder.decode([Drink].self, from: data)
        
        return drinks
    }
    
    // GetUser returns the user object for the given ID<
    func GetUser(baseAddr: String, userID: Int) async throws -> User {
        // Send HTTP request to the user endpoint
        let url = URL(string: "https://\(baseAddr)/api/v1/users/\(userID).json")
        let (data, _) = try await URLSession.shared.data(from: url!)
        
        // Decode JSON to array of drinks
        let decoder = JSONDecoder()
        let user = try decoder.decode(User.self, from: data)
        
        return user
    }
    
    // GetUsers returns all users registered at the backend
    func GetUsers(baseAddr: String) async throws -> Array<User> {
        // Send HTTP request to the user endpoint
        let url = URL(string: "https://\(baseAddr)/api/v1/users.json")
        let (data, _) = try await URLSession.shared.data(from: url!)
        
        // Decode JSON to array of drinks
        let decoder = JSONDecoder()
        let users = try decoder.decode([User].self, from: data)
        
        return users
    }
    
    // BookDrink subtracts the recommended price off the balance from the user given by ID
    func BookDrink(baseAddr: String, userID: Int, drinkID: Int) async throws {
        // Send HTTP request to the user endpoint
        let url = URL(string: "https://\(baseAddr)/api/v1/users/\(userID)/buy.json?drink=\(drinkID)")
        let (_, response) = try await URLSession.shared.data(from: url!)
        
        // Check status code
        let statusCode = (response as? HTTPURLResponse)?.statusCode
        if statusCode != 204 {
            throw BackendConnectorError.StatusCodeLooksBad(explanation: "Failed to book drink \(drinkID) for user \(userID)@\(baseAddr): HTTP status code \(statusCode) received for \(url)")
        }

    }
}
