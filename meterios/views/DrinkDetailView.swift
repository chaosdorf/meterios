//
//  DrinkDetailView.swift
//  meterios
//
//  (c) 2025 Martin "maride" Dessauer
//

import SwiftUI
import OSLog

struct DrinkDetail: View {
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
        if AccountManager.default.CurrentAccount() != nil {
            List() {
                // Drink details
                Section() {
                    HStack {
                        Spacer()
                        VStack() {
                            // Displays the drink image asynchronously
                            AsyncImageWithPlaceholder(url: URL(string: "https://\(AccountManager.default.CurrentAccount()!.GetAccount().GetAddress())/\(drink.logoURL)"), width: 300, height: 300).fixedSize()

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
}
