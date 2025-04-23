//
//  SetupView.swift
//  meterios
//
//  (c) 2025 Martin "maride" Dessauer
//

import SwiftUI
import OSLog

struct SetupView: View {
    @AppStorage("meteHostAddr") private var meteHostAddr = ""
    @AppStorage("meteUserID") private var meteUserID = -1
    
    @State private var tmpAddress: String = "mete.chaosdorf.space"
    @State private var tmpUsers: Array<User> = []
    @State private var selectedUserID: Int = 0
    
    @FocusState private var connectionFiledFocused: Bool
    @State private var connectionStatus: String?
    @State private var connectionStatusColor: Color?
    @State private var connectionStatusIcon: String?
    @State private var connectionStatusVisible: Bool = false
    @State private var connectionStatusProgressVisible: Bool = false
    
    @State private var userListVisible: Bool = false
    @State private var saveButtonEnabled: Bool = false
    
    @Environment(\.dismiss) private var dismiss
    
    init() {
        if meteHostAddr != "" {
            self.tmpAddress = meteHostAddr
        }
    }
    
    func tryConnect() {
        // If there was a previous connection attempt, the user list and save button might still be visible - hide them again
        userListVisible = false
        saveButtonEnabled = false
        
        // Update status
        connectionStatus = String(format: String(localized: "CONNECTING_TO_FMT"), tmpAddress)
        connectionStatusIcon = "network"
        connectionStatusColor = .blue
        connectionStatusProgressVisible = true
        connectionStatusVisible = true
        
        // Connect to the server asynchronously
        Task {
            // Un-Focus the address field to hide keyboard
            connectionFiledFocused = false
            
            // Create test connector
            do {
                // Try out the connection
                tmpUsers = try await BackendConnector().GetUsers(baseAddr: tmpAddress)
                connectionStatus = String(localized: "CONNECTION_SUCCESSFUL")
                connectionStatusIcon = "checkmark.icloud.fill"
                connectionStatusColor = .green
                connectionStatusProgressVisible = false
                connectionStatusVisible = true
                userListVisible = true
            } catch {
                connectionStatus = error.localizedDescription
                connectionStatusIcon = "bolt.horizontal.circle.fill"
                connectionStatusColor = .red
                connectionStatusProgressVisible = false
                connectionStatusVisible = true
                let _ = Logger().error("Failed to connect to new backend \(tmpAddress): \(error)")
            }
        }
    }
    
    var body: some View {
        // Meterios banner
        ZStack {
            // Background color
            Color(.sRGB, red: 0, green: 57/255, blue: 132/255)
                .ignoresSafeArea()
                .frame(maxHeight: 200)
            
            // Logo and text
            HStack {
                Image(uiImage: UIImage(named: "mete-transparent")!)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(maxWidth: 100, maxHeight: 100)
                    .contentMargins(32.0)
                    .fixedSize()
                Spacer()
                VStack(alignment: .leading) {
                    Text(String(localized: "METERIOS")).font(.title).fontWeight(.heavy).foregroundStyle(.white)
                    Text(String(localized: "METERIOS_SLOGAN")).font(.title2).foregroundStyle(.white)
                }.fixedSize()
            }.fixedSize()
        }
        
        // Input fields
        Form {
            // Connection
            Section(content: {
                // Address field
                TextField(text: $tmpAddress, label: { Text(meteHostAddr) })
                    .textInputAutocapitalization(.never)
                    .disableAutocorrection(true)
                    .focused($connectionFiledFocused)
                    .onSubmit {
                        tryConnect()
                    }
                
                Button(String(localized: "CONNECT"), action: {
                    tryConnect()
                })
            }, header: {
                Text(String(localized: "CONNECTION"))
            }, footer: {
                // Status bar
                if connectionStatusVisible {
                    HStack {
                        // Status text
                        Label(
                            connectionStatus ?? "",
                            systemImage: connectionStatusIcon ?? "questionmark.diamond.fill"
                        ).foregroundStyle(connectionStatusColor ?? .red)
                        // Progress indicator
                        if connectionStatusProgressVisible {
                            ProgressView().frame(width: 8, height: 8)
                        }
                    }
                }
            })
            
            // User selection
            if userListVisible {
                Picker(String(localized: "ACCOUNT"), selection: $selectedUserID, content: {
                    ForEach(tmpUsers, id: \.self.meteID) { (user: User) in
                        Text(user.displayName).tag(user.displayName)
                    }
                })
                .onChange(of: selectedUserID, {
                    saveButtonEnabled = true
                })
            }
            
            // Save button
            Section {
                Button(action: {
                    meteHostAddr = tmpAddress
                    meteUserID = selectedUserID
                    dismiss()
                }) {
                    Text(String(localized: "SAVE_CONNECTION_SETTINGS")).frame(maxWidth: .infinity)
                }.tint(.green).disabled(!saveButtonEnabled)
            }
        }
    }
}
