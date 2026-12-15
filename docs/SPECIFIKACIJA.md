# EventSwap: funkcionalna specifikacija

| | |
|---|---|
| **Člana** | Aleksander Filipović, Mark Šincek |
| **Repozitorij** | Javni GitHub repozitorij `eventswap` (povezava je v README.md) |
| **Platforma in orodja** | Android aplikacija (Flutter, Dart); Firebase Authentication in Cloud Firestore; Firebase Hosting za testno spletno različico |
| **Različica dokumenta** | 0.1, 15. 12. 2026 |

---

## 1. Uvod

### 1.1 Namen

EventSwap je mobilna aplikacija za preprodajo vstopnic med uporabniki (C2C). Uporabnik, ki ne more na dogodek, objavi svojo vstopnico. Kupec jo najde in zahteva neposredno od prodajalca. Plačilo se dogovorita med seboj.

### 1.2 Uporabniki

| Vloga | Opis |
|---|---|
| Prodajalec | objavi vstopnico, potrdi ali zavrne zahtevo, potrdi prejem |
| Kupec | pošlje zahtevo za nakup, potrdi prejem, oceni prodajalca |
| Administrator | odstrani katerokoli objavo; vloga se nastavi ročno v Firebase |

Vsak uporabnik je lahko hkrati prodajalec in kupec. Brez potrjenega e-naslova aplikacija prikaže samo zaslon za potrditev.

### 1.3 Obseg

**Aplikacija omogoča:** registracijo in prijavo, objavo, urejanje in brisanje vstopnic, iskanje, zahteve za nakup, potrditve, kontakt po potrditvi, ocene, profil in odstranitev objav administratorju.

**Izven obsega** (v tej različici):

- plačilo prek aplikacije, denar ostane med kupcem in prodajalcem,
- filtri po ceni, datumu in vrsti dogodka (ostane iskanje po nazivu in lokaciji),
- obvestila, klepet in zasebno dokazilo o nakupu,
- ocena kupca s strani prodajalca,
- pregled uporabnikov za administratorja,
- spletna različica kot izdelek (je samo za testiranje).

Nekatere od teh funkcij so bile navedene v prijavi. Tu so označene kot izven obsega, ker niso izvedene.

## 2. Funkcionalne zahteve

Prioritete (MoSCoW): **Must** obvezno, **Should** pomembno, **Won't** zavestno izpuščeno.

### US-01: Registracija in potrditev e-naslova

**Kot** gost **želim** račun z vzdevkom, e-pošto in geslom, **da** lahko objavljam in kupujem. **Prioriteta:** Must

```gherkin
Scenario: uspešna registracija
  Given zaslon Registracija in potrjeni pogoji uporabe
  When vnesem vzdevek, e-pošto, geslo z vsaj 6 znaki in enako ponovitev gesla
  Then se prikaže zaslon "Potrdi e-naslov"

Scenario: gesli se ne ujemata
  Given zaslon Registracija
  When vnesem različni gesli
  Then se prikaže "Gesli se ne ujemata."

Scenario: potrditev e-naslova
  Given sem kliknil povezavo iz e-pošte
  When pritisnem "Preveri potrditev"
  Then se odpre domača stran
```

### US-02: Prijava

**Kot** uporabnik **želim** se prijaviti z e-pošto in geslom ali z Google računom, **da** dostopam do računa. **Prioriteta:** Must

```gherkin
Scenario: napačno geslo
  Given zaslon Prijava
  When vnesem napačno geslo
  Then se prikaže "Napačen e-naslov ali geslo."

Scenario: prijava z Googlom
  Given imam Google račun
  When pritisnem "Nadaljuj z Google"
  Then se odpre domača stran

Scenario: ponastavitev gesla
  Given v polje vpišem e-pošto
  When pritisnem "Pozabljeno geslo?"
  Then se prikaže "Poslali smo povezavo za ponastavitev gesla."
```

### US-03: Iskanje in podrobnosti vstopnice

**Kot** uporabnik **želim** najti vstopnico po nazivu ali lokaciji in videti vse podatke, **da** se odločim za nakup. **Prioriteta:** Must

Na seznamu so vstopnice razvrščene po datumu, najbližji najprej. Gumb na dnu podrobnosti je odvisen od stanja vstopnice in mojega odnosa do nje.

