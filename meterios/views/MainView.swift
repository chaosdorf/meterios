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
    @State private var user: User = User.init(meteID: 0, displayName: "", displayImageURL: "", balance: 0.00)
    
    @Environment(\.dismiss) var dismiss
    
    // Update pulls drinks off the backend and updates the user info (balance, name, profile pic)
    func update() {
        Task {
            do {
                user = try await BackendConnector().GetUser(baseAddr: meteHostAddr, userID: meteUserID)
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
                    AsyncImage(url: URL(string: "https://\(meteHostAddr)/\(drink.logoURL)")) { phase in
                        if let image = phase.image {
                            // Image loaded
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(width: 32, height: 32)
                                .clipShape(RoundedRectangle(cornerRadius: 8.0))
                        } else if phase.error != nil {
                            // Error, display a dummy image (question mark)
                            let _ = Logger().error("Failed to load drink image for \(drink.name): \(phase.error)")
                            ZStack {
                                RoundedRectangle(cornerRadius: 8.0).foregroundStyle(.white).tint(.gray).frame(width: 32, height: 32)
                                Text("?").fontWeight(.bold)
                            }
                        } else {
                            // Loading Placeholder
                            ZStack {
                                RoundedRectangle(cornerRadius: 8.0).foregroundStyle(.white).tint(.gray).frame(width: 32, height: 32)
                                ProgressView()
                            }
                        }
                    }.fixedSize()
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
                            NavigationLink(destination: UserDetailView(user: user)) {
                                Button(action: {
                                    dismiss()
                                }) {
                                    HStack {
                                        // Profile Image
                                        AsyncImage(
                                            url: URL(string: user.displayImageURL),
                                            content: { image in image.resizable().aspectRatio(contentMode: .fill).frame(width: 64, height: 64).clipShape(Circle()) },
                                            placeholder: {
                                                ZStack {
                                                    Circle().fill(.gray).frame(width: 64, height: 64)
                                                    ProgressView()
                                                }
                                            }
                                        ).fixedSize()
                                        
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
