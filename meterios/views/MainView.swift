//
//  MainView.swift
//  meterios
//
//  (c) 2025 Martin "maride" Dessauer
//

import SwiftUI
import OSLog

struct MainView: View {
    @State private var favouriteDrinks: Array<MeteClientDrink> = []
    @State private var availableDrinks: Array<MeteClientDrink> = []
    @State private var outOfOrderDrinks: Array<MeteClientDrink> = []
    
    private var account: Account = AccountManager.default.CurrentAccount()!
    
    @Environment(\.dismiss) var dismiss
    
    // Update pulls drinks off the backend and updates the user info (balance, name, profile pic)
    func update() {
        if AccountManager.default.CurrentAccount() == nil {
            return
        }

        Task {
            do {
                // Load user
                await account.Refresh()
                // Load drinks
                let drinks = try await account.GetDrinks()
                favouriteDrinks = drinks.filter({  AccountManager.default.CurrentAccount()!.IsFavourite($0.id) && $0.active })
                availableDrinks = drinks.filter({ !AccountManager.default.CurrentAccount()!.IsFavourite($0.id) && $0.active })
                outOfOrderDrinks = drinks.filter({ !$0.active })
            } catch {
                // TODO: Show user-facing error
            }
        }
    }

    func drinkSection(title: String, drinks: Array<MeteClientDrink>) -> some View {
        Section(header: Text(title)) {
            ForEach(drinks) { drink in
                NavigationLink(destination: {
                    DrinkDetail(drink: drink).onDisappear(perform: {
                        update()
                    })
                }, label: {
                    AsyncImageWithPlaceholder(url: URL(string: "https://\(account.address)/\(drink.logoURL)"), width: 32, height: 32)
                    Text(drink.name)
                })
            }
        }
    }
    
    var body: some View {
        NavigationView {
            List {
                // Account
                Section(header: Text(String(localized: "ACCOUNT"))) {
                    AccountButton(account: account, action: {
                        UIApplication.shared.open(URL(string: "https://\(account.address)/users/\(account.userID)")!)
                    })
                    Button(action: {
                        AccountManager.default.SelectAccount(nil)
                    }) {
                        Text(String(localized: "SWITCH_ACCOUNT")).frame(maxWidth: .infinity)
                    }
                }
                
                // Drinks list
                if !favouriteDrinks.isEmpty {
                    drinkSection(title: String(localized: "FAVOURITES"), drinks: favouriteDrinks)
                }
                if !availableDrinks.isEmpty {
                    drinkSection(title: String(localized: "AVAILABLE_DRINKS"), drinks: availableDrinks)
                }
                if !outOfOrderDrinks.isEmpty {
                    drinkSection(title: String(localized: "OUT_OF_STOCK_DRINKS"), drinks: outOfOrderDrinks)
                }
                // Catch a backend without drinks
                if favouriteDrinks.isEmpty && availableDrinks.isEmpty && outOfOrderDrinks.isEmpty {
                    Section(content: {}, footer: {
                        HStack(alignment: .center, content: {
                            Spacer()
                            VStack() {
                                Image(systemName: "bolt.horizontal.circle.fill").font(.title).foregroundStyle(.gray)
                                Spacer(minLength: 8)
                                Text(String(localized: "NO_DRINKS")).font(.title).foregroundStyle(.gray)
                            }
                            Spacer()
                        })
                    })
                }
            }.navigationTitle(String(localized: "METERIOS")).refreshable(action: {
                update()
            }).onAppear(perform: {
                update()
            })
        }
    }
}