```gherkin
Scenario: iskanje
  Given na seznamu so vstopnice
  When vpišem "festival" v iskalno vrstico
  Then so prikazane samo vstopnice, katerih naziv ali lokacija vsebuje "festival"

Scenario: brez zadetkov
  Given iskanje ne najde nobene vstopnice
  When vpišem "xyz"
  Then se prikaže "Ni dogodkov."

Scenario: rezervirana vstopnica
  Given vstopnica je rezervirana za drugega kupca
  When odprem podrobnosti
  Then je gumb "Rezervirano" onemogočen
```

### US-04: Objava, urejanje in brisanje vstopnice

**Kot** prodajalec **želim** objaviti, urediti in izbrisati svojo vstopnico, **da** je seznam pravilen. **Prioriteta:** Must

Ura je obvezna. Pri urejanju stanja vstopnice ni mogoče spremeniti. Brisanje zahteva potrditev.

```gherkin
Scenario: uspešna objava
  Given sem prijavljen s potrjenim e-naslovom
  When vnesem datum, uro, naziv, lokacijo in ceno ter pritisnem "Objavi vstopnico"
  Then je vstopnica na seznamu s stanjem "Na voljo"

Scenario: datum ne obstaja
  Given vnesem 31. 2. 2027
  When pritisnem "Objavi vstopnico"
  Then se prikaže "Datum ne obstaja. Preveri dan, mesec in leto."

Scenario: tuja vstopnica
  Given vstopnico je objavil drug uporabnik in nisem administrator
  When odprem podrobnosti
  Then gumba "Uredi" in "Izbriši" nista prikazana
```

### US-05: Zahteva za nakup

**Kot** kupec **želim** poslati zahtevo s ponujeno ceno, krajem srečanja in sporočilom, **da** se prodajalec lahko odloči. **Prioriteta:** Must

```gherkin
Scenario: uspešna zahteva
  Given vstopnica je na voljo in je ne objavil jaz
  When vnesem ponujeno ceno, kraj "Bežigrad" in pritisnem "Pošlji zahtevo"
  Then se prikaže "Zahteva je poslana. Prodajalec jo bo potrdil ali zavrnil."

Scenario: prazen kraj
  Given odprto je okno "Zahteva za nakup"
  When polje "Kje se dobita?" pustim prazno
  Then se prikaže "Vpiši, kje se dobita."
```

### US-06: Potrditev, zavrnitev, preklic in prejem

**Kot** prodajalec in kupec **želim** upravljati zahtevo do konca, **da** se nakup izpelje. **Prioriteta:** Must

```gherkin
Scenario: potrditev
  Given zahteva čaka potrditve in vstopnica je na voljo
  When prodajalec pritisne "Potrdi"
  Then je vstopnica "Rezervirano" in se prikaže kontakt

Scenario: zavrnitev
  Given zahteva čaka potrditve
  When prodajalec pritisne "Zavrni"
  Then zahteva dobi stanje "Zavrnjeno"

Scenario: prejem vstopnice
  Given zahteva je potrjena
  When kupec pritisne "Prejel sem vstopnico"
  Then je vstopnica "Prodano" in kupec lahko oceni prodajalca
```

### US-07: Kontakt po potrditvi

**Kot** kupec in prodajalec **želim** videti e-naslov druge strani po potrditvi, **da** se dogovorita za predajo. **Prioriteta:** Must

```gherkin
Scenario: pred potrditvijo kontakt ni viden
  Given zahteva čaka potrditve
  When pogledam podrobnosti in zavihek "Nakupi"
  Then e-naslov druge strani ni prikazan

Scenario: po potrditvi je kontakt viden
  Given prodajalec je potrdil zahtevo
  When odprem podrobnosti
  Then je prikazan "Kontakt prodajalca" z njegovim e-naslovom
```

**Znana omejitev:** e-naslov je že v dokumentu vstopnice, zato ga lahko prebere vsak prijavljen uporabnik (NFR-05).

### US-08: Ocena prodajalca

**Kot** kupec **želim** oceniti prodajalca po zaključenem nakupu, **da** drugi vedo, kakšna izkušnja je bila. **Prioriteta:** Must

