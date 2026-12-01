import SwiftUI

struct AboutView: View {
    private let repositoryURL = URL(string: "https://github.com/dayap")

    private var appVersion: String {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "Version \(version) (\(build))"
    }

    var body: some View {
        VStack(spacing: 12) {
            Image("CmdFocus")
                .resizable()
                .scaledToFit()
                .frame(width: 48, height: 48)
                .foregroundStyle(.tint)

            Text("CmdFocus")
                .font(.title2)
                .fontWeight(.bold)

            Text(appVersion)
                .font(.caption)
                .foregroundStyle(.secondary)

            VStack(spacing: 2) {
                Text("Author: Dunnhill Dayap")

                if let repositoryURL {
                    Link("https://github.com/dayap", destination: repositoryURL)
                }
            }
            .font(.caption)
            .foregroundStyle(.secondary)

            Text("Instant window focus and raise on pointer hover with Command-key control.")
                .font(.subheadline)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .padding(.horizontal)
        }
        .padding(24)
        .frame(width: 300, height: 300)
    }
}

#Preview {
    AboutView()
}
