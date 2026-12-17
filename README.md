# Lazy Clipboard

Eksperyment w SwiftUI dla iPhone’a z iOS 17 lub nowszym. Pokazuje, które z trzech kopii wykonanych w Notatkach aplikacja zdołała odczytać. Celem projektu pozostaje pełna lokalna historia tekstów i linków, podobna do historii schowka w Raycast na macOS.

**Ograniczenie iOS.** System może zawiesić aplikację w tle. Po wznowieniu nie udostępnia jej nadpisanych treści. [Analiza dokumentacji Apple](docs/ios.md) opisuje również działanie Skrótów i klawiatur.

## Instalacja na własnym iPhonie

Wystarczy Mac z [Xcode zgodnym z wersją iOS na telefonie](https://developer.apple.com/support/xcode/) oraz zwykłe konto Apple. Projekt zawiera wszystkie zasoby i nie pobiera zależności.

1. Na Macu rozpakuj cały ZIP. Otwórz `LazyClipboard.xcodeproj` w Xcode. Pliki źródłowe muszą pozostać obok projektu.
2. W **Xcode → Settings → Apple Accounts** dodaj konto Apple. W starszych wersjach Xcode karta nazywa się **Accounts**.
3. Podłącz odblokowanego iPhone’a do Maca przewodem i potwierdź zaufanie. Po rozpoczęciu parowania na telefonie otwórz **Ustawienia → Prywatność i ochrona → Tryb dewelopera**. Włącz go, uruchom telefon ponownie i potwierdź. [Apple opisuje skutki włączenia tego trybu](https://developer.apple.com/documentation/xcode/enabling-developer-mode-on-a-device).
4. W lewym panelu Xcode wybierz niebieską ikonę projektu, a następnie **Targets → LazyClipboard → Signing & Capabilities**. Pozostaw włączone **Automatically manage signing**. W polu **Team** wybierz swoje konto z dopiskiem **Personal Team**. Jeśli identyfikator jest zajęty, zmień **Bundle Identifier** na unikalny, np. `pl.twojlogin.LazyClipboard`.
5. Na górnym pasku wybierz schemat **LazyClipboard** oraz swojego iPhone’a. Wciśnij **⌘R**. Jeśli iOS poprosi o zaufanie deweloperowi, potwierdź własne konto w **Ustawienia → Ogólne → VPN i urządzenia zarządzane**.
6. Po instalacji zatrzymaj uruchomienie w Xcode przyciskiem **■**, jeśli jest aktywny. Odłącz telefon i otwórz aplikację z ekranu początkowego. Schemat projektu ma wyłączony debugger, ponieważ [debugger Xcode zapobiega zawieszaniu aplikacji](https://developer.apple.com/documentation/xcode/testing-a-release-build).

Przy bezpłatnym [Personal Team](https://developer.apple.com/support/compare-memberships/) profil wygasa po 7 dniach od wystawienia. Aby odnowić instalację, ponownie uruchom projekt przez Xcode. Nie trzeba publikować aplikacji w App Store.

## Jak rozpoznać pełną historię

Przygotuj w Notatkach trzy osobne wiersze.

```text
alfa
https://example.org
gamma
```

1. W Lazy Clipboard wybierz **Rozpocznij próbę**. Przełącz się do Notatek.
2. Pozostań w Notatkach przez około 30 sekund, żeby dać systemowi czas na zawieszenie aplikacji. Skopiuj po kolei każdy wiersz osobno. Pozostań w Notatkach do końca trzeciego kopiowania.
3. Wróć do Lazy Clipboard przed upływem dwóch minut. Jeśli system zapyta o wklejanie z Notatek, zezwól. Odczyt następuje automatycznie.

Pełny wynik wymaga trzech osobnych odczytów w kolejności kopiowania. Jeśli widać jedynie `gamma`, aplikacja uzyskała tylko końcową wartość. Liczba zmian nie pozwala odzyskać wcześniejszych kopii. Brak odczytu może też oznaczać brak dostępu. Pojedynczy sukces nie dowodzi niezawodności. Jeśli po powrocie widać ekran startowy, proces mógł zostać zakończony i próbę trzeba powtórzyć.

**Prywatność.** Próba sprawdza bieżącą zawartość schowka po otrzymaniu powiadomienia o zmianie i przy powrocie do aplikacji. Porównuje odczyt z trzema znanymi wartościami. W pamięci pozostają wyłącznie ich oznaczenia oraz stan próby. Nowa próba zeruje wynik. Aplikacja nie używa sieci, nie zapisuje historii na dysku i nie zmienia schowka. Systemowy Uniwersalny schowek działa niezależnie.

## Projekt i testy

Wybierz symulator iPhone’a i uruchom **⌘U** w Xcode. Testy sprawdzają rozpoznawanie i kolejność odczytów, limit czasu i ignorowanie zmian poza próbą. Zachowanie iOS w tle wymaga próby na telefonie.

Kolory, odstępy i fonty Atkinson Hyperlegible Next pochodzą z [lazy-theme](https://github.com/michalczukm/lazy-theme/tree/b7dff08a598a5244aa603dbff16601b1a9f530c0). [Licencja motywu](LazyClipboard/LazyTheme-LICENSE.txt) i [licencja fontów](LazyClipboard/Fonts/OFL.txt) są dołączone do aplikacji.

[Definicje kopii, schowka i historii](GLOSSARY.md)

## Lokalna tablica zadań

[Karty Markdown](kanban/tasks/) i [konfigurację tablicy](kanban/config.yml) przechowujemy w lokalnym repozytorium. Do obsługi tablicy służy [kanban-md](https://github.com/antopolskiy/kanban-md) 0.40.0.

W katalogu projektu uruchom `kanban-md tui` albo użyj poleceń poniżej.

```sh
kanban-md list --compact
kanban-md list --blocked
kanban-md show 3 --json
```
