# Lazy Clipboard

Natywna aplikacja na iPhone’a ma automatycznie zapisywać każdą kopię tekstu i linku z dowolnej aplikacji. Historia ma pozostać na urządzeniu. Wzorcem działania jest historia schowka w Raycast na macOS, a wyglądu [Lazy Theme](https://github.com/michalczukm/lazy-theme).

**Stan na 17 grudnia 2026 r.** Projekt jest na etapie oceny wykonalności. Publiczne API iOS 27.3 nie pozwala zagwarantować pełnej historii. Aplikacja może zostać zawieszona, a po wznowieniu system nie udostępnia jej nadpisanych treści. [Analiza dokumentacji Apple](docs/ios.md) opisuje też możliwości Skrótów i klawiatur.

## Jak rozpoznać pełną historię

Poniższy scenariusz określa warunek akceptacji przyszłej aplikacji.

1. Przełącz się z Lazy Clipboard do Notatek.
2. Skopiuj osobno tekst `alfa`, link `https://example.org` i tekst `gamma`. Pozostań w Notatkach do końca trzeciego kopiowania.
3. Wróć do Lazy Clipboard. Historia powinna zawierać wszystkie trzy wpisy, od najnowszego do najstarszego, bez dodatkowego działania przy kopiowaniu.

Jeśli w czasie tych operacji iOS zawiesi aplikację, po powrocie w schowku będzie tylko `gamma`. Liczba zmian nie pozwala odtworzyć tekstu `alfa` ani adresu strony.

[Definicje kopii, schowka i historii](GLOSSARY.md)

## Lokalna tablica zadań

[Karty Markdown](kanban/tasks/) i [konfigurację tablicy](kanban/config.yml) przechowujemy w lokalnym repozytorium. Do obsługi tablicy służy [kanban-md](https://github.com/antopolskiy/kanban-md) 0.40.0.

W katalogu projektu uruchom `kanban-md tui` albo użyj poleceń poniżej.

```sh
kanban-md list --compact
kanban-md list --blocked
kanban-md show 2 --json
```
