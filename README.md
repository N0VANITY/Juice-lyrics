# Juice Lyrics

Minimalistyczna, czarna aplikacja na Androida, która wykrywa odtwarzany utwór Juice WRLD
i pokazuje jego tekst — także wersje unreleased, session edity i alternatywne tytuły.

## Funkcje

- Automatyczne wykrywanie odtwarzanej piosenki (MediaSession), bez pokazywania stron WWW
- Teksty z kilku źródeł: LRCLIB, lyrics.lol, azlyrics.biz, juicewrld.io (tracker), lyrics.ovh
- Dopasowanie alternatywnych i roboczych tytułów oraz wersji (Studio Sessions, Session Edit, Demo…)
- Zsynchronizowane teksty (LRC) z podświetlaniem aktualnej linijki i autoscrollem
- Tłumaczenie na polski przez AI — slang tłumaczony po sensie, nie słowo w słowo
  (opcjonalny własny klucz API Gemini, przechowywany tylko na telefonie)
- Okładka albumu, przyciski poprzedni/następny, zmiana utworu gestem swipe z krawędzi ekranu
- Ręczne wyszukiwanie tekstu
- Aktualizacje w aplikacji prosto z tego repozytorium

## Aktualizacje

Aplikacja sprawdza przy uruchomieniu plik `update.json` w tym repozytorium.
Jeśli jest nowsza wersja, pokazuje pasek aktualizacji, pobiera `JuiceLyrics.apk.b64`,
dekoduje go do pliku APK i otwiera instalator.

## Uwagi

- Pakiet: `pl.dawid.juicelyrics`, Android 8.0+ (minSdk 26)
- Wymaga dostępu do powiadomień (tylko do wykrywania odtwarzanej muzyki, treści powiadomień nie są czytane)
- Teksty należą do ich właścicieli; aplikacja jedynie je wyszukuje i wyświetla
