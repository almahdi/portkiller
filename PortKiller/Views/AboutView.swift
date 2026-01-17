import SwiftUI

struct AboutView: View {
    @Environment(\.openURL) var openURL
    
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "person.crop.circle.fill")
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 80, height: 80)
                .foregroundColor(.secondary)
                .background(
                    Circle()
                        .fill(Color.accentColor.opacity(0.1))
                        .frame(width: 90, height: 90)
                )
                .padding(.top, 20)
            
            VStack(spacing: 4) {
                Text("Ali Almahdi")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text("Digital Innovation Architect")
                    .font(.headline)
                    .foregroundColor(.secondary)
                
                Text("& AI Enthusiast")
                    .font(.headline)
                    .foregroundColor(.secondary)
            }
            
            Text("Crafting technology at the intersection of AI and human experience. Providing reliable tech since 1999.")
                .font(.body)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
                .foregroundColor(.secondary)
            
            Button(action: {
                if let url = URL(string: "https://ali.ac") {
                    openURL(url)
                }
            }) {
                HStack {
                    Image(systemName: "globe")
                    Text("Visit ali.ac")
                }
                .fontWeight(.medium)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(Color.accentColor)
                .foregroundColor(.white)
                .cornerRadius(20)
            }
            .buttonStyle(.plain)
            
            Spacer()
            
            Text("PortKiller v1.0")
                .font(.caption)
                .foregroundColor(.secondary.opacity(0.6))
                .padding(.bottom, 20)
        }
        .frame(width: 350, height: 400)
        .background(Color(NSColor.windowBackgroundColor))
    }
}

