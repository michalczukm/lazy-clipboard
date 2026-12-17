---
id: 3
title: Sprawdzić trzy kolejne kopie na własnym iPhonie
status: todo
priority: medium
created: 2026-12-17T12:23:00.906661594+01:00
updated: 2026-12-17T14:21:51.74212086+01:00
tags:
    - ios
    - prototype
    - ready-for-human
class: standard
---

## Problem

Po powrocie z Notatek chcę sprawdzić, które z trzech kolejnych kopii iOS udostępnił aplikacji. Sama informacja o zmianie schowka nie potwierdza odczytu treści.

## Eksperyment

1. Jako właściciel iPhone’a chcę zainstalować prototyp z Xcode na koncie Personal Team.
2. Chcę rozpocząć próbę, skopiować w Notatkach trzy osobne wartości i wrócić bez dodatkowych czynności między kopiami.
3. Chcę zobaczyć, które wartości aplikacja odczytała w kolejności kopiowania, i móc powtórzyć próbę bez zachowania wyniku.

## Kryteria i weryfikacja

- [ ] Projekt SwiftUI dla iPhone’a otwiera się w Xcode bez instalowania zależności. Instrukcja wyjaśnia podpisywanie i uruchomienie bez debuggera.
- [x] Interfejs stosuje lokalne fonty i paletę lazy-theme. Odczyt dotyczy tylko uruchomionej próby. Aplikacja nie przechowuje obcych treści, nie modyfikuje schowka i nie korzysta z sieci.
- [x] Test logiki odróżnia trzy rzeczywiste odczyty od jednej końcowej wartości. Powtórzenie powiadomienia, wieloelementowa kopia i brak dostępu nie dają fałszywego sukcesu.
- [ ] Próba na urządzeniu bez debuggera według [scenariusza](../../README.md#jak-rozpoznać-pełną-historię) i odnotowanie wyniku bez treści schowka.
- [ ] W dodatkowej próbie dwie osobno zaobserwowane kopie tej samej wartości testowej mają oddzielne wiersze.
- [ ] Podgląd w przełączniku aplikacji nie pokazuje wierszy testowych ani wyniku próby.
- [ ] [Test pamięci](../../README.md#historia-tylko-w-pamięci) na iPhonie potwierdza, że niewygasły wynik pozostaje widoczny po powrocie do tej samej sesji i znika po zakończeniu procesu.

Brak zależności. Wynik pojedynczej próby nie rozstrzyga niezawodności pełnej historii z zadania 2.

## Stan weryfikacji

Testy logiki próby przeszły w Swift 6.2.3 na Linuxie. Zweryfikowano składnię Swift oraz strukturę projektu, zasoby i schemat Xcode. Na VPS nie ma Xcode ani iPhone’a.

Następny krok to [instalacja z Xcode na iPhonie](../../README.md#instalacja-na-własnym-iphonie) i sprawdzenie próby na iPhonie. Odnotuj jedynie wersję iOS, czas spędzony w Notatkach, liczbę odczytów i zgodność kolejności. Nie dołączaj treści schowka ani zrzutów ekranu.