Ocena je 1 do 5 zvezdic, komentar je neobvezen (do 300 znakov). Ena ocena za eno rezervacijo.

```gherkin
Scenario: uspešna ocena
  Given nakup je zaključen
  When izberem 4 zvezdice, napišem komentar in pošljem
  Then se prikaže "Hvala za oceno!" in povprečje prodajalca se posodobi

Scenario: druga ocena za isti nakup
  Given sem za ta nakup že oddal oceno
  When poskusim oceniti znova
  Then se prikaže "Ta nakup je že ocenjen."
```

### US-09: Moji nakupi in prodaje

**Kot** uporabnik **želim** videti vse svoje zahteve in njihova stanja, **da** vem, kaj moram narediti. **Prioriteta:** Must

Zaslon ima zavihka "Nakupi" in "Prodaje". Na kartici so naslov, cena, stanje, kraj in ponujena cena, kontakt po potrditvi ter gumbi glede na vlogo in stanje.

```gherkin
Scenario: prazen zavihek
  Given nisem poslal nobene zahteve
  When odprem zavihek "Nakupi"
  Then se prikaže "Še nimaš nakupov."

Scenario: zahteva za prodajo
  Given imam zahtevo, ki čaka potrditve
  When odprem zavihek "Prodaje"
  Then sta na kartici gumba "Potrdi" in "Zavrni"
```

### US-10: Moj profil

**Kot** uporabnik **želim** videti svoj profil z oceno in se odjaviti. **Prioriteta:** Should

```gherkin
Scenario: profil z oceno
  Given imam tri ocene s povprečjem 4,3
  When odprem profil
  Then se ob vzdevku prikaže "★ 4.3 (3 ocene)"

Scenario: odjava
  Given sem prijavljen
  When na profilu pritisnem odjavo
  Then se odpre zaslon za prijavo
```

### US-11: Pogoji uporabe

**Kot** uporabnik **želim** prebrati pogoje uporabe pred registracijo. **Prioriteta:** Should

```gherkin
Scenario: sprejem pogojev
  Given sem na zaslonu Registracija
  When pritisnem "pogoji uporabe" in nato "Sprejmem pogoje"
  Then je potrditveno polje obkljukano
```

### US-12: Odstranitev objave s strani administratorja

**Kot** administrator **želim** odstraniti neprimerno objavo, **da** zaščitim uporabnike. **Prioriteta:** Should

```gherkin
Scenario: administrator izbriše tujo vstopnico
  Given sem administrator
  When odprem tujo vstopnico, pritisnem "Izbriši" in potrdim
  Then vstopnica izgine s seznama
```

**Znana omejitev:** administrator nima pregleda uporabnikov v aplikaciji.

### Won't (zavestno izpuščeno)

- filtri po ceni, datumu in vrsti dogodka,
- obvestila, klepet in zasebno dokazilo o nakupu,
- plačilo prek aplikacije,
- ocena kupca s strani prodajalca,
- pregled uporabnikov za administratorja.

## 3. Nefunkcionalne zahteve

| Oznaka | Kategorija | Zahteva | Kako preverimo |
|---|---|---|---|
| NFR-01 | Zmogljivost | Domača stran s 50 vstopnicami se od odprtja do prikaza seznama prikaže v manj kot 2 s (brez fotografij) na Android napravi. | štoparica, tri ponovitve |
| NFR-02 | Zmogljivost | Iskanje po 50 vstopnicah prikaže rezultat v manj kot 0,3 s po vnosu znaka. | ročno na napravi |
| NFR-03 | Varnost (NETWORK) | Komunikacija s Firebase poteka prek HTTPS. V kodi ni naslovov `http://`. | `grep -rn "http://" lib/` |
| NFR-04 | Varnost (AUTH) | Vstopnice, zahteve in ocene lahko ustvari samo prijavljen uporabnik s potrjenim e-naslovom. Preverjajo pravila Firestore. | Rules playground v Firebase konzoli |
| NFR-05 | Zasebnost (PRIVACY) | E-naslov je viden samo drugi strani po potrditvi nakupa. **Ni izpolnjeno:** e-naslov je v dokumentu vstopnice (`ownerEmail`) in uporabnika (`email`). | pregled dokumentov v Firestore |
| NFR-06 | Varnost (STORAGE) | Aplikacija ne shranjuje gesel ali žetonov v shrambo naprave. | `grep -rn "SharedPreferences" lib/` |
| NFR-07 | Zanesljivost | Brez povezave se prikažejo zadnje prebrane vstopnice. Zapisi čakajo in se pošljejo, ko je povezava. **Znana omejitev:** uporabnik ni obveščen o čakajočih zapisih. | letalski način |
| NFR-08 | Dostopnost | Gumbi na zaslonih Prijava, Registracija, Objava vstopnice in Podrobnosti so visoki vsaj 48 dp. | pregled na napravi, Accessibility Scanner |
| NFR-09 | Združljivost | Aplikacija deluje na Android napravah, ki jih podpirata Flutter in Firebase SDK. Najnižja različica je minSdk v `android/app/build.gradle`. | namestitev APK na napravo z najnižjo različico |
| NFR-10 | Omejitve podatkov | Fotografija po stiskanju ima največ 900 000 znakov (približno 650 KB), stranica je največ 1080 px. | izberi veliko fotografijo |

