# Garmin Terminal — fēnix 7 Pro (wersja startowa)

Projekt tarczy Connect IQ w stylu terminala: czarne tło, stonowana zieleń `#78B878`, biały zegar i konfigurowalne wiersze.

## Co zawiera prototyp
- nagłówek `garmin$ fenix 7 pro`;
- duży zegar i sekundy;
- datę;
- 6 konfigurowalnych wierszy: tętno, kroki, bateria %, stres, kalorie, dystans, piętra, dni baterii lub Off;
- paski tekstowe dla baterii, kroków i pięter.

## Ważne ograniczenia
To jest **projekt źródłowy / prototyp**, a nie gotowy, przetestowany plik `.prg` lub `.iq`. W tym środowisku nie ma Garmin Connect IQ SDK, więc nie mogłem go skompilować ani uruchomić w symulatorze. Przed instalacją trzeba go zbudować w Monkey C VS Code i poprawić ewentualne błędy zgłoszone przez konkretną wersję SDK.

Body Battery, pogoda i wschód/zachód słońca nie są jeszcze dodane. Stres korzysta z `ActivityMonitor.Info.stressScore`. Watch Face ma ograniczony dostęp do API; dostępność danych należy sprawdzić dla fēnix 7 Pro i aktualnego SDK. Nie należy zakładać, że wszystkie dane z zegarka są dostępne w tarczy.

## Budowanie i instalacja
1. Na komputerze zainstaluj Garmin Connect IQ SDK Manager: https://developer.garmin.com/connect-iq/sdk/ .
2. W SDK Manager pobierz SDK oraz urządzenia.
3. Zainstaluj Visual Studio Code i rozszerzenie **Monkey C** od Garmin.
4. Otwórz folder tego projektu w VS Code.
5. Uruchom `Monkey C: Verify Installation` z palety poleceń.
6. Uruchom `Monkey C: Build for Device`, wybierz **fēnix 7 Pro** i katalog wyjściowy.
7. Podłącz zegarek kablem USB. Skopiuj wygenerowany plik `.prg` do folderu `GARMIN/APPS` w pamięci zegarka.
8. Bezpiecznie odłącz zegarek. Tarcza powinna pojawić się na liście tarcz.

## Konfiguracja
Po instalacji: Connect IQ Store / Connect IQ na telefonie → Moje urządzenie → Moje aplikacje → Garmin Terminal → Ustawienia. Wybierz zawartość każdego z sześciu wierszy, a następnie zsynchronizuj ustawienia z zegarkiem.

## Publikacja w Connect IQ Store
Do prywatnego testu nie musisz publikować tarczy w sklepie. Publikacja wymaga eksportu `.iq` z VS Code, konta Garmin Developer i przejścia procesu weryfikacji Garmin.
