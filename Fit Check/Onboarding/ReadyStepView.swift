import SwiftUI

struct ReadyStepView: View {
    var body: some View {
        Text("Are you ready to see yourself dressed?")
            .font(.largeTitle.bold())
            .multilineTextAlignment(.center)
            .fadeIn()
    }
}

#Preview {
    ReadyStepView()
        .padding()
}
