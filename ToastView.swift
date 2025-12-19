//
//  ToastView.swift
//  HabitSnap
//
//  Created by Nazarbek on 18.12.2025.
//

import SwiftUI

struct ToastView: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.subheadline)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(.ultraThinMaterial)
            .clipShape(Capsule())
            .shadow(radius: 8)
    }
}
