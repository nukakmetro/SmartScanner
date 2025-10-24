//
//  PreviewManager.swift
//  NasotkuApp
//
//  Created by Айдар Тукаев on 26.05.2025.
//

import SwiftUI

extension View {
    /// Метод оборачивает вью в AnyView для предпосмотра
    func asPreview() -> AnyView {
        AnyView(self)
    }
}

struct PreviewManager {
    static func showPreviews(
        for views: [AnyView]
    ) -> some View {
        Group {
            ForEach(0..<views.count, id: \.self) { index in
                views[index]
                    .previewDisplayName("Light")
                    .previewInterfaceOrientation(.portrait)
                    .environmentObject(LayoutManager(previewMode: true))
                
                views[index]
                    .preferredColorScheme(.dark)
                    .previewDisplayName("Dark")
                    .previewInterfaceOrientation(.portrait)
                    .environmentObject(LayoutManager(previewMode: true))

                views[index]
                    .previewDisplayName("Light landscapeLeft")
                    .previewInterfaceOrientation(.landscapeLeft)
                    .environmentObject(LayoutManager(previewMode: true))
            }
        }
    }
}

