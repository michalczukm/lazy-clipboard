---
id: 2
title: Zachować każdą kopię tekstu lub linku na iPhonie
status: backlog
priority: high
created: 2026-12-17T11:26:58.240068608+01:00
updated: 2026-12-17T14:23:44.183113882+01:00
tags:
    - ios
    - needs-info
blocked: true
block_reason: Po wznowieniu aplikacji iOS udostępnia bieżącą zawartość schowka. Brak gwarancji odczytu wcześniejszych kopii.
class: standard
---

Po skopiowaniu kilku treści w innej aplikacji chcę wrócić do dowolnej z nich w Lazy Clipboard. Weryfikacja obejmuje [trzy kolejne kopie w Notatkach](../../README.md#jak-rozpoznać-pełną-historię).

- [ ] Historia zawiera wszystkie trzy kopie we właściwej kolejności, także po zawieszeniu aplikacji przez iOS.
- [ ] Zapisywanie przebiega automatycznie, bez gestu ani przełączania aplikacji między kopiami.
- [ ] Skopiowanie samego obrazu lub pliku nie tworzy wpisu.
- [ ] Odczytane treści i historia pozostają wyłącznie w RAM procesu Lazy Clipboard na tym iPhonie. Aplikacja nie zapisuje ich nigdzie indziej ani nie wysyła poza proces, nawet tymczasowo lub po zaszyfrowaniu.
- [ ] Każde kopiowanie, w tym duplikat, tworzy osobny wpis z limitem 72 godzin od zapisu do schowka.
- [ ] Powrót do tej samej sesji zachowuje niewygasłe wpisy. Po zakończeniu procesu nowa sesja zaczyna się z pustą historią.

Do spełnienia wymagań potrzeba dostępu do nadpisanych kopii i dokładnej chwili ich zapisu. [Próba](../../docs/ios.md#czas-kopiowania) wyznacza jedynie przybliżony termin wygaśnięcia. Wynik [analizy platformy](../../docs/ios.md) pozostaje aktualny do czasu pojawienia się nowych dowodów.
