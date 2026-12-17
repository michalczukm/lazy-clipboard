---
id: 5
title: Liczyć 72 godziny od kopii i zachować duplikaty
status: done
priority: medium
created: 2026-12-17T14:17:28.478871266+01:00
updated: 2026-12-17T14:23:44.138981394+01:00
tags:
    - ios
    - privacy
    - prototype
class: standard
---

Dla próby w RAM chcę, aby dwie osobne operacje kopiowania tej samej wartości utworzyły dwa wpisy. Każdy ma wygasnąć niezależnie po 72 godzinach od umieszczenia w schowku. Zmienia to podstawę obliczenia terminu z zadania 4.

- [x] Opóźniony odczyt i ponowne pytanie o tę samą zmianę nie przesuwają terminu.
- [x] Osobne zmiany z identyczną treścią tworzą osobne wpisy. Wielokrotne powiadomienia o jednej zmianie nie tworzą duplikatów.
- [x] Wynik pokazuje osobne wpisy, a wygaśnięcie starszego zachowuje kolejność pozostałych.
- [x] Ograniczenia iOS przy kopiowaniu z Notatek są opisane. Brakujące zmiany nie są odtwarzane z licznika.

Zakres pozostaje ograniczony do trzech wartości testowych w pamięci aplikacji.

W prototypie iOS nie podaje dokładnej chwili zapisu w Notatkach. [Termin przybliżony](../../docs/ios.md#czas-kopiowania) biegnie od ostatniego potwierdzenia poprzedniej wersji schowka. Wpis może wygasnąć do dwóch minut wcześniej. Wymóg dokładnej godziny dla kopii z innych aplikacji pozostaje otwarty w zadaniu 2.

Przeszło 16 testów logiki na danych syntetycznych. Kontrola na iPhonie pozostaje w zadaniu 3.
