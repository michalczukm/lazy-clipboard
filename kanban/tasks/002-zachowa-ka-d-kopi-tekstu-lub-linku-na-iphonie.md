---
id: 2
title: Zachować każdą kopię tekstu lub linku na iPhonie
status: backlog
priority: high
created: 2026-12-17T11:26:58.240068608+01:00
updated: 2026-12-17T12:41:34.297616273+01:00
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
- [ ] Powrót do tej samej sesji zachowuje dotychczasowe wpisy. Po zakończeniu procesu nowa sesja zaczyna się z pustą historią.

Warunkiem rozpoczęcia prac jest wskazanie sposobu odczytu również nadpisanych kopii. Wynik [analizy platformy](../../docs/ios.md) pozostaje aktualny do czasu pojawienia się nowych dowodów.
