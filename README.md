# EventSwap

Mobilna aplikacija za varno preprodajo vstopnic za koncerte, festivale, športne prireditve in gledališke predstave. Uporabniki med seboj prodajajo in kupujejo vstopnice (C2C).

**Predmet:** Elektronsko in mobilno poslovanje, 2026/27 <br>
**Avtorja:** Aleksander Filipović, Mark Šincek <br>
**Platforma:** Android aplikacija (Flutter, Dart); Firebase Authentication in Cloud Firestore <br>

**Specifikacija:** [docs/SPECIFIKACIJA.md](docs/SPECIFIKACIJA.md)

## Spletna različica (samo za testiranje)

Aplikacija je objavljena tudi na spletu na naslovu **https://eventswap-9083e.web.app/**. Spletna različica je napisana v Dartu s Flutterjem in je namenjena samo testiranju na tem naslovu. Oddaja projekta je Android aplikacija.

## Kaj aplikacija počne

- Registracija z e-pošto (s potrditvijo e-naslova) ali z Google računom
- Objava vstopnice: dan, mesec, leto, ura, naziv, lokacija, cena in neobvezna fotografija
- Pregled in iskanje vstopnic po nazivu in lokaciji
- Podrobnosti vstopnice z vidnim stanjem (na voljo, rezervirano, prodano)
- Zahteva za nakup s ponujeno ceno, krajem srečanja in sporočilom
- Potrditev, zavrnitev ali preklic zahteve ter potrditev prejema
- Kontakt med kupcem in prodajalcem šele po potrditvi
- Ocena prodajalca (1 do 5 zvezdic) po zaključenem nakupu
- Moj profil s povprečno oceno, statistiko in mojimi nakupi in prodajami
- Administrator lahko odstrani katerokoli objavo

## Kaj aplikacija ne počne (v tej različici)

Plačila prek aplikacije (dogovor med kupcem in prodajalcem), filtrov po ceni in datumu, obvestil, klepeta in pregleda uporabnikov za administratorja. Podrobnosti so v specifikaciji, poglavje 1.3.

## Struktura repozitorija

```
eventswap/
├── README.md
├── docs/
│   ├── SPECIFIKACIJA.md
│   └── img/
└── eventswap/
    ├── lib/
    │   ├── main.dart
    │   ├── firebase_options.dart
    │   ├── parts.dart
    │   ├── theme.dart
    │   ├── models/
    │   │   ├── app_user.dart
    │   │   ├── event.dart
    │   │   └── reservation.dart
    │   ├── screens/
    │   │   ├── login_screen.dart
    │   │   ├── register_screen.dart
    │   │   ├── verify_email_screen.dart
    │   │   ├── terms_screen.dart
    │   │   ├── home_screen.dart
    │   │   ├── details_screen.dart
    │   │   ├── event_form_screen.dart
    │   │   ├── trades_screen.dart
    │   │   └── profile_screen.dart
    │   ├── services/
    │   │   ├── auth_service.dart
    │   │   ├── event_service.dart
    │   │   ├── reservation_service.dart
    │   │   └── storage_service.dart
    │   └── widgets/
    │       ├── app_bottom_bar.dart
    │       ├── event_actions.dart
    │       ├── event_card.dart
    │       └── event_image.dart
    ├── assets/
    │   └── images/
    │       ├── logo.png
    │       └── google_g.svg
    ├── firestore.rules
    ├── firebase.json
    ├── .firebaserc
    └── .gitignore
```

## Zagon aplikacije

Vse poti v tem razdelku so glede na mapo projekta `eventswap/eventswap`.

### Potrebno

- Flutter SDK (stabilna različica) in Android Studio
- Android telefon ali emulator
- Firebase projekt `eventswap-9083e` (nastavitve so že v `lib/firebase_options.dart`)

### Koraki

1. Repozitorij prenesi z GitHuba z gumbom **Code** (kloniranje ali Download ZIP). V terminalu odpri mapo projekta in namesti odvisnosti:
   ```
   cd eventswap\eventswap
   flutter pub get
   ```
2. V Firebase konzoli odpri Authentication → Sign-in method in vklopi **Email/Password** in **Google**.
3. Za Android prenesi `google-services.json` in ga shrani v `android/app/`. Za prijavo z Googlom dodaj SHA-1 prstni odtis: v mapi `android` zaženi `.\gradlew signingReport` in vrednost dodaj v Firebase.
4. V Firestore → Rules prilepi vsebino datoteke `firestore.rules` in klikni Publish.
5. Zaženi aplikacijo: `flutter run`.

### Namestitev na telefon brez Android Studia

V mapi projekta zaženi:

```
flutter build apk --release
```

APK je v `build\app\outputs\flutter-apk\app-release.apk`.

### Administrator

Administrator se nastavi ročno. V Firestore v dokumentu `users` z ID-jem svojega računa (UID najdeš v Authentication → Users) nastavi polje `role` na `admin`. Uporabnik te vloge ne more dati sam sebi.

## Znane omejitve

- E-naslov prodajalca je v dokumentu vstopnice in je berljiv prijavljenim uporabnikom (specifikacija, NFR-05).
- Zapisi brez povezave čakajo v Firestore, aplikacija o tem uporabnika ne obvešča (NFR-07).
- Administrator lahko odstranjuje objave, uporabnikov v aplikaciji ne more pregledovati.

## Dokumentacija

- `docs/SPECIFIKACIJA.md`: uporabniške zgodbe, nefunkcionalne zahteve, arhitektura, podatkovni model in diagrami.
- `docs/img/`: slike zaslonov.
