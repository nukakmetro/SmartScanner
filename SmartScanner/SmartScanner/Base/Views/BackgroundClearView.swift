//
//  ClearView.swift
//  SmartScanner
//
//  Created by Айдар Тукаев on 10/24/25.
//

import SwiftUI

struct ClearView: UIViewRepresentable {
    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        DispatchQueue.main.async {
            view.superview?.superview?.backgroundColor = .clear
        }
        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {}
}

struct BackgroundClearView<Content: View>: View {
    
    @Binding var showBackground: Bool
    
    var content: () -> Content

    var body: some View {
        content()
            .background(
                ZStack {
                    ClearView()
                    
                    if showBackground {
                        Color.black
                            .opacity(0.5)
                            .ignoresSafeArea(.all)
                    }
                }
            )
            .onAppear {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    withAnimation {
                        showBackground = true
                    }
                }
            }
    }
}
