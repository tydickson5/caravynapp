//
//  AccountSettingsView.swift
//  caravyn
//
//  Created by Ty Dickson on 7/15/26.
//

import SwiftUI

struct AccountSettingsView: View {
    
    @EnvironmentObject var authStore: AuthStore
    var userService = UserService()
    
    @State var newUsername: String = ""
    
    @State var userNotificationSettings: UserNotificationSettings? = nil
    var notificationSettingsService = NotificationSettingsService()
    
    @State var showAlert = false
    @State var showDeleteAlert = false
    
    var body: some View{
        
        NavigationStack{
            Form {
                Section("Username"){
                    HStack{
                        Text(authStore.user?.username ?? "")
                        
                    }
                    HStack{
                        TextField("New Username", text: $newUsername)
                            .padding(5)
                        
                        Spacer()
                        Button(action: {
                            Task{
                                if let userId = authStore.user?.id {
                                    do {
                                        try await userService.changeUsername(userId: userId, newUsername: newUsername)
                                        authStore.updateUsername(newUsername: newUsername)
                                        newUsername = ""
                                        
                                    } catch {
                                        ToastManager.shared.error("Error updating username")
                                        return
                                    }
                                    
                                }
                                
                            }
                        }){
                            Text("Update")
                                .tint(.white)
                                .frame(height:1)
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(.dark)
                                .stroke(Color.dark.opacity(0.5), lineWidth: 2)
                        )
                    }
                    
                }
                Section("Default view when openning app"){
                    DefaultView()
                }
                Section("Notifications") {
                    if let user = authStore.user,
                       let settingsBinding = Binding($userNotificationSettings) {
                        NavigationLink {
                            NotificationSettingsView(settings: settingsBinding, user: user)
                        } label: {
                            Text("Notification settings")
                        }
                    }
                }
                Section("Share app"){
                    ShareLink(item: "Join Caravyn Beta Testing! https://testflight.apple.com/join/PxBqJVAG"){
                        Label("Share App", systemImage: "square.and.arrow.up")
                            .foregroundStyle(Color.lightBlue)
                    }
                    .tint(Color.lightBlue)
                }
                if let userId = authStore.user?.id {
                    Section("Make Suggestion"){
                        AppSuggestionElement(userId: userId)
                    }
                }
                
                Section("Account"){
                    
                    //logout
                    Button(action:{
                        showAlert.toggle()
                    }){
                        HStack{
                            Text("Log out")
                            Spacer()
                            Image(systemName: "chevron.right")
                            
                        }
                        .tint(Color.red)
                        
                    }
                    .alert(isPresented: $showAlert){
                        Alert(title: Text("Log out"), message: Text("Are you sure you want to log out?"), primaryButton: .destructive(Text("Log out")){
                            Task{
                                await authStore.logOut()
                            }
                        }, secondaryButton: .cancel())
                    }
                    
                    //delete account
                    Button(action:{
                        showDeleteAlert.toggle()
                    }){
                        HStack{
                            Text("Delete account")
                            Spacer()
                            Image(systemName: "chevron.right")
                            
                        }
                        .tint(Color.red)
                    }
                    .alert(isPresented: $showDeleteAlert){
                        Alert(title: Text("Delete"), message: Text("Are you sure you want to delete your account? This is irreversible and will delete all information associated with this account."), primaryButton: .destructive(Text("Delete")){
                            Task{
                                
                                await authStore.deleteAccount()
                            }
                        }, secondaryButton: .cancel())
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color.background)
        }
        .background(Color.background)
        .task {
            if let userId = authStore.user?.id {
                userNotificationSettings = await notificationSettingsService.getNotificationSettings(userId: userId)
                print(userNotificationSettings)
            }
            
        }
    }
}
