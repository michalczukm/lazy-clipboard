# Lazy Clipboard

Eksperyment w SwiftUI dla iPhone’a z iOS 17 lub nowszym. Pokazuje, które z trzech kopii wykonanych w Notatkach aplikacja zdołała odczytać. Celem projektu pozostaje pełna historia tekstów i linków z bieżącej sesji, podobna do historii schowka w Raycast na macOS.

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

Wynik pokazuje osobny wiersz dla każdej rozpoznanej kopii, w kolejności kopiowania. Jeśli widać jedynie `gamma`, aplikacja uzyskała tylko końcową wartość. Liczba zmian nie pozwala odzyskać wcześniejszych kopii. Brak odczytu może też oznaczać brak dostępu. Pojedynczy sukces nie dowodzi niezawodności. Jeśli po powrocie widać ekran startowy, proces mógł zostać zakończony i próbę trzeba powtórzyć.

**Duplikaty są dozwolone.** W osobnej próbie skopiuj dwukrotnie tę samą wartość testową. Gdy iOS udostępni obie zmiany osobno, zobaczysz dwa wpisy. Powtórne powiadomienie o tej samej zmianie nie tworzy wpisu. Komunikat „Odczytano wszystkie trzy” dotyczy wyłącznie powyższej sekwencji wzorcowej.

## Historia tylko w pamięci

Każda kopia ma własny limit **72 godzin od zapisu do schowka**. Ponowne skopiowanie tego samego tekstu lub linku nie przesuwa terminu poprzedniej kopii.

[iOS nie udostępnia dokładnej chwili zapisu w Notatkach](docs/ios.md#czas-kopiowania). Próba przyjmuje najwcześniejszą możliwą chwilę zmiany, czyli ostatnie sprawdzenie poprzedniej wersji schowka. Jeśli poprzednią wersję widzieliśmy o 10:00, a nową o 10:01, termin wypada trzy doby później o 10:00. W dwuminutowej próbie wpis może zniknąć do dwóch minut wcześniej. Oczekiwanie na zgodę na wklejenie nie przedłuża terminu. Do limitu wlicza się czas uśpienia telefonu.

Wynik istnieje wyłącznie w RAM procesu Lazy Clipboard. Nowa próba zeruje go od razu. Samo przejście do innej aplikacji nie kończy sesji. Jeśli iOS zawiesi proces, aplikacja usunie przeterminowane odczyty po wznowieniu, zanim pokaże wynik. Jeśli iOS zakończy proces, wymusisz zamknięcie aplikacji albo wyłączysz telefon, kolejna sesja zacznie się bez wyniku. Limit nie zmienia zawartości schowka systemowego iOS.

W trakcie próby prototyp sprawdza schowek po otrzymaniu powiadomienia o zmianie i przy powrocie do aplikacji. Porównuje odczyty z trzema znanymi wartościami. W pamięci pozostają wyłącznie ich oznaczenia oraz stan próby. Aplikacja nie przekazuje treści do żadnego innego miejsca, nawet tymczasowo lub po zaszyfrowaniu. Nie używa sieci i nie zmienia systemowego schowka. Gdy aplikacja traci aktywność, ukrywa treść próby przed [utworzeniem podglądu przez iOS](https://developer.apple.com/documentation/uikit/preparing-your-ui-to-run-in-the-background).

**Test na iPhonie.** Po uzyskaniu wyniku otwórz przełącznik aplikacji. Sprawdź, czy podgląd Lazy Clipboard ukrywa wiersze testowe i wynik. Przełącz się do Notatek i wróć. Jeśli proces nadal działa, wynik powinien pokazać tylko niewygasłe odczyty. Następnie zamknij Lazy Clipboard, przesuwając kartę aplikacji w górę w przełączniku aplikacji. Uruchom ją ponownie. Powinien pojawić się ekran „Test trzech kopii” bez poprzedniego wyniku, nawet jeśli w schowku nadal jest `gamma`.

## Projekt i testy

Wybierz symulator iPhone’a i uruchom **⌘U** w Xcode. Testy sprawdzają rozpoznawanie i kolejność odczytów, limit dwóch minut, niezależne wygasanie kopii i duplikatów oraz ignorowanie zmian poza próbą. Zachowanie iOS w tle wymaga próby na telefonie.

Kolory, odstępy i fonty Atkinson Hyperlegible Next pochodzą z [lazy-theme](https://github.com/michalczukm/lazy-theme/tree/b7dff08a598a5244aa603dbff16601b1a9f530c0). [Licencja motywu](LazyClipboard/LazyTheme-LICENSE.txt) i [licencja fontów](LazyClipboard/Fonts/OFL.txt) są dołączone do aplikacji.

[Definicje kopii, schowka i historii](GLOSSARY.md)

## Lokalna tablica zadań

[Karty Markdown](kanban/tasks/) i [konfigurację tablicy](kanban/config.yml) przechowujemy w lokalnym repozytorium. Do obsługi tablicy służy [kanban-md](https://github.com/antopolskiy/kanban-md) 0.40.0.

W katalogu projektu uruchom `kanban-md tui` albo użyj poleceń poniżej.

```sh
kanban-md list --compact
kanban-md list --blocked
kanban-md show 5 --json
```
