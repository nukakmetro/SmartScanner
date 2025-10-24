//
//  ContentView.swift
//  SmartScanner
//
//  Created by Айдар Тукаев on 10/24/25.
//

import SwiftUI
import CoreData

struct ContentView: View {
    @StateObject var layoutManager: LayoutManager = LayoutManager()
    
    var body: some View {
        TabView {
            NavigationView {
             
                BluetoothView()
                    .environmentObject(layoutManager)
                
            }
            .tabItem {
                Image(systemName: "dot.radiowaves.left.and.right")
                Text("Bluetooth")
            }
            .navigationViewStyle(StackNavigationViewStyle())
            
            NavigationView {
             
                WifiView()
                    .environmentObject(layoutManager)
            }
            .background(Color(hex:"#F9FDFD"))
            .tabItem {
                Image(systemName: "wifi")
                Text("Wi-fi")
            }
            .navigationViewStyle(StackNavigationViewStyle())
            
            NavigationView {
             
                ListView()
                    .environmentObject(layoutManager)
            }
            .tabItem {
                Image(systemName: "list.clipboard")
                Text("Results")
            }
            .navigationViewStyle(StackNavigationViewStyle())
            
            NavigationView {
             
                SettingsView()
                    .environmentObject(layoutManager)
            }
            .tabItem {
                Image(systemName: "gearshape")
                Text("Settings")
            }
            .navigationViewStyle(StackNavigationViewStyle())
        }
        .accentColor(Color(hex: "5EDED4"))
        .onAppear {
            layoutManager.safeAreaInsets = getSafeAreaInsets()
        }
        .onOrientationChange { orientation in
            layoutManager.safeAreaInsets = getSafeAreaInsets()
            layoutManager.orientation = orientation
            layoutManager.viewSize = UIScreen.main.bounds.size
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {

        return PreviewManager.showPreviews(for: [
            ContentView()
            .asPreview()
        ])
    }
}

extension ContentView {
    private func getSafeAreaInsets() -> EdgeInsets {
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let window = windowScene.windows.first else {
            return .init()
        }
        return window.safeAreaInsets.toEdgeInsets()
    }
}

