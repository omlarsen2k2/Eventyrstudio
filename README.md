# Norske eventyr og barnesanger (MVP)

En enkel Flutter-app med to seksjoner: **Eventyr** og **Sanger**. Innhold lastes lokalt fra JSON (offline).
- Forside med to knapper (hvite, sort tekst, grå bakgrunn).
- Lister viser elementer.
- Detaljside viser beskrivelse og eventuell tekst.
- Lyd er klargjort som felt, men avspilling er ikke koblet på (du kan legge til `just_audio` senere).

## Bygg og kjør
```bash
flutter pub get
flutter run
```

## Bygg .aab for Play Store
```bash
flutter build appbundle --release
```
Last opp `build/app/outputs/bundle/release/app-release.aab` i Google Play Console.

## Legg til lyd (valgfritt)
- Plasser filer i `assets/audio/` (opprett mappen).
- Oppdater `pubspec.yaml` med stien.
- Sett `audioAsset`-felt på elementene i JSON.

## Rediger innhold
- `assets/content/tales.json`
- `assets/content/songs.json`
