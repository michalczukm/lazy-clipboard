import Combine
import SwiftUI
import UIKit

@main
struct LazyClipboardApp: App {
    var body: some Scene {
        WindowGroup {
            TrialView()
        }
    }
}

private struct TrialView: View {
    @Environment(\.scenePhase) private var scenePhase
    @State private var trial = Trial()
    @State private var dark = false

    private var theme: LazyTheme { LazyTheme(dark: dark) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                HStack {
                    (Text("lazy clipboard") + Text(".").foregroundColor(theme.accent))
                        .font(LazyTheme.bold)
                        .accessibilityAddTraits(.isHeader)
                    Spacer()
                    Button {
                        dark.toggle()
                    } label: {
                        Image(systemName: dark ? "sun.max" : "moon")
                            .font(.title2)
                            .frame(width: 48, height: 48)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(dark ? "Włącz jasny motyw" : "Włącz ciemny motyw")
                }
                if scenePhase == .active, !trial.isOverdue() {
                    VStack(alignment: .leading, spacing: 12) {
                        Text(message.title)
                            .font(LazyTheme.heading)
                            .accessibilityAddTraits(.isHeader)
                        Text(message.instructions)
                            .foregroundStyle(theme.muted)
                            .lineSpacing(3)
                    }
                    VStack(spacing: 0) {
                        ForEach(Array(Trial.Marker.allCases.enumerated()), id: \.offset) { index, marker in
                            separator
                            markerRow(index + 1, marker)
                        }
                        separator
                    }
                    controls
                    Label("Na próbę masz 2 minuty. Każdy odczyt pozostaje tylko w pamięci aplikacji przez maksymalnie 72 godziny. Nowa próba lub zakończenie aplikacji usuwa wynik wcześniej.", systemImage: "lock")
                        .font(LazyTheme.caption)
                        .foregroundStyle(theme.muted)
                        .lineSpacing(2)
                }
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 16)
        }
        .font(LazyTheme.body)
        .foregroundStyle(theme.ink)
        .background(theme.paper)
        .preferredColorScheme(dark ? .dark : .light)
        .task(id: trial.nextDeadline) {
            guard let deadline = trial.nextDeadline else { return }
            do {
                try await Task.sleep(until: deadline, clock: .continuous)
            } catch {
                return
            }
            trial.expireIfNeeded()
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .background {
                trial.didLeave()
            } else if phase == .active {
                trial.expireIfNeeded()
                if trial.phase == .measuring {
                    sampleClipboard()
                    trial.finish()
                }
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: UIPasteboard.changedNotification)) { _ in
            sampleClipboard()
        }
    }

    private func sampleClipboard() {
        guard trial.phase == .measuring else { return }
        let board = UIPasteboard.general
        trial.sample(revision: board.changeCount) {
            guard board.numberOfItems == 1 else { return nil }
            if board.hasURLs, let urls = board.urls, !urls.isEmpty {
                return urls.map(\.absoluteString)
            }
            return board.hasStrings ? board.strings : nil
        }
    }

    private var separator: some View {
        Rectangle().fill(theme.line).frame(height: 1)
    }

    private func markerRow(_ number: Int, _ marker: Trial.Marker) -> some View {
        HStack(spacing: 12) {
            Image(systemName: marker == .link ? "link" : "text.alignleft")
                .foregroundStyle(theme.accent)
                .frame(width: 24)
                .accessibilityHidden(true)
            Text(verbatim: marker.rawValue)
                .font(LazyTheme.semibold)
            Spacer(minLength: 0)
            if trial.phase == .finished {
                let positions = trial.positions(of: marker)
                if !positions.isEmpty {
                    let numbers = positions.map { String($0) }.joined(separator: ", ")
                    Label(positions.count == 1 ? "Odczyt \(numbers)" : "Odczyty \(numbers)", systemImage: "checkmark.circle.fill")
                        .foregroundStyle(theme.accent)
                } else {
                    Text(trial.expiredCount > 0 ? "Brak danych" : "Brak odczytu")
                        .foregroundStyle(theme.muted)
                }
            } else {
                Text("\(number)").foregroundStyle(theme.muted)
            }
        }
        .font(LazyTheme.caption)
        .monospacedDigit()
        .frame(minHeight: 64)
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
    }

    private var message: (title: String, instructions: String) {
        switch trial.phase {
        case .idle:
            return (
                "Test trzech kopii",
                "Przygotuj w Notatkach trzy osobne wiersze z wartościami poniżej. Wróć tutaj i rozpocznij próbę."
            )
        case .ready, .measuring:
            return (
                "Teraz przejdź do Notatek",
                "Odczekaj tam około 30 sekund. Skopiuj po kolei każdy wiersz osobno. Po trzeciej kopii wróć tutaj. Jeśli iOS zapyta o wklejenie z Notatek, zezwól na nie."
            )
        case .expired:
            return (
                "Czas próby minął",
                "Rozpocznij nową próbę i wróć do aplikacji w ciągu dwóch minut."
            )
        case .finished where trial.expiredCount > 0:
            if trial.readings.isEmpty {
                return ("Wynik wygasł", "Od ostatniego odczytu minęły 72 godziny. Możesz powtórzyć próbę.")
            }
            return ("Część wyniku wygasła", "Pozostały tylko odczyty z ostatnich 72 godzin. Numery wskazują ich pierwotną kolejność.")
        case .finished where trial.complete:
            return (
                "Odczytano wszystkie trzy",
                "Kolejność się zgadza. Pojedyncza udana próba nie gwarantuje zapisu każdej przyszłej kopii."
            )
        case .finished where trial.readings.isEmpty:
            return (
                "Brak odczytów",
                "Sprawdź zgodę na wklejanie i treść kopiowanych wierszy."
            )
        case .finished:
            let sequence = trial.readings.map(\.rawValue).joined(separator: " → ")
            return ("Wynik próby", "Nie udało się potwierdzić trzech kolejnych kopii. Odczytano kolejno \(sequence).")
        }
    }

    private var controls: some View {
        Button {
            if trial.isRunning {
                trial = Trial()
            } else {
                trial.start(revision: UIPasteboard.general.changeCount)
            }
        } label: {
            Text(trial.isRunning ? "Anuluj próbę" : (trial.phase == .idle ? "Rozpocznij próbę" : "Powtórz próbę"))
                .font(LazyTheme.semibold)
                .foregroundStyle(theme.onAction)
                .padding(12)
                .frame(maxWidth: .infinity, minHeight: 56)
                .background(theme.action, in: RoundedRectangle(cornerRadius: 10))
        }
    }
}
