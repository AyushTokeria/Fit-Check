import SwiftUI

struct ReadyWords: View {
    var body: some View {
        Text("Make your wardrobe come to life")
            .font(.largeTitle.bold())
            .multilineTextAlignment(.center)
            .padding(.horizontal)
    }
}

struct ReadyStepView: View {
    var body: some View {
        ReadyWords()
            .fadeIn()
    }
}

#Preview {
    ReadyStepView()
        .padding()
}
