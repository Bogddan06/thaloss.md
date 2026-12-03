# thaloss.md — iOS demo

Aplicație **nativă SwiftUI** pentru monitorizarea catamaranelor Thaloss și a bioreactoarelor. Se instalează ca aplicație separată pe iPhone, din Xcode. Nu necesită Expo, un server local sau React Native.

## Previzualizare

Capturi reale din simulatorul iOS:

| Monitorizare | Hartă | Rapoarte |
|---|---|---|
| ![Monitorizare](Screenshots/01-overview.png) | ![Hartă](Screenshots/03-map.png) | ![Rapoarte](Screenshots/04-reports.png) |

## Ce include

- **Acasă:** locație, stare dispozitiv, status utilizare, ultima activitate, baterie, conexiune, viteză, starea sistemelor și mod de operare.
- **Flotă:** trei dispozitive demonstrative, căutare după nume / ID și filtre activ / popas / offline.
- **Hartă:** poziții selectabile, traseu, straturi standard / satelit, zoom și recentrare.
- **Rapoarte:** evoluția biomasei și a oxigenului, parametrii bioreactorului, perioade de 3 / 7 zile și export CSV prin aplicația Fișiere.
- **Setări:** română / engleză / rusă / germană, redenumirea dispozitivului, oprirea simulării, resetarea scenariului și informații despre aplicație.
- Comenzile de pauză, reluare și schimbare a modului actualizează starea și jurnalul local. Dispozitivul offline nu acceptă comenzi.
- Preferințele, numele și modurile dispozitivelor se păstrează între lansări.

**Toate datele și comenzile sunt simulate. Nu există o conexiune cu echipamente reale.** Specia algelor nu este presupusă: cultura este prezentată ca un consorțiu demonstrativ de microalge.

## Rulare și instalare pe iPhone

Necesită Xcode 26 sau mai nou, iOS 18 sau mai nou și un Apple Account pentru semnare.

1. Clonează repository-ul și deschide `Thaloss.xcodeproj`.
2. În **Xcode → Settings → Apple Accounts**, autentifică-te în contul tău Apple.
3. Conectează iPhone-ul printr-un cablu de date, deblochează-l și confirmă **Trust This Computer** dacă apare.
4. Activează **Settings → Privacy & Security → Developer Mode** pe iPhone dacă Xcode o solicită. Telefonul poate cere o repornire.
5. În targetul **Thaloss → Signing & Capabilities**, alege echipa ta Apple și lasă semnarea automată activată. Dacă identificatorul este ocupat, folosește un Bundle Identifier unic.
6. Alege iPhone-ul din selectorul destinației, apoi **Run (⌘R)**.

Aplicația apare pe ecranul principal ca **thaloss.md**. Un Personal Team gratuit are limite de provisioning și necesită periodic resemnarea aplicației. Pentru distribuție prin TestFlight sau App Store este necesară configurarea Apple Developer corespunzătoare. Un `.ipa` nesemnat nu poate fi instalat direct pe orice iPhone.

Configurarea specifică Mac-ului poate fi păstrată în `Config/Local.xcconfig`, fișier exclus din Git:

```xcconfig
DEVELOPMENT_TEAM = YOUR_APPLE_TEAM_ID
GOOGLE_MAPS_API_KEY = YOUR_RESTRICTED_IOS_MAPS_KEY
```

## Google Maps

SDK-ul nativ **Google Maps for iOS 11.4.0** este inclus prin Swift Package Manager și fixat în `Package.resolved`.

Fără cheie, aplicația folosește **Apple Maps**, etichetat explicit în interfață. Markerii, stările, selecția și traseele sunt funcționale. Nu afișăm o hartă Apple drept Google Maps.

Pentru activarea Google Maps:

1. Creează sau selectează un proiect Google Cloud cu billing configurat.
2. Activează **Maps SDK for iOS** și creează o cheie API.
3. Restricționează cheia la aplicația iOS cu Bundle Identifier-ul tău și la Maps SDK for iOS.
4. Adaugă `GOOGLE_MAPS_API_KEY` în `Config/Local.xcconfig` și reconstruiește aplicația.

