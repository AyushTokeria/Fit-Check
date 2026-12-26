import SwiftUI

struct PersonaliseStepView: View {
    var body: some View {
        VStack(spacing: 16) {
            Text("But an avatar is not enough.")
            Text("Let's make it more personal.")
            Text("Let's make the avatar \(Text("you").italic().bold()).")
        }
        .font(.title.weight(.semibold))
        .multilineTextAlignment(.center)
        .fadeIn()
    }
}

#Preview {
    PersonaliseStepView()
        .padding()
}
