//
//  SettingsView.swift
//  SmartScanner
//
//  Created by Айдар Тукаев on 10/24/25.
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var layoutManager: LayoutManager
    @StateObject var viewModel: SettingsViewModel = SettingsViewModel()

    var body: some View {
        VStack {
            VStack(alignment: .leading) {
                Text("Настройки")
                    .font(.golos(size: 24))
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.horizontal)
            .padding(.vertical, 8)
            .background(Color(hex: "DEF5F5"))
            
            ScrollView(.vertical) {
                Button {
                    viewModel.trigger(.processedTappedClear)
                } label: {
                    Text("Очистить")
                        .font(.golos(size: 16))
                        .foregroundStyle(.foreground)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                }
                .background(Color(hex: "95E9E3"))
                .cornerRadius(20)
                .padding(.bottom, 8)
            }
        }
    }
}

struct SettingsView_Previews: PreviewProvider {
    static var previews: some View {
        let viewModel = SettingsViewModel()
        return PreviewManager.showPreviews(for: [
            NavigationView {
                SettingsView(viewModel: viewModel)
            }
            .asPreview()
        ])
    }
}