### 3.1 Osebni podatki in dovoljenja

Aplikacija zbira e-naslov in vzdevek (Firebase Authentication in dokument `users`), fotografijo vstopnice (javna), kraj srečanja, sporočilo in ponujeno ceno (vidno kupcu in prodajalcu) ter ocene (javne). Ne zahteva nobenega nevarnega (runtime) dovoljenja. Fotografijo izberemo s sistemskim izbirnikom, zato dostop do galerije ni potreben.

## 4. Uporabniški vmesnik

### 4.1 Tok zaslonov

```mermaid
flowchart TB
    PR[Prijava] -->|registriraj se| RE[Registracija]
    RE -->|pogoji uporabe| PU["Pogoji uporabe"]
    PU -->|sprejmem| RE
    RE -->|uspešna registracija| VE["Potrdi e-naslov"]
    PR -->|uspešna prijava| VE
    VE -->|e-naslov potrjen| DO[Domača stran]
    DO -->|klik na vstopnico| PO[Podrobnosti]
    DO -->|plus| OB["Nov dogodek"]
    OB -->|shranjeno| DO
    PO -->|zahtevaj nakup| PO
    DO -->|profil| PF[Moj profil]
    PF -->|moji nakupi in prodaje| NP["Moji nakupi in prodaje"]
    NP -->|klik na kartico| PO
    PF -->|klik na vstopnico| PO
```

### 4.2 Zasloni

<table>
<tr>
<td align="center"><img src="img/prijava.png" width="180"><br><b>Prijava</b></td>
<td align="center"><img src="img/registracija.png" width="180"><br><b>Registracija</b></td>
<td align="center"><img src="img/potrditev.png" width="180"><br><b>Potrdi e-naslov</b></td>
</tr>
<tr>
<td align="center"><img src="img/pogoji.png" width="180"><br><b>Pogoji uporabe</b></td>
<td align="center"><img src="img/domaca.png" width="180"><br><b>Domača stran</b></td>
<td align="center"><img src="img/podrobnosti.png" width="180"><br><b>Podrobnosti</b></td>
</tr>
<tr>
<td align="center"><img src="img/objava.png" width="180"><br><b>Nov dogodek</b></td>
<td align="center"><img src="img/nakupi.png" width="180"><br><b>Moji nakupi</b></td>
<td align="center"><img src="img/prodaje.png" width="180"><br><b>Moje prodaje</b></td>
</tr>
<tr>
<td align="center"><img src="img/profil.png" width="180"><br><b>Moj profil</b></td>
<td></td>
<td></td>
</tr>
</table>

## 5. Arhitektura

### 5.1 Kontekst (C4, raven 1)

```mermaid
flowchart TB
    K([Kupec]) -->|išče, zahteva nakup, ocenjuje| APP
    P([Prodajalec]) -->|objavlja, potrjuje zahteve| APP
    A([Administrator]) -->|odstranjuje objave| APP
    APP["EventSwap<br/>Android aplikacija, Flutter"] -->|prijava in potrditev e-pošte| AUTH["Firebase Authentication"]
    APP -->|prijava z Google računom| GOOG["Google Sign-In"]
    APP -->|branje in pisanje podatkov| FS[("Cloud Firestore")]
    APP -->|izbira fotografije| GAL["Galerija naprave"]
```

