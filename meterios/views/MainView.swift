//
//  MainView.swift
//  meterios
//
//  (c) 2025 Martin "maride" Dessauer
//

import SwiftUI
import OSLog

struct MainView: View {
    @AppStorage("meteHostAddr") private var meteHostAddr = ""
    @AppStorage("meteUserID") private var meteUserID = -1
    
    @State private var favouriteDrinks: Array<Drink> = []
    @State private var availableDrinks: Array<Drink> = []
    @State private var outOfOrderDrinks: Array<Drink> = []
    @State private var user: User?
    
    @Environment(\.dismiss) var dismiss
    
    // Update pulls drinks off the backend and updates the user info (balance, name, profile pic)
    func update() {
        Task {
            do {
                // Load user
                user = try await BackendConnector().GetUser(baseAddr: meteHostAddr, userID: meteUserID)
                // Load drinks
                let drinks = try await BackendConnector().GetDrinks(baseAddr: meteHostAddr)
                favouriteDrinks = drinks.filter({ FavouritesManager.default.IsFavourite($0.id) && $0.active })
                availableDrinks = drinks.filter({ !FavouritesManager.default.IsFavourite($0.id) && $0.active })
                outOfOrderDrinks = drinks.filter({ !$0.active })
            } catch {
                let _ = Logger().error("Failed to update from \(meteHostAddr): \(error)")
            }
        }
    }
    
    func drinkSection(title: String, drinks: Array<Drink>) -> some View {
        Section(header: Text(title)) {
            ForEach(drinks) { drink in
                NavigationLink(destination: {
                    DrinkDetail(drink: drink).onDisappear(perform: {
                        update()
                    })
                }, label: {
                    AsyncImageWithPlaceholder(url: URL(string: "https://\(meteHostAddr)/\(drink.logoURL)"), width: 32, height: 32)
                    Text(drink.name)
                })
            }
        }
    }

    var body: some View {
        ScrollViewReader { scrollViewReader in
            NavigationView {
                VStack(alignment: .leading) {
                    List () {
                        // Account
                        Section(header: Text(String(localized: "ACCOUNT")).id("topAnchor")) {
                            NavigationLink(destination: UserDetailView(user: user!)) {
                                Button(action: {
                                    dismiss()
                                }) {
                                    HStack {
                                        // Profile Image
                                        AsyncImageWithPlaceholder(url: URL(string: user!.displayImageURL), width: 64, height: 64).clipShape(Circle()).fixedSize()
                                        Spacer(minLength: 16.0)
                                        
                                        // Account, Address & Balance
                                        VStack(alignment: .leading) {
                                            HStack {
                                                Text(user.displayName).fontWeight(.bold)
                                                Divider()
                                                Text(user.balance.formatted(.currency(code: "EUR"))).foregroundStyle(user.balance > 0 ? .green : .red)
                                            }.fixedSize()
                                            Text("\(meteHostAddr)").fontWeight(.thin)
                                        }.fixedSize()
                                    }.fixedSize()
                                }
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
                    })
                }
            }.onAppear(perform: {
                update()
            })
        }
    }
}
