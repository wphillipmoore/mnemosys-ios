import SwiftUI

struct ContentView: View {
    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Image(systemName: "brain.head.profile")
                    .font(.system(size: 80))
                    .foregroundStyle(.blue)

                Text("MNEMOSYS")
                    .font(.largeTitle)
                    .fontWeight(.bold)

                Text("Thin Client")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .navigationTitle("MNEMOSYS")
        }
    }
}

#Preview {
    ContentView()
}
