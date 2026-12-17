# Czy iPhone może automatycznie zapisać każdą kopię tekstu i linku?

**Publiczne API iOS nie pozwala aplikacji niezawodnie zapisać każdej kopii z innych aplikacji.** [System może zawiesić aplikację w tle](https://developer.apple.com/documentation/uikit/preparing-your-ui-to-run-in-the-background). Ograniczenie obowiązuje też przy prywatnej instalacji na własnym iPhonie. [iOS wymaga użycia systemowych API do pracy w tle](https://support.apple.com/guide/security/security-of-runtime-process-sec15bfe098e/web).

Schowek może zawierać wiele elementów naraz. [`UIPasteboard.items`](https://developer.apple.com/documentation/uikit/uipasteboard/items) zwraca ich bieżącą listę, którą kolejny zapis może w całości zastąpić. Po wznowieniu aplikacji [`changeCount`](https://developer.apple.com/documentation/uikit/uipasteboard/changecount) pozwala wykryć zmianę, ale system może grupować powiadomienia. [`changedNotification`](https://developer.apple.com/documentation/uikit/uipasteboard/changednotification) może przekazać typy danych. Nie zawiera nadpisanych tekstów ani linków.

## Dlaczego aplikacja może pominąć kopie

- **Praca w tle.** [`UIBackgroundModes`](https://developer.apple.com/documentation/bundleresources/information-property-list/uibackgroundmodes) nie przewiduje wybudzenia po zmianie schowka. [iOS wybiera moment odświeżenia](https://developer.apple.com/documentation/backgroundtasks/choosing-background-strategies-for-your-app). [`BGContinuedProcessingTask`](https://developer.apple.com/documentation/backgroundtasks/performing-long-running-tasks-on-ios-and-ipados) służy do dokończenia pracy rozpoczętej przez użytkownika i [system może go przerwać](https://developer.apple.com/documentation/backgroundtasks/bgcontinuedprocessingtask).
- **Dźwięk lub lokalizacja.** W przypadku dystrybucji w App Store [punkt 2.5.4 wytycznych Apple](https://developer.apple.com/app-store/review/guidelines/#software-requirements) zabrania użycia tych usług wyłącznie do podtrzymywania działania aplikacji w tle.
- **Skróty.** [Lista automatyzacji działających bez potwierdzenia w iOS 27](https://support.apple.com/guide/shortcuts/add-automations-apdfbdbd7123/ios) nie obejmuje kopiowania. [Zmienna Schowek](https://support.apple.com/guide/shortcuts/variable-types-apdd2b316022/10.0/ios/27) pobiera bieżącą zawartość schowka w chwili wykonania skrótu. [`AppIntent`](https://developer.apple.com/documentation/appintents/appintent) udostępnia czynność aplikacji w Skrótach. Samo dodanie czynności nie tworzy wyzwalacza.
- **Klawiatura i udostępnianie.** [Własna klawiatura](https://developer.apple.com/documentation/uikit/creating-a-custom-keyboard) działa przy wprowadzaniu tekstu. [Aplikacja może ją całkowicie wyłączyć](https://developer.apple.com/documentation/uikit/configuring-a-custom-keyboard-interface). [Rozszerzenie udostępniania](https://developer.apple.com/library/archive/documentation/General/Conceptual/ExtensibilityPG/Share.html) wymaga wyboru przez użytkownika.
- **Zgoda na wklejanie.** Od iOS 16 [programowy odczyt danych z innej aplikacji może wymagać zgody](https://developer.apple.com/videos/play/wwdc2022/10096/). Zgoda dotyczy dostępu do zawartości. Nie dodaje [trybu działania w tle](https://developer.apple.com/documentation/xcode/configuring-background-execution-modes).

## Czas kopiowania

Publiczne API [`UIPasteboard`](https://developer.apple.com/documentation/uikit/uipasteboard) nie podaje czasu zapisu przez inną aplikację. [`ChangedMessage`](https://developer.apple.com/documentation/uikit/uipasteboard/changedmessage) opisuje typy dodane i usunięte. [`expirationDate`](https://developer.apple.com/documentation/uikit/uipasteboard/optionskey/expirationdate) pozwala ustawić termin ważności przy własnym zapisie.

Prototyp porównuje kolejne wartości [`changeCount`](https://developer.apple.com/documentation/uikit/uipasteboard/changecount). Dla nowej wersji liczy 72 godziny od ostatniego sprawdzenia poprzedniej wersji. To ostrożne przybliżenie początku retencji. Ponowienie odczytu po braku dostępu zachowuje ten sam termin. Jeśli licznik zmieni się w trakcie odczytu, aplikacja odrzuca niejednoznaczny wynik. Skok licznika sam w sobie nie dowodzi, ile razy użytkownik skopiował ten sam tekst.

## Dane tylko na iPhonie

[Uniwersalny schowek](https://support.apple.com/en-gb/guide/iphone/iph220ea8dca/ios) może przenosić kopie między urządzeniami. Aplikacja może ustawić [`localOnly`](https://developer.apple.com/documentation/uikit/uipasteboard/optionskey/localonly) przy [własnym zapisie](https://developer.apple.com/documentation/uikit/uipasteboard). Nie kontroluje w ten sposób kopii z Safari.

Prototyp trzyma wynik próby wyłącznie w RAM. Ta sama zasada dotyczy planowanej historii. [Wykluczenie pliku z kopii zapasowej](https://developer.apple.com/documentation/foundation/optimizing-your-app-s-data-for-icloud-backup) nie spełnia wymogu, ponieważ plik nadal trafia na dysk.

[Zawieszenie aplikacji](https://developer.apple.com/documentation/uikit/preparing-your-ui-to-run-in-the-background) wstrzymuje wykonywanie kodu. Zachowanie wcześniejszych odczytów w RAM nie pozwala odzyskać treści nadpisanych w czasie zawieszenia.

Stan na 17 grudnia 2026 r. Sprawdzono [listę wydań Apple](https://support.apple.com/pl-pl/100100), publiczną dokumentację API oraz informacje o [SDK iOS 27.3](https://developer.apple.com/documentation/ios-ipados-release-notes/ios-ipados-27_3-release-notes) i [27.4 beta](https://developer.apple.com/documentation/ios-ipados-release-notes/ios-ipados-27_4-release-notes). Wnioski opierają się na dokumentacji. Nie przeprowadzono testów na urządzeniu ani w Xcode.
