---
id: 4
title: Ograniczyć retencję odczytów próby do 72 godzin
status: done
priority: medium
created: 2026-12-17T14:09:30.716495632+01:00
updated: 2026-12-17T14:21:51.783103018+01:00
tags:
    - ios
    - privacy
    - prototype
class: standard
---

Zadanie 5 zmienia początek retencji. Poniżej znajduje się wcześniejsza wersja wymagań.

Wynik testu może pozostać w RAM przez maksymalnie trzy doby. Retencja dotyczy tylko rozpoznanych oznaczeń próby, bez zbierania innych treści.

- [x] Każdy odczyt wygasa po 72 godzinach od jego rozpoznania, także gdy urządzenie śpi. Kolejne odczyty nie wydłużają tego terminu.
- [x] Aplikacja usuwa stare odczyty przy najbliższym terminie wygaśnięcia lub po wznowieniu procesu i pomija je przy wyświetlaniu.
- [x] Nowa próba i zakończenie procesu usuwają wynik wcześniej. Limit dwóch minut na wykonanie próby pozostaje bez zmian.
- [x] Testy na syntetycznych danych obejmują granicę 72 godzin i powrót po zawieszeniu.

Weryfikacja obejmuje 13 testów logiki w Swift 6.2.3 na Linuxie, w tym 6 nowych testów retencji, oraz sprawdzenie składni Swift. Terminy i wznowienie po przerwie sprawdzono na symulowanej osi czasu. Kompilacja w Xcode i próba na iPhonie pozostają otwarte w zadaniu 3.