### 5.2 Vsebniki (C4, raven 2)

Aplikacija nima lastnega strežnika. Podatke hrani Firebase, pravila Firestore pa preverjajo vloge in dovoljena prehajanja stanj.

```mermaid
flowchart LR
    subgraph NAPRAVA["Android naprava"]
        APP["Flutter aplikacija"]
        CACHE[("Predpomnilnik Firestore")]
        APP --- CACHE
    end
    APP -->|HTTPS| AUTH["Firebase Authentication"]
    APP -->|HTTPS| FS[("Cloud Firestore<br/>users, events, reservations, ratings")]
    APP -->|HTTPS| GS["Google Sign-In"]
    APP -->|sistemski izbirnik| GAL["Galerija"]
    WEB["Spletna različica<br/>Firebase Hosting<br/>samo za testiranje"] -.->|HTTPS| FS
```

### 5.3 Plasti aplikacije

```mermaid
flowchart TB
    UI["Zasloni in gradniki (screens, widgets)"] --> SVC["Storitve (services)"]
    UI --> MOD["Modeli (models)"]
    SVC --> MOD
    SVC --> SDK["Firebase SDK (Auth, Firestore)"]
```

Zasloni kličejo storitve, storitve uporabljajo modele in Firebase SDK. Knjižnice: firebase_core, firebase_auth, cloud_firestore, google_sign_in, image_picker, google_fonts, flutter_svg.

## 6. Podatkovni model

```mermaid
erDiagram
    USERS ||--o{ EVENTS : "objavi"
    USERS ||--o{ RESERVATIONS : "kupi"
    USERS ||--o{ RESERVATIONS : "prodaja"
    EVENTS ||--o{ RESERVATIONS : "ima"
    RESERVATIONS ||--o| RATINGS : "je ocenjena z"

    USERS {
        string id PK
        string email
        string name
        string role
    }
    EVENTS {
        string id PK
        string ownerId FK
        string status
        string reservedBy FK
    }
    RESERVATIONS {
        string id PK
        string eventId FK
        string buyerId FK
        string sellerId FK
        string status
    }
    RATINGS {
        string id PK
        string reservationId FK
        number stars
    }
```

Stari dokumenti brez polja `status` morajo imeti polje dodano ročno (`available`, pri prodanih `sold`). Aplikacija brez `status` prebere polje `sold`.

### users

ID dokumenta je UID iz Firebase Authentication.

| Atribut | Tip | Opis |
|---|---|---|
| email | string | e-naslov prijave |
| name | string | vzdevek (pri Googlu ime iz računa) |
| role | string | `user` ali `admin` (spremeni samo administrator v konzoli) |

### events

| Atribut | Tip | Opis |
|---|---|---|
| ownerId, ownerEmail | string | prodajalec (e-naslov je znana omejitev, NFR-05) |
| day, month, year, time | string | dan `"1"`–`"31"`, mesec `"1"`–`"12"`, leto, ura `"HH:mm"` (obvezna) |
| title, venue | string | naziv in lokacija |
| price | number | cena v evrih, celo število, najmanj 0 |
| status | string | `available`, `reserved` ali `sold` |
| reservedBy | string | UID kupca s potrjeno rezervacijo, sicer `""` |
| imageUrl | string | fotografija kot `data:image/jpeg;base64,…`, največ 900 000 znakov |
| createdAt | timestamp | čas objave |

### reservations

| Atribut | Tip | Opis |
|---|---|---|
| eventId, eventTitle | string | vstopnica in njen naziv ob zahtevi |
| sellerId, sellerEmail | string | prodajalec |
| buyerId, buyerEmail | string | kupec |
| price, offerPrice | number | cena vstopnice in ponujena cena |
| meetingPlace | string | kraj srečanja, največ 120 znakov |
| message | string | sporočilo prodajalcu, največ 300 znakov (neobvezno) |
| status | string | `requested`, `confirmed`, `rejected`, `cancelled`, `completed` |
| createdAt, updatedAt | timestamp | čas zahteve in zadnje spremembe |

