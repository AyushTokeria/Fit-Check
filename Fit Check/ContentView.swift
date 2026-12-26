//
//  ContentView.swift
//  Fit Check
//
//  Created by Ayush Tokeria on 10/5/26.
//

import SwiftUI

struct ContentView: View {
    @AppStorage("avatarHeightMetres") private var heightMetres = AvatarHeight.reference

    private var height: AvatarHeight {
        AvatarHeight(metres: heightMetres)
    }

    var body: some View {
        VStack(spacing: 0) {
            AvatarView(height: height)
            heightControl
        }
        .background(Color(.systemGroupedBackground))
    }

    private var heightControl: some View {
        VStack(alignment: .leading, spacing: 8) {
            LabeledContent("Height", value: height.formatted)
                .font(.headline)
                .monospacedDigit()
            Slider(value: $heightMetres, in: AvatarHeight.range, step: 0.01) {
                Text("Height")
            }
            .accessibilityValue(height.formatted)
        }
        .padding()
        .frame(maxWidth: 560)
    }
}

#Preview {
    ContentView()
}
