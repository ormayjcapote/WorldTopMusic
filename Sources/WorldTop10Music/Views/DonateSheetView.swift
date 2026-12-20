import AppKit
import SwiftUI

struct DonateSheetView: View {
    let language: AppLanguage
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @State private var copied = false

    private var l10n: L10n { L10n(lang: language) }
    private let paypalEmail = "ormayjcapote@gmail.com"
    private let paypalDonateURL = URL(string: "https://www.paypal.com/donate/?business=ormayjcapote%40gmail.com&no_recurring=0&item_name=Apoyo+al+desarrollador+de+Top+10+Musica+Mundial&currency_code=USD")!

    var body: some View {
        VStack(spacing: 18) {
            Image(systemName: "heart.circle.fill")
                .font(.system(size: 54))
                .foregroundStyle(.pink, Color.pink.opacity(0.15))

            VStack(spacing: 6) {
                Text(l10n.t("Apoya al Desarrollador", "Support the Developer"))
                    .font(.title2.bold())

                Text(l10n.t(
                    "Si disfrutas Top 10 Música Mundial, puedes invitar un café o hacer una donación voluntaria vía PayPal para seguir mejorando la app.",
                    "If you enjoy World Top Music, you can buy the developer a coffee or make a voluntary PayPal donation to support future updates."
                ))
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            }

            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(l10n.t("Cuenta PayPal", "PayPal Account"))
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(paypalEmail)
                        .font(.system(.body, design: .monospaced).weight(.medium))
                        .textSelection(.enabled)
                }

                Spacer()

                Button {
                    NSPasteboard.general.clearContents()
                    NSPasteboard.general.setString(paypalEmail, forType: .string)
                    copied = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                        copied = false
                    }
                } label: {
                    Label(
                        copied ? l10n.t("Copiado", "Copied") : l10n.t("Copiar", "Copy"),
                        systemImage: copied ? "checkmark" : "doc.on.doc"
                    )
                    .font(.caption.bold())
                }
                .buttonStyle(.bordered)
            }
            .padding(12)
            .background(Color.secondary.opacity(0.08))
            .clipShape(RoundedRectangle(cornerRadius: 10))

            HStack(spacing: 12) {
                Button(l10n.t("Cerrar", "Close")) {
                    dismiss()
                }
                .keyboardShortcut(.cancelAction)

                Button {
                    openURL(paypalDonateURL)
                } label: {
                    Label(l10n.t("Donar con PayPal", "Donate with PayPal"), systemImage: "creditcard.fill")
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(.blue)
                .controlSize(.large)
            }
        }
        .padding(24)
        .frame(width: 400)
    }
}
