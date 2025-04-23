//
//  DrinkDetailView.swift
//  meterios
//
//  (c) 2025 Martin "maride" Dessauer
//

import SwiftUI
import OSLog

struct DrinkDetail: View {
    @AppStorage("meteHostAddr") private var meteHostAddr = ""
    @AppStorage("meteUserID") private var meteUserID = -1
    
    private var drink: Drink
    @State private var drinkAmount: Int = 1
    @State var shouldShowTransactionSheet = false
    @State var overrideDeactivatedState: Bool = false
    
    @State var isFavourite: Bool = false
    
    @Environment(\.dismiss) private var dismiss
    
    init(drink: Drink) {
        self.drink = drink
    }
    
    var body: some View {
        List() {
            // Drink details
            Section() {
                HStack {
                    Spacer()
                    VStack() {
                        // Displays the drink image asynchronously
                        AsyncImage(url: URL(string: "https://\(meteHostAddr)/\(drink.logoURL)")) { phase in
                            if let image = phase.image {
                                // Image loaded
                                image
                                    .resizable()
                                    .aspectRatio(contentMode: .fit)
                                    .frame(width: 300, height: 300)
                                    .clipShape(RoundedRectangle(cornerRadius: 8.0))
                            } else if phase.error != nil {
                                // Error, display a dummy image (question mark)
                                let _ = Logger().error("Failed to load drink image for \(drink.name): \(phase.error)")
                                ZStack {
                                    RoundedRectangle(cornerRadius: 8.0).foregroundStyle(.white).tint(.gray).frame(width: 300, height: 300)
                                    Text("?").fontWeight(.bold)
                                }
                            } else {
                                // Loading Placeholder
                                ZStack {
                                    RoundedRectangle(cornerRadius: 8.0).foregroundStyle(.white).tint(.gray).frame(width: 300, height: 300)
                                    ProgressView()
                                }
                            }
                        }.fixedSize()
                        
                        // Basic drink information
                        VStack(alignment: .center) {
                            Text("\(drink.name)").font(.largeTitle).fontWeight(.bold)
                            HStack {
                                VStack {
                                    Text(String(format: "%img", drink.caffeine)).fontWeight(.bold)
                                    Text(String(localized: "CAFFEINE")).fontWeight(Font.Weight.thin)
                                }.fixedSize()
                                Divider()
                                VStack {
                                    Text(drink.GetPrice().formatted(.currency(code: "EUR"))).fontWeight(.bold)
                                    Text(String(localized: "PRICE")).fontWeight(Font.Weight.thin)
                                }
                            }
                        }
                    }.fixedSize()
                    Spacer()
                }
            }
            
            // Favourites
            Section() {
                Toggle(String(localized: "FAVOURITE"), isOn: $isFavourite).toggleStyle(SwitchToggleStyle(tint: .blue))
                    .onAppear(perform: {
                        isFavourite = FavouritesManager.default.IsFavourite(drink.id)
                    })
                    .onDisappear(perform: {
                        FavouritesManager.default.SetFavourite(drinkID: self.drink.id, shouldBeFavourite: isFavourite)
                    })
            }
            
            // Summary
            Section {
                Stepper(String(format: String(localized: "AMOUNT_FMT"), self.drinkAmount), onIncrement: {
                    if self.drinkAmount < 10 {
                        self.drinkAmount += 1
                    }
                }, onDecrement: {
                    if self.drinkAmount > 1 {
                        self.drinkAmount -= 1
                    }
                })
                HStack {
                    Text(String(localized: "TOTAL_SUM"))
                    Spacer()
                    Text((self.drink.GetPrice() * Float(self.drinkAmount)).formatted(.currency(code: "EUR"))).fontWeight(.bold)
                }
            }
            
            // Warning for inactive bewerages
            if !drink.active {
                Section(
                    header: Text(String(format: String(localized: "INACTIVE_FMT"), drink.name)),
                    content: {
                        Toggle(String(format: String(localized: "AVAILABLE_FMT"), drink.name), isOn: $overrideDeactivatedState).toggleStyle(SwitchToggleStyle(tint: .green))
                })
            }
            
            // Pick button
            Button(action: {
                // Open the transaction sheet
                shouldShowTransactionSheet = true
            }) {
                Text(String(localized: "POISON_PICKED")).frame(maxWidth: .infinity)
            }.tint(.green).disabled(!drink.active && !overrideDeactivatedState)
        }
        
        // Transaction sheet
        .sheet(isPresented: $shouldShowTransactionSheet) {
            // Sheet dismissed - dismiss detail perspective as well.
            dismiss()
        } content: {
            TransactionView(drinkID: drink.id, drinkAmount: drinkAmount).interactiveDismissDisabled()
        }
    }
}
