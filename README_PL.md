# Garmin Terminal — fēnix 7S Pro (wersja startowa)

Projekt tarczy Connect IQ w stylu terminala: czarne tło, stonowana zieleń `#78B878`, nagłówek `garmin$ fenix`, duży zegar i sześć konfigurowalnych wierszy.

## Co zawiera prototyp
- nagłówek z własną nazwą po `garmin$` i dolny status (`$` na zielono, Bluetooth/wiadomości/bateria na biało w ciemnym motywie);
- wybór motywu **Dark** lub **Solarized light** w ustawieniach; ciemny zachowuje obecne kolory, jasny używa ciepłego kremowego tła, przygaszonego granatowo-szarego tekstu i oliwkowej zieleni;
- wybór domyślnej czcionki **Garmin** lub **Monospace** dla nagłówka, daty, pól i statusu (Fira Code na licencji OFL). Cyfry zegara używają czcionek Garmin w obu trybach;
- duży zegar, sekundy i datę;
- 6 niezależnie konfigurowanych wierszy: tętno, Body Battery, kroki, bateria %, stres, kalorie, dystans, piętra, dni baterii, pogoda, wschód/zachód słońca, VO₂max bieg/rower lub Off;
- zielone paski postępu dla Body Battery, baterii, kroków, stresu i pięter; metryki liczbowe pokazują jednostkę, np. `bpm`, `kcal`, `km` i `ml/kg/min`.

## Ważne ograniczenia
Projekt jest skonfigurowany dla produktu `fenix7spro`. Zbudowany lokalnie plik testowy trafia do `bin/garminterminalwatchface.prg`.

Pogoda pokazuje ostatnie warunki zapisane na zegarku, a godziny wschodu i zachodu wymagają dostępnej lokalizacji oraz zgody Positioning. Dolny licznik wiadomości korzysta z Connect IQ Complications; gdy zegarek nie udostępnia wartości, pokaże `0msg`. Gdy telefon nie jest połączony, status pokaże `-` zamiast `bt`. HRV nie jest dostępne przez API Connect IQ używane przez tę tarczę, więc nie ma go na liście pól.

## Budowanie i instalacja
1. Zainstaluj **Java JDK 11 lub nowsze** (np. JDK 17); Connect IQ SDK sam nie dostarcza Javy wymaganej do uruchomienia kompilatora. Sprawdź w Terminalu poleceniem `java -version`, a potem uruchom ponownie VS Code.
2. W SDK Manager upewnij się, że pobrane są Connect IQ SDK i urządzenia. W VS Code otwórz **folder `garmin-terminal-watchface`** (ten z `manifest.xml` i `monkey.jungle`), a nie katalog nadrzędny.
3. Z palety poleceń (`Cmd+Shift+P` na Macu) uruchom `Monkey C: Verify Installation`. Uruchom też `Monkey C: Generate a Developer Key`, wybierz lokalizację pliku klucza, a następnie w ustawieniach Monkey C wskaż ten plik jako **Developer Key Path**. Po instalacji tarczy zaakceptuj wymagane uprawnienia Positioning, Sensor History, Complication Subscriber i User Profile.
4. Aby uruchomić tarczę w symulatorze, otwórz plik z `source/*.mc`, przejdź do widoku **Run and Debug** i wybierz konfigurację **Run on fēnix 7S Pro**. Możesz uruchomić ją bez debugowania z menu **Run → Run Without Debugging** (na Macu zwykle `Ctrl+F5`). Konfiguracja znajduje się w `.vscode/launch.json`.
5. Aby zbudować plik do zegarka, podłącz fēnixa kablem USB i w palecie poleceń uruchom `Monkey C: Build for Device`. Wybierz **fēnix 7S Pro** i folder wyjściowy. Kreator wygeneruje plik `.prg`.
6. W Finderze otwórz pamięć zegarka i skopiuj `.prg` do `GARMIN/APPS`. Wysuń dysk bezpiecznie, odłącz zegarek, a następnie wybierz tarczę na zegarku: przytrzymaj **MENU → Tarcza zegarka → Dodaj nową** (nazwa menu może się różnić zależnie od języka/wersji systemu).

Kompilację można też uruchomić z palety jako `Monkey C: Build Current Project`. `Build for Device` jest wygodny do przygotowania pliku `.prg` do ręcznego skopiowania. W VS Code błędy kompilacji znajdziesz w panelu **Problems** i **Terminal**.

## Konfiguracja
W Connect IQ ustawisz **Color theme**, **Header name**, **Font** oraz zawartość każdego pola od **Row 1** do **Row 6**. Domyślne opcje to Dark, `fenix` i Garmin. Dłuższe nazwy nagłówka są skracane do miejsca dostępnego na tarczy. Monospace obsługuje podstawowe znaki łacińskie, w tym polskie litery. Domyślna kolejność pól to tętno, Body Battery, kroki, VO₂max na rowerze, pogoda, wschód i zachód słońca w jednym wierszu.

Ustawienia na telefonie są dostępne po instalacji z Connect IQ Store, także w wersji beta. Przy ręcznym kopiowaniu `.prg` ustawienia możesz wypróbować w symulatorze w **App Settings Editor**.

## Publikacja w Connect IQ Store
Do prywatnego testu nie musisz publikować tarczy w sklepie. Publikacja wymaga eksportu `.iq` z VS Code, konta Garmin Developer i przejścia procesu weryfikacji Garmin.