### ratings

ID dokumenta je ID rezervacije, zato je ena rezervacija lahko ocenjena samo enkrat.

| Atribut | Tip | Opis |
|---|---|---|
| reservationId | string | ID rezervacije |
| sellerId, buyerId | string | ocenjeni prodajalec in ocenjevalec |
| eventTitle | string | naziv vstopnice |
| stars | number | celo število od 1 do 5 |
| comment | string | komentar, največ 300 znakov (neobvezno) |
| createdAt | timestamp | čas ocene |

## 7. Zunanji vmesniki

### 7.1 Firebase Authentication

Prijava z e-pošto in geslom, potrditev e-naslova, ponastavitev gesla. Dokumentacija: https://firebase.google.com/docs/auth. Avtentikacija je samodejna v Firebase SDK-ju.

```dart
await FirebaseAuth.instance.signInWithEmailAndPassword(email: email, password: geslo);
```

| Koda napake | Sporočilo v aplikaciji |
|---|---|
| `invalid-credential`, `wrong-password`, `user-not-found` | Napačen e-naslov ali geslo. |
| `email-already-in-use` | Ta e-naslov je že registriran. |
| `too-many-requests` | Preveč poskusov. Počakaj nekaj minut. |
| `network-request-failed` | Ni povezave z internetom. |
| druge | Prišlo je do napake. Poskusi znova. |

### 7.2 Cloud Firestore

Branje in pisanje zbirk `users`, `events`, `reservations` in `ratings`. Dokumentacija: https://firebase.google.com/docs/firestore. Pravila v `firestore.rules` preverijo prijavo, potrjen e-naslov, lastništvo in dovoljena prehajanja stanj. Dokument je omejen na 1 MiB.

```json
{
  "ownerId": "Xk3pQ9zLr2",
  "title": "Festival Ljubljana",
  "venue": "Križanke, Ljubljana",
  "price": 35,
  "status": "available"
}
```

Če pravila zavrnejo zapis, aplikacija prikaže `Napaka: tehnični opis`.

### 7.3 Google Sign-In in API naprave

