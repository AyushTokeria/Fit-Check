import SwiftUI

struct TaglineStepView: View {
    var body: some View {
        Text("This app will change the way you dress, forever.")
            .font(.largeTitle.bold())
            .multilineTextAlignment(.center)
            .fadeIn()
    }
}

#Preview {
    TaglineStepView()
        .padding()
}
