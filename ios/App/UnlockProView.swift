import SwiftUI

struct UnlockProView: View {
    @EnvironmentObject private var store: ProStoreManager
    @Environment(\.dismiss) private var dismiss

    let canDismiss: Bool

    private let bgColor = Color(red: 11.0 / 255.0, green: 14.0 / 255.0, blue: 20.0 / 255.0)
    private let cardColor = Color(red: 20.0 / 255.0, green: 27.0 / 255.0, blue: 41.0 / 255.0)
    private let mutedText = Color(red: 148.0 / 255.0, green: 163.0 / 255.0, blue: 184.0 / 255.0)
    private let goldLight = Color(red: 253.0 / 255.0, green: 224.0 / 255.0, blue: 71.0 / 255.0)
    private let gold = Color(red: 245.0 / 255.0, green: 158.0 / 255.0, blue: 11.0 / 255.0)
    private let accentBlue = Color(red: 59.0 / 255.0, green: 130.0 / 255.0, blue: 246.0 / 255.0)
    private let accentBlueDark = Color(red: 37.0 / 255.0, green: 99.0 / 255.0, blue: 235.0 / 255.0)
    private let trialGreen = Color(red: 34.0 / 255.0, green: 197.0 / 255.0, blue: 94.0 / 255.0)

    private var displayPrice: String {
        store.product?.displayPrice ?? "$4.99"
    }

    var body: some View {
        ZStack {
            bgColor.ignoresSafeArea()

            RadialGradient(
                colors: [
                    gold.opacity(0.18),
                    accentBlue.opacity(0.16),
                    Color.clear
                ],
                center: .top,
                startRadius: 10,
                endRadius: 360
            )
            .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    topBar
                    heroSection
                    trialBanner
                    featuresCard
                    priceCard
                    ctaButton

                    if let status = store.statusMessage {
                        Text(status)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(Color(red: 74.0 / 255.0, green: 222.0 / 255.0, blue: 128.0 / 255.0))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 8)
                    }

                    if let err = store.errorMessage {
                        Text(err)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(Color(red: 251.0 / 255.0, green: 113.0 / 255.0, blue: 133.0 / 255.0))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 8)
                    }

