import SwiftUI

struct SplashView: View {
    @State private var isActive = false
    @State private var opacity = 0.3
    
    var body: some View {
        ZStack {
            Color(red: 255/255, green: 253/255, blue: 247/255) // Cream Background
                .ignoresSafeArea()
            
            VStack(spacing: 20) {
                // The 4-tile Attrangi Logo
                VStack(spacing: 8) {
                    HStack(spacing: 8) {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.attrangiOrange)
                            .frame(width: 50, height: 50)
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.attrangiRed)
                            .frame(width: 50, height: 50)
                    }
                    HStack(spacing: 8) {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.attrangiYellow)
                            .frame(width: 50, height: 50)
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.attrangiCoral)
                            .frame(width: 50, height: 50)
                    }
                }
                .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
                
                Text("hey attrangi")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundColor(Color.attrangiCard)
            }
            .scaleEffect(isActive ? 1.05 : 1.0)
            .opacity(opacity)
            .onAppear {
                withAnimation(.easeIn(duration: 0.8)) {
                    self.opacity = 1.0
                    self.isActive = true
                }
            }
        }
    }
}
