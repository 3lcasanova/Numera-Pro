import SwiftUI

@main
struct NumeraProApp: App {
    @StateObject private var store = ProStoreManager()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
                .preferredColorScheme(.dark)
        }
    }
}

struct ContentView: View {
    @EnvironmentObject private var store: ProStoreManager
    @State private var showUnlockSheet = false

    private let bgColor = Color(red: 11.0 / 255.0, green: 14.0 / 255.0, blue: 20.0 / 255.0)

    var body: some View {
        ZStack(alignment: .topTrailing) {
            bgColor.ignoresSafeArea()

            CalculatorWebView()
                .ignoresSafeArea(edges: .bottom)

            if !store.isProUnlocked {
                Button {
                    showUnlockSheet = true
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "star.fill")
                            .font(.system(size: 10, weight: .bold))
                        Text(store.isTrialActive ? "PRO · \(store.trialDaysRemaining)d" : "UNLOCK PRO")
                            .font(.system(size: 11, weight: .heavy))
                            .tracking(0.5)
                    }
                    .foregroundColor(Color(red: 11.0 / 255.0, green: 14.0 / 255.0, blue: 20.0 / 255.0))
                    .padding(.horizontal, 11)
                    .padding(.vertical, 6)
                    .background(
                        LinearGradient(
                            colors: [
                                Color(red: 253.0 / 255.0, green: 224.0 / 255.0, blue: 71.0 / 255.0),
                                Color(red: 245.0 / 255.0, green: 158.0 / 255.0, blue: 11.0 / 255.0)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .clipShape(Capsule())
                    .shadow(color: Color(red: 245.0 / 255.0, green: 158.0 / 255.0, blue: 11.0 / 255.0).opacity(0.45), radius: 10, y: 3)
                }
                .padding(.top, 8)
                .padding(.trailing, 14)
                .accessibilityIdentifier("proBadgeButton")
            }
        }
        .sheet(isPresented: $showUnlockSheet) {
            UnlockProView(canDismiss: true)
                .environmentObject(store)
        }
        .fullScreenCover(isPresented: Binding(
            get: { !store.isProUnlocked && !store.isTrialActive },
            set: { _ in }
        )) {
            UnlockProView(canDismiss: false)
                .environmentObject(store)
                .interactiveDismissDisabled(true)
        }
        .task {
            await store.bootstrap()
        }
    }
}