                    footerLinks
                }
                .padding(.horizontal, 22)
                .padding(.top, 18)
                .padding(.bottom, 30)
            }
        }
        .onChange(of: store.isProUnlocked) { unlocked in
            if unlocked && canDismiss {
                dismiss()
            }
        }
    }

    private var topBar: some View {
        HStack {
            HStack(spacing: 8) {
                Text("Numera")
                    .font(.system(size: 18, weight: .heavy))
                    .foregroundColor(.white)

                HStack(spacing: 4) {
                    Image(systemName: "star.fill")
                        .font(.system(size: 10, weight: .bold))
                    Text("PRO")
                        .font(.system(size: 12, weight: .black))
                        .tracking(0.8)
                }
                .foregroundColor(bgColor)
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(LinearGradient(colors: [goldLight, gold], startPoint: .topLeading, endPoint: .bottomTrailing))
                .clipShape(Capsule())
                .shadow(color: gold.opacity(0.45), radius: 10, y: 2)
            }

            Spacer()

            if canDismiss {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(mutedText)
                        .frame(width: 30, height: 30)
                        .background(Color.white.opacity(0.06))
                        .overlay(Circle().stroke(Color.white.opacity(0.10), lineWidth: 1))
                        .clipShape(Circle())
                }
                .accessibilityLabel("Close")
            }
        }
    }

    private var heroSection: some View {
        VStack(spacing: 12) {
            ZStack(alignment: .bottomTrailing) {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [accentBlueDark, Color(red: 29.0 / 255.0, green: 78.0 / 255.0, blue: 216.0 / 255.0), Color(red: 15.0 / 255.0, green: 23.0 / 255.0, blue: 42.0 / 255.0)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 74, height: 74)
                    .overlay(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .stroke(goldLight.opacity(0.55), lineWidth: 1.5)
                    )
                    .overlay(
                        Image(systemName: "plus.forwardslash.minus")
                            .font(.system(size: 30, weight: .bold))
                            .foregroundColor(.white)
                    )
                    .shadow(color: accentBlueDark.opacity(0.45), radius: 16, y: 8)

                Text("PRO")
                    .font(.system(size: 10, weight: .black))
                    .tracking(0.8)
                    .foregroundColor(bgColor)
                    .padding(.horizontal, 7)
                    .padding(.vertical, 3)
                    .background(LinearGradient(colors: [goldLight, gold], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 7, style: .continuous)
                            .stroke(bgColor, lineWidth: 2)
                    )
                    .offset(x: 8, y: 6)
            }
            .padding(.top, 4)

            HStack(spacing: 6) {
                Text("Unlock Numera")
                    .foregroundColor(.white)
                Text("Pro")
                    .foregroundStyle(LinearGradient(colors: [goldLight, gold], startPoint: .topLeading, endPoint: .bottomTrailing))
            }
            .font(.system(size: 27, weight: .black))

            Text("Keep using Numera Pro after your 7-day free trial with a single one-time payment. No subscription, ever.")
                .font(.system(size: 14))
                .foregroundColor(mutedText)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var trialBanner: some View {
        HStack(spacing: 12) {
            Text("7D")
                .font(.system(size: 14, weight: .black))
                .foregroundColor(Color(red: 74.0 / 255.0, green: 222.0 / 255.0, blue: 128.0 / 255.0))
                .frame(width: 38, height: 38)
                .background(trialGreen.opacity(0.22))
                .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))

            VStack(alignment: .leading, spacing: 2) {
                Text(store.isTrialActive
                     ? "7-Day Free Trial — \(store.trialDaysRemaining) Day\(store.trialDaysRemaining == 1 ? "" : "s") Left"
                     : "7-Day Free Trial Ended")
                    .font(.system(size: 13.5, weight: .bold))
                    .foregroundColor(Color(red: 236.0 / 255.0, green: 253.0 / 255.0, blue: 245.0 / 255.0))

                Text("Try every Pro tool free, then unlock lifetime access once.")
                    .font(.system(size: 12))
                    .foregroundColor(Color(red: 167.0 / 255.0, green: 243.0 / 255.0, blue: 208.0 / 255.0))
            }

            Spacer(minLength: 0)
        }
        .padding(14)
        .background(
            LinearGradient(
                colors: [trialGreen.opacity(0.16), accentBlue.opacity(0.12)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(trialGreen.opacity(0.40), lineWidth: 1.5)
        )
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private var featuresCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            featureRow(
                title: "Full Pro Calculator & Unit Suite",
                subtitle: "Scientific, financial, and instant conversions unlocked."
            )
            featureRow(
                title: "Saved History & Custom Presets",
                subtitle: "Pick up right where you left off across every session."
            )
            featureRow(
                title: "One Payment — Lifetime Pro Access",
                subtitle: "Non-consumable App Store purchase tied to your Apple Account."
            )
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(cardColor)
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Color.white.opacity(0.10), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private func featureRow(title: String, subtitle: String) -> some View {
        HStack(alignment: .top, spacing: 11) {
            Image(systemName: "checkmark")
                .font(.system(size: 10, weight: .black))
                .foregroundColor(goldLight)
                .frame(width: 20, height: 20)
                .background(gold.opacity(0.18))
                .clipShape(Circle())
                .padding(.top, 1)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 13.5, weight: .bold))
                    .foregroundColor(.white)
                Text(subtitle)
                    .font(.system(size: 12))
                    .foregroundColor(mutedText)
            }
        }
    }

    private var priceCard: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("PRO · ONE-TIME")
                    .font(.system(size: 10.5, weight: .heavy))
                    .tracking(0.6)
                    .foregroundColor(bgColor)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(LinearGradient(colors: [goldLight, gold], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))

                Text("Unlock Numera Pro")
                    .font(.system(size: 16, weight: .heavy))
                    .foregroundColor(.white)

                Text("Pay once · No subscription")
                    .font(.system(size: 12))
                    .foregroundColor(mutedText)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text(displayPrice)
                    .font(.system(size: 27, weight: .black))
                    .foregroundColor(.white)
                Text("One-Time · Lifetime")
                    .font(.system(size: 11.5, weight: .bold))
                    .foregroundColor(Color(red: 147.0 / 255.0, green: 197.0 / 255.0, blue: 253.0 / 255.0))
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 15)
        .background(
            LinearGradient(
                colors: [accentBlue.opacity(0.18), cardColor],
                startPoint: .top,
                endPoint: .bottom
            )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(goldLight.opacity(0.55), lineWidth: 1.5)
        )
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private var ctaButton: some View {
        Button {
            Task { await store.purchase() }
        } label: {
            HStack(spacing: 10) {
                if store.isPurchasing {
                    ProgressView()
                        .tint(.white)
                }
                Text("Unlock Numera Pro — \(displayPrice)")
                    .font(.system(size: 16, weight: .heavy))
                    .foregroundColor(.white)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(LinearGradient(colors: [accentBlue, accentBlueDark], startPoint: .topLeading, endPoint: .bottomTrailing))
            .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
            .shadow(color: accentBlueDark.opacity(0.45), radius: 14, y: 6)
        }
        .disabled(store.isPurchasing)
    }

    private var footerLinks: some View {
        HStack(spacing: 18) {
            Button("Restore Purchase") {
                Task { await store.restorePurchases() }
            }
            .font(.system(size: 13, weight: .semibold))
            .foregroundColor(mutedText)
            .disabled(store.isPurchasing)
        }
        .padding(.top, 4)
    }
}
