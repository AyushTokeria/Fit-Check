import SwiftUI

struct WelcomeStepView: View {
    var body: some View {
        ZStack {
            Text("Welcome to Fit Check")
                .font(.largeTitle.bold())
                .multilineTextAlignment(.center)
                .fadeIn()
            VStack {
                Spacer()
                Text("tap screen to go to the next page")
                    .font(.footnote.weight(.light))
                    .foregroundStyle(.secondary)
                    .fadeIn(delay: 1.6)
            }
        }
    }
}

#Preview {
    WelcomeStepView()
        .padding()
}