Aplicația va alege automat harta Google la următoarea lansare. Accesul la tile-uri Google necesită internet și o cheie validă, autorizată în Google Cloud. Un API key cu format corect, dar invalid, va necesita corectarea configurației Google Cloud.

Documentație oficială: [configurarea Google Maps SDK](https://developers.google.com/maps/documentation/ios-sdk/config), [cheia API](https://developers.google.com/maps/documentation/ios-sdk/get-api-key), [rularea pe un dispozitiv Apple](https://developer.apple.com/documentation/xcode/running-your-app-in-simulator-or-on-a-device).

## Build și verificare

```sh
xcodebuild -resolvePackageDependencies -project Thaloss.xcodeproj -scheme Thaloss
xcodebuild -project Thaloss.xcodeproj -scheme Thaloss \
  -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO build
```

Testele unitare acoperă comenzile și protecția dispozitivelor offline, persistența preferințelor, mișcarea simulată și marcarea sursei locale în datele exportate. Testul de interfață verifică navigarea, pauză / reluare, filtrarea flotei, harta, rapoartele și setările.

```sh
xcodebuild -project Thaloss.xcodeproj -scheme Thaloss \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro' \
  -parallel-testing-enabled NO CODE_SIGNING_ALLOWED=NO test
```

Alege numele unui simulator instalat pe Mac-ul tău. Pe un runner CI este verificată compilarea pentru simulator.

Verificat local cu Xcode 26.3 și simulator iPhone 17 Pro / iOS 26.3.1: **6 teste trecute, 0 eșecuri**. Instalat și lansat și pe iPhone 17 Pro Max cu iOS 26.5. Testul de limbă verifică rusa, trecerea la germană și persistența după relansare. Capturile din acest repository provin din aceeași rulare de teste.

## Structură

```text
Thaloss/
  ThalossApp.swift    — aplicație, navigare și configurare Maps
  Theme.swift         — culori, tipografie și componente comune
  Models.swift        — stare demo, dispozitive, comenzi și persistență
  Localizations.swift — texte pentru română, engleză, rusă și germană
  Dashboard.swift     — monitorizare, flotă și jurnal
  MapScreen.swift     — Google Maps + fallback Apple Maps
  Reports.swift       — grafice și export CSV
  Settings.swift      — preferințe și informații
  Assets.xcassets/    — logo-urile originale și modelul CAD
  Fonts/             — fonturile folosite de site
Config/              — configurare locală, fără chei în repository
ThalossTests/        — teste unitare
ThalossUITests/      — test de interfață
```

## Identitate vizuală

Surse: logo-urile, modelul CAD și design system-ul din proiectul local **thaloss-vscode 10**. Proiectele originale nu au fost modificate. Simbolul aplicației este un **T geometric centrat**, conform reviziei cerute. Sursa vectorială este `Brand/thaloss-symbol.svg`, iar iconițele se pot regenera cu `swift scripts/generate_brand_assets.swift`.

| Token | Culoare |
|---|---|
| Ink | `#0B1F1A` |
| Deep | `#0F2E27` |
| Forest | `#1E4A3D` |
| Algae | `#5FA987` |
| Algae light | `#9FCBB2` |
| Sand | `#F4F0E6` |
| Paper | `#FBFAF6` |
| Amber | `#C9974F` |

Tipografie: **Space Grotesk**, **Inter**, **IBM Plex Mono**. Licențele fonturilor sunt în `ThirdPartyNotices/`.

## Conectarea viitoare la hardware

`DemoStore` este sursa locală de date. Integrarea unui backend autenticat va înlocui generarea de date și comenzile locale. Nu există momentan un backend, autentificare de operator sau confirmare de execuție din partea unui dispozitiv fizic. Scenariul demonstrativ nu este potrivit pentru controlul unui catamaran real.