| Vmesnik | Namen | Dovoljenje |
|---|---|---|
| Google Sign-In (https://pub.dev/packages/google_sign_in) | prijava z Google računom; na Androidu je potreben SHA-1 v Firebase | ni potrebno |
| Galerija (`image_picker`) | izbira fotografije vstopnice | ni potrebno (sistemski izbirnik) |

## 8. Dinamika

### 8.1 Objava vstopnice

```mermaid
sequenceDiagram
    actor P as Prodajalec
    participant A as Aplikacija
    participant F as Firestore
    P->>A: izpolni obrazec in izbere fotografijo
    A->>A: preveri dan, mesec, leto, uro, ceno in velikost fotografije
    alt napaka v obrazcu
        A-->>P: sporočilo pod poljem
    else obrazec je veljaven
        A->>F: add events (status available, ownerId, createdAt)
        Note over F: pravila preverijo prijavo, potrjen e-naslov in lastništvo
        alt pravila zavrnejo zapis
            F-->>A: permission-denied
            A-->>P: Napaka z opisom
        else zapis uspe
            F-->>A: nov dokument
            A-->>P: vrnemo se na domačo stran
        end
    end
```

### 8.2 Nakup: zahteva, potrditev in prejem

```mermaid
sequenceDiagram
    actor K as Kupec
    actor P as Prodajalec
    participant A as Aplikacija
    participant F as Firestore
    K->>A: Zahtevaj nakup (ponujena cena, kraj, sporočilo)
    A->>F: poizvedba: ali že obstaja odprta zahteva tega kupca
    A->>F: add reservations (status requested)
    Note over F: pravila preverijo, da vstopnica obstaja, je na voljo in da prodajalec ni kupec
    F-->>A: potrjeno
    A-->>K: Zahteva je poslana
    P->>A: Potrdi zahtevo
    A->>F: batch: reservation confirmed in event reserved
    alt vstopnica je že rezervirana
        F-->>A: napaka, pred pisanjem je preverjeno stanje
        A-->>P: Vstopnica je že rezervirana ali prodana
    else uspeh
        F-->>A: potrjeno
        A-->>P: Rezervacija potrjena
        Note over K,P: zaslona se samodejno osvežita in prikažeta kontakt
    end
    K->>A: Prejel sem vstopnico
    A->>F: batch: reservation completed in event sold
    F-->>A: potrjeno
    A-->>K: Nakup je zaključen
```

### 8.3 Ocena prodajalca

```mermaid
sequenceDiagram
    actor K as Kupec
    participant A as Aplikacija
    participant F as Firestore
    K->>A: izbere 4 zvezdice in napiše komentar
    A->>F: transakcija: preberi oceno z ID-jem rezervacije
    alt ocena že obstaja
        F-->>A: dokument obstaja
        A-->>K: Ta nakup je že ocenjen
    else ocene še ni
        A->>F: zapiši oceno v transakciji
        Note over F: pravila preverijo, da je rezervacija zaključena in da je ocenjevalec kupec
        F-->>A: potrjeno
        A-->>K: Hvala za oceno
    end
```

### 8.4 Stanja

Zahteva za nakup:

```mermaid
stateDiagram-v2
    [*] --> requested : kupec pošlje zahtevo
    requested --> confirmed : prodajalec potrdi
    requested --> rejected : prodajalec zavrne
    requested --> cancelled : kupec prekliče zahtevo
    confirmed --> completed : kupec potrdi prejem
    confirmed --> cancelled : kupec ali prodajalec prekliče
    rejected --> [*]
    cancelled --> [*]
    completed --> [*]
```

Vstopnica:

```mermaid
stateDiagram-v2
    [*] --> available : objava
    available --> reserved : prodajalec potrdi zahtevo
    reserved --> available : preklic potrjene rezervacije
    reserved --> sold : kupec potrdi prejem
    sold --> [*]
```

### 8.5 Algoritem: prikaz povprečne ocene

- **Vhod:** ocene prodajalca (zbirka `ratings`, celo število `stars` od 1 do 5).
- **Izhod:** število ocen `count` in povprečje `average` z eno decimalko.
- **Pravilo:** `average = vsota(stars) / count`. Če je `count = 0`, prikaže "Še ni ocen". Sicer `★ average (count beseda)`.
- **Oblika besede "ocena":** 1 ocena, 2 oceni, 3 ocene, 5 ocen, 12 ocen, 21 ocena.
- **Primer:** ocene 5, 4 in 4 dajo vsoto 13 in `count` 3, povprečje 4,333…, prikaz "★ 4.3 (3 ocene)".

## 9. Sledljivost

| Zgodba | Prioriteta | Zasloni | Preverjanje | Stanje |
|---|---|---|---|---|
| US-01 Registracija | Must | Registracija, Potrdi e-naslov | ročni test | narejeno |
| US-02 Prijava | Must | Prijava | ročni test | narejeno |
| US-03 Iskanje in podrobnosti | Must | Domača stran, Podrobnosti | ročni test | narejeno |
| US-04 Objava, urejanje, brisanje | Must | Nov dogodek, Podrobnosti | ročni test | narejeno |
| US-05 Zahteva za nakup | Must | Podrobnosti | ročni test | narejeno |
| US-06 Potrditev, zavrnitev, preklic, prejem | Must | Moji nakupi in prodaje | ročni test | narejeno |
| US-07 Kontakt po potrditvi | Must | Podrobnosti, Moji nakupi in prodaje | ročni test | delno (NFR-05) |
| US-08 Ocena prodajalca | Must | Moji nakupi in prodaje, Profil | ročni test | narejeno |
| US-09 Moji nakupi in prodaje | Must | Moji nakupi in prodaje | ročni test | narejeno |
| US-10 Moj profil | Should | Profil | ročni test | narejeno |
| US-11 Pogoji uporabe | Should | Registracija, Pogoji uporabe | ročni test | narejeno |
| US-12 Odstranitev objave | Should | Domača stran, Podrobnosti | ročni test z računom administratorja | delno (ni pregleda uporabnikov) |

Zgodba je narejena, ko so njeni scenariji ročno preverjeni na Android napravi.

## 10. Zgodovina sprememb

| Različica | Datum | Spremembe |
|---|---|---|
| 0.1 | 15. 12. 2026 | Prva različica specifikacije |
