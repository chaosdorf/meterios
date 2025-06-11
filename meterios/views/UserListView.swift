//
//  UserListView.swift
//  meterios
//
//  (c) 2025 Martin "maride" Dessauer
//

import SwiftUI

struct UserListView: View {
    var body: some View {
        NavigationView {
            VStack {
                List {
                    ForEach(AccountManager.default.Accounts) { acc in
                        AccountButton(account: acc, action: {
                            AccountManager.default.SelectAccount(acc)
                        })
                    }
                    .onDelete { indexSet in
                        AccountManager.default.RemoveAccount(indexSet.first!)
                    }
                }.onAppear(perform: {
                    Task {
                        await AccountManager.default.RefreshAll()
                    }
                })
            }
            .navigationTitle("ACCOUNTS")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                NavigationLink(destination: {
                    SetupView()
                }, label: {
                    Image(systemName: "plus")
                })
            }
        }
    }
}
