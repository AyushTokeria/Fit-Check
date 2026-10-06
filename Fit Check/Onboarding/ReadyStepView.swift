import SwiftUI

struct ReadyWords: View {
    var body: some View {
        Text("Are you ready to see yourself dressed?")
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
