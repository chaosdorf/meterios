//
//  DrinkDetailView.swift
//  meterios
//
//  (c) 2025 Martin "maride" Dessauer
//

import SwiftUI
import OSLog

struct DrinkDetail: View {
    private var drink: MeteClientDrink
    @State private var drinkAmount: Int = 1
    @State var shouldShowTransactionSheet = false
    @State var overrideDeactivatedState: Bool = false

    @State var isFavourite: Bool = false

    @Environment(\.dismiss) private var dismiss

    init(drink: MeteClientDrink) {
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
                            AsyncImageWithPlaceholder(url: URL(string: "https://\(AccountManager.default.CurrentAccount()!.address)/\(drink.logoURL)"), width: 300, height: 300).fixedSize()

                            // Basic drink information
                            VStack(alignment: .center) {
                                Text("\(drink.name)").font(.largeTitle).fontWeight(.bold)
                                HStack {
                                    VStack {
                                        if drink.caffeine != nil {
                                            Text(String(format: "%img", drink.caffeine!)).fontWeight(.bold)
                                        } else {
                                            Text("? mg").fontWeight(.bold)
                                        }
                                        Text(String(localized: "CAFFEINE")).fontWeight(Font.Weight.thin)
                                    }.fixedSize()
                                    Divider()
                                    VStack {
                                        if drink.price != nil {
                                            Text(drink.price!.formatted(.currency(code: "EUR"))).fontWeight(.bold)
                                        } else {
                                            Text("? €").fontWeight(.bold)
                                        }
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
                            isFavourite = AccountManager.default.CurrentAccount()!.IsFavourite(drink.id)
                        })
                        .onDisappear(perform: {
                            AccountManager.default.CurrentAccount()!.SetFavourite(drinkID: self.drink.id, shouldBeFavourite: isFavourite)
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
                        if self.drink.price != nil {
                            Text((self.drink.price! * Float(self.drinkAmount)).formatted(.currency(code: "EUR"))).fontWeight(.bold)
                        } else {
                            Text(String(localized: "NO_PRICE")).fontWeight(.bold)
                        }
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
