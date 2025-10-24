//
//  CustomExpandableView.swift
//  SmartScanner
//
//  Created by Айдар Тукаев on 10/24/25.
//

import SwiftUI

struct CustomExpandableView<Content: View>: View {
    
    var text: String = ""
    var textExpanded: String {
        isExpanded ? text + "скрыть" : text + "показать"
    }
    
    @State private var isExpanded = false
    let content: () -> Content // замыкание для контента

    var body: some View {
        VStack(alignment: .leading) {
            Button(action: {
                withAnimation {
                    isExpanded.toggle()
                }
            }) {
                HStack {
                    Text(textExpanded)
                        .foregroundColor(.primary)
                    Spacer()
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .foregroundColor(.primary)
                }
            }
            .padding(.horizontal, 18)
            .padding(.vertical)

            if isExpanded {
                content()
            }
        }
    }
}

struct CustomExpandableView_Previews: PreviewProvider {
    static var previews: some View {

        return PreviewManager.showPreviews(for: [
            CustomExpandableView {
                Text("vdvd")
            }
            .asPreview()
        ])
    }
}
