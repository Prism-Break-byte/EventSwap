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

EventSwap je mobilna aplikacija za preprodajo vstopnic med uporabniki (C2C). Uporabnik, ki zaradi bolezni, pomanjkanja časa ali spremenjenih načrtov ne more na dogodek, lahko svojo vstopnico objavi in jo ponudi drugemu uporabniku. Kupec, ki išče vstopnice za razprodane dogodke, jo najde in zahteva neposredno od prodajalca. Aplikacija vodi objave, zahteve, potrditve, kontakt in ocene. Plačilo se dogovorita kupec in prodajalec sama.

### 1.2 Uporabniki

| Vloga | Opis |
|---|---|
| Prodajalec | Prijavljen uporabnik, ki objavi vstopnico, potrdi ali zavrne zahtevo in potrdi, da je kupec vstopnico prejel. |
| Kupec | Prijavljen uporabnik, ki pošlje zahtevo za nakup, potrdi prejem in oceni prodajalca. Vsak uporabnik je lahko hkrati prodajalec in kupec. |
| Administrator | Uporabnik z vlogo `admin`, ki lahko ureja in briše katerokoli objavo. Vloga se nastavi ročno v konzoli Firebase. |

Neprijavljen uporabnik vidi samo zaslone za prijavo, registracijo in pogoje uporabe. Uporabnik brez potrjenega e-naslova vidi samo zaslon za potrditev e-naslova. Vstopnic ne vidi noben neprijavljen uporabnik.

### 1.3 Obseg

**Aplikacija omogoča:**

- registracijo z e-pošto in geslom ali z Google računom, potrditev e-naslova in ponastavitev gesla (US-01 do US-04),
- objavo, urejanje in brisanje vstopnic z neobvezno fotografijo (US-06, US-07),
- pregled, iskanje po nazivu in lokaciji ter podrobnosti vstopnice (US-05, US-08),
- zahtevo za nakup s ponujeno ceno, krajem srečanja in sporočilom (US-09),
- potrditev, zavrnitev, preklic in potrditev prejema (US-10, US-11),
- kontakt med kupcem in prodajalcem po potrditvi (US-12),
- oceno prodajalca po zaključenem nakupu (US-13),
- pregled lastnih nakupov in prodaj ter profila z oceno (US-14, US-15),
- pogoje uporabe (US-16) in odstranitev objav s strani administratorja (US-17).

**Izven obsega** (v tej različici aplikacija tega ne počne):

- plačilo prek aplikacije. Aplikacija denarja ne prejme in ga ne zadrži. Plačilo se dogovorita kupec in prodajalec sama.
- filtriranje po ceni, datumu, lokaciji ali vrsti dogodka. Na voljo je samo iskanje po nazivu in lokaciji.
- razvrščanje in filtriranje po kategorijah dogodkov.
- obvestila (potisna ali znotraj aplikacije).
- klepet med kupcem in prodajalcem.
- zasebno dokazilo o nakupu. Fotografija vstopnice je javno vidna.
- ocena kupca s strani prodajalca.
- pregled uporabnikov za administratorja. Administrator lahko odstranjuje objave, uporabniških računov pa ne more upravljati.
- spletna različica aplikacije. Spletna različica je v projektu samo za testiranje in ni del oddaje.

V prijavi seminarske naloge so bile navedene nekatere od teh funkcij (filtri, obvestila, zadržanje denarja v aplikaciji, zasebno dokazilo o nakupu). Te so tu označene kot izven obsega, ker niso izvedene.

### 1.4 Slovar pojmov

| Pojem | Pomen v tej aplikaciji |
|---|---|
| Vstopnica (objava) | Oglas prodajalca za eno vstopnico za določen dogodek. Ima datum, uro, lokacijo, ceno in neobvezno fotografijo. |
| Stanje vstopnice | `available` (na voljo), `reserved` (rezervirana za enega kupca), `sold` (prodana). |
| Zahteva za nakup | Rezervacija v stanju `requested`. Kupec jo pošlje s ponujeno ceno, krajem srečanja in sporočilom. |
| Potrditev | Prodajalec potrdi zahtevo. Vstopnica postane rezervirana za tega kupca in kontakt se prikaže obema. |
| Prejem | Kupec potrdi, da je vstopnico dobil. Rezervacija postane `completed`, vstopnica `sold`. |
| Ponujena cena | Cena, ki jo kupec ponudi prodajalcu. Privzeto je enaka ceni vstopnice. |
| Ocena | 1 do 5 zvezdic in neobvezen komentar, ki ga kupec odda prodajalcu po zaključenem nakupu. Ena ocena na eno rezervacijo. |
| Vzdevek | Ime uporabnika, prikazano na profilu. Shranjeno v polju `name`. |

---

## 2. Funkcionalne zahteve

**Prioritete (MoSCoW):** **Must**: brez tega aplikacija nima smisla, mora delovati na zagovoru. **Should**: pomembno, naredimo, če je mogoče. **Could**: dobrodošlo, če ostane čas. **Won't**: zavestno izpuščeno.

### US-01: Registracija z e-pošto

**Kot** gost **želim** ustvariti račun z vzdevkom, e-pošto in geslom, **da** lahko objavljam in kupujem vstopnice.

**Prioriteta:** Must

```gherkin
Scenario: uspešna registracija
  Given zaslon Registracija je odprt in pogoji uporabe še niso potrjeni
  When vnesem vzdevek, e-pošto, geslo z vsaj 6 znaki, enako ponovitev gesla in obkljukam pogoje
  And pritisnem "Registriraj se"
  Then se prikaže zaslon "Potrdi e-naslov" in na e-pošto pride povezava za potrditev

Scenario: gesli se ne ujemata
  Given zaslon Registracija je odprt
  When vnesem različni gesli in pritisnem "Registriraj se"
  Then se prikaže sporočilo "Gesli se ne ujemata." in račun se ne ustvari

Scenario: e-naslov je že registriran
  Given na e-naslov je že registriran račun
  When pritisnem "Registriraj se" z veljavnimi podatki
  Then se prikaže sporočilo "Ta e-naslov je že registriran."
```

### US-02: Prijava z e-pošto in geslom

**Kot** registriran uporabnik **želim** se prijaviti z e-pošto in geslom, **da** dostopam do svojega računa.

**Prioriteta:** Must

```gherkin
Scenario: uspešna prijava
  Given imam potrjen račun
  When vnesem e-pošto in geslo ter pritisnem "Prijava"
  Then se odpre domača stran s seznamom vstopnic

Scenario: napačno geslo
  Given imam potrjen račun
  When vnesem pravilno e-pošto in napačno geslo
  Then se prikaže sporočilo "Napačen e-naslov ali geslo." in ostanem na zaslonu za prijavo

Scenario: ponastavitev gesla
  Given na zaslonu za prijavo sem vnesel e-pošto
  When pritisnem "Pozabljeno geslo?"
  Then se prikaže sporočilo "Poslali smo povezavo za ponastavitev gesla."
  And če e-pošte nisem vnesel, se prikaže "Najprej vnesi e-naslov."
```

### US-03: Prijava z Google računom

**Kot** uporabnik **želim** se prijaviti z Google računom, **da** ne rabim ustvarjati novega gesla.

**Prioriteta:** Should

```gherkin
Scenario: uspešna prijava z Googlom
  Given imam Google račun
  When pritisnem "Nadaljuj z Google" in izberem račun
  Then se odpre domača stran, ker je Google e-naslov potrjen

Scenario: prekinjena prijava
  Given odprto je okno za izbiro Google računa
  When okno zaprem brez izbire
  Then se prikaže sporočilo "Prijava z Googlom je bila prekinjena."
```

### US-04: Potrditev e-naslova

**Kot** nov uporabnik **želim** potrditi e-naslov s povezavo, **da** lahko objavljam in kupujem.

**Prioriteta:** Must

```gherkin
Scenario: e-naslov je potrjen
  Given sem kliknil potrditveno povezavo iz e-pošte
  When na zaslonu "Potrdi e-naslov" pritisnem "Preveri potrditev"
  Then se odpre domača stran

Scenario: e-naslov še ni potrjen
  Given nisem še kliknil povezave
  When pritisnem "Preveri potrditev"
  Then se prikaže sporočilo "E-naslov še ni potrjen. Preveri e-pošto."

Scenario: ponovno pošiljanje
  Given nisem prejel povezave
  When pritisnem "Ponovno pošlji e-pošto"
  Then se prikaže sporočilo "Potrditvena povezava je ponovno poslana."
```

### US-05: Pregled in iskanje vstopnic

**Kot** prijavljen uporabnik **želim** pregledati vstopnice in iskati po nazivu ali lokaciji, **da** hitro najdem dogodek.

**Prioriteta:** Must

```gherkin
Scenario: razvrščanje po datumu
  Given na seznamu so vstopnice za tri različne datume
  When odprem domačo stran
  Then so vstopnice razvrščene od najbližjega datuma proti poznejšemu

Scenario: iskanje po nazivu
  Given na seznamu je vstopnica z nazivom "Festival Ljubljana"
  When v iskalno vrstico vpišem "festival"
  Then so na seznamu prikazane samo vstopnice, katerih naziv ali lokacija vsebuje "festival", ne glede na velike in male črke

Scenario: brez zadetkov
  Given na seznamu ni vstopnice z vpisanim iskanjem
  When vpišem "xyz"
  Then se prikaže sporočilo "Ni dogodkov."
```

### US-06: Objava vstopnice

**Kot** prodajalec **želim** objaviti vstopnico z datumom, uro, lokacijo, ceno in fotografijo, **da** jo lahko kupci najdejo.

**Prioriteta:** Must

Polja obrazca: dan (1 do 31), mesec (izbira iz seznama), leto (2000 do 2100), ura (izbira iz časovnika v obliki HH:mm), naziv (obvezno), lokacija (obvezno), cena (celo število, najmanj 0 €), fotografija (neobvezna).

```gherkin
Scenario: uspešna objava
  Given sem prijavljen z potrjenim e-naslovom in odprt je obrazec "Nov dogodek"
  When vnesem dan 12, mesec junij, leto 2027, uro 19:00, naziv, lokacijo in ceno 35 ter pritisnem "Objavi vstopnico"
  Then se vrnem na domačo stran in vstopnica je na seznamu s stanjem "Na voljo"

Scenario: datum ne obstaja
  Given je odprt obrazec "Nov dogodek"
  When vnesem dan 31, mesec februar, leto 2027 in pritisnem "Objavi vstopnico"
  Then se prikaže sporočilo "Datum ne obstaja. Preveri dan, mesec in leto." in vstopnica se ne shrani

Scenario: datum je v preteklosti
  Given je odprt obrazec "Nov dogodek"
  When vnesem datum, ki je že minil, in pritisnem "Objavi vstopnico"
  Then se prikaže sporočilo "Datum dogodka je v preteklosti." in vstopnica se ne shrani

Scenario: ura ni izbrana
  Given je odprt obrazec "Nov dogodek", vsa polja so izpolnjena razen ure
  When pritisnem "Objavi vstopnico"
  Then pod poljem "Ura" piše "Izberi uro" in vstopnica se ne shrani

Scenario: cena ni celo število
  Given je odprt obrazec "Nov dogodek"
  When v polje "Cena (€)" vpišem 35,5 in pritisnem "Objavi vstopnico"
  Then pod poljem piše "Vpiši celo število"

Scenario: fotografija je prevelika
  Given izberem fotografijo, ki po stiskanju presega 900 000 znakov zapisa
  When se obdelava fotografije zaključi
  Then se prikaže sporočilo "Slika je prevelika. Izberi manjšo ali bolj preprosto sliko."
```

### US-07: Urejanje in brisanje vstopnice

**Kot** prodajalec **želim** urediti ali izbrisati svojo vstopnico, **da** podatki ostanejo pravilni.

**Prioriteta:** Must

Pri urejanju se spremenijo datum, ura, naziv, lokacija, cena in fotografija. Stanja vstopnice z urejanjem ni mogoče spremeniti. Brisanje zahteva potrditev.

```gherkin
Scenario: urejanje lastne vstopnice
  Given sem prodajalec vstopnice za 35 €
  When spremenim ceno na 30 € in pritisnem "Shrani spremembe"
  Then se podrobnosti prikažejo s ceno 30 € in stanje ostane "Na voljo"

Scenario: brisanje, ki ga prekličem
  Given sem prodajalec vstopnice
  When pritisnem "Izbriši" in v pogovornem oknu "Izbrišem dogodek?" izberem "Prekliči"
  Then vstopnica ostane na seznamu

Scenario: vstopnica drugega uporabnika
  Given vstopnico je objavil drug uporabnik in nisem administrator
  When odprem podrobnosti vstopnice
  Then gumba "Uredi" in "Izbriši" nista prikazana
```

### US-08: Podrobnosti vstopnice

**Kot** uporabnik **želim** videti vse podatke o vstopnici, **da** se odločim, ali jo želim kupiti.

**Prioriteta:** Must

Podrobnosti prikažejo fotografijo, datum, uro, ceno, prodajalca, njegovo oceno in tri korake nakupa. Gumb na dnu je odvisen od stanja.

| Stanje (v tem vrstnem redu) | Gumb na dnu |
|---|---|
| Vstopnica je moja | "To je tvoja vstopnica" (onemogočen) |
| Moja zahteva je zaključena | "Nakup zaključen" (onemogočen) |
| Moja zahteva je potrjena | "Rezervirano zate" (onemogočen) |
| Moja zahteva čaka potrditve | "Zahteva poslana" (onemogočen) |
| Vstopnica je prodana | "Prodano" (onemogočen) |
| Vstopnica je rezervirana za drugega kupca | "Rezervirano" (onemogočen) |
| Vstopnica je na voljo | "Zahtevaj nakup" |

```gherkin
Scenario: vstopnica je na voljo
  Given vstopnica je na voljo in je ne objavil jaz
  When odprem podrobnosti
  Then je prikazan gumb "Zahtevaj nakup" in stanje "Na voljo"

Scenario: vstopnica je bila izbrisana
  Given odprem podrobnosti vstopnice, ki jo je medtem izbrisal prodajalec
  When se zaslon osveži
  Then se prikaže sporočilo "Dogodek ni več na voljo."
```

### US-09: Zahteva za nakup

**Kot** kupec **želim** poslati zahtevo za nakup s ponujeno ceno, krajem srečanja in sporočilom, **da** se prodajalec lahko odloči.

**Prioriteta:** Must

Okno za zahtevo ima tri polja: ponujena cena (privzeto cena vstopnice), kraj srečanja (obvezno, do 120 znakov) in sporočilo prodajalcu (neobvezno, do 300 znakov).

```gherkin
Scenario: uspešna zahteva
  Given sem prijavljen z potrjenim e-naslovom in vstopnica je na voljo
  When pritisnem "Zahtevaj nakup", vnesem ponujeno ceno 30, kraj "Bežigrad, pred vhodom" in pritisnem "Pošlji zahtevo"
  Then se prikaže sporočilo "Zahteva je poslana. Prodajalec jo bo potrdil ali zavrnil." in gumb se spremeni v "Zahteva poslana"

Scenario: lastna vstopnica
  Given vstopnica je objavljena z mojim računom
  When odprem podrobnosti
  Then je gumb "To je tvoja vstopnica" onemogočen in nakup ni mogoč

Scenario: prazen kraj srečanja
  Given je odprto okno "Zahteva za nakup"
  When polje "Kje se dobita?" pustim prazno in pošljem
  Then se prikaže sporočilo "Vpiši, kje se dobita."

Scenario: vstopnica je v tem času rezervirana
  Given zaslon z vstopnico je odprt, medtem pa jo je prodajalec potrdil drugemu kupcu
  When pošljem zahtevo
  Then se prikaže sporočilo "Vstopnica ni več na voljo."

Scenario: podvojena zahteva
  Given sem na drugi napravi že poslal zahtevo za to vstopnico, na tej napravi pa zaslon še kaže gumb "Zahtevaj nakup"
  When pošljem novo zahtevo
  Then se prikaže sporočilo "Zahteva za to vstopnico je že poslana."
```

### US-10: Potrditev, zavrnitev in preklic zahteve

**Kot** prodajalec **želim** potrditi, zavrniti ali preklicati zahtevo, **da** nadzorujem, komu prodam.

**Prioriteta:** Must

```gherkin
Scenario: potrditev zahteve
  Given imam zahtevo v stanju "Čaka potrditve" in vstopnica je na voljo
  When v zavihku "Prodaje" pritisnem "Potrdi"
  Then se prikaže sporočilo "Rezervacija potrjena. Kupec zdaj vidi tvojo e-pošto." in vstopnica je "Rezervirano"

Scenario: potrditev, ko je vstopnica že rezervirana
  Given je vstopnica že rezervirana za drugega kupca
  When pritisnem "Potrdi" pri drugi zahtevi
  Then se prikaže sporočilo "Vstopnica je že rezervirana ali prodana."

Scenario: zavrnitev zahteve
  Given imam zahtevo v stanju "Čaka potrditve"
  When pritisnem "Zavrni"
  Then se prikaže sporočilo "Zahteva je zavrnjena." in zahteva dobi stanje "Zavrnjeno"

Scenario: preklic potrjene rezervacije
  Given imam potrjeno rezervacijo
  When pritisnem "Prekliči rezervacijo"
  Then se prikaže sporočilo "Rezervacija je preklicana." in vstopnica spet postane "Na voljo"
```

### US-11: Potrditev prejema

**Kot** kupec **želim** potrditi, da sem vstopnico prejel, **da** se nakup zaključi in lahko ocenim prodajalca.

**Prioriteta:** Must

```gherkin
Scenario: prejem potrjen
  Given imam potrjeno rezervacijo
  When v zavihku "Nakupi" pritisnem "Prejel sem vstopnico"
  Then se prikaže sporočilo "Nakup je zaključen. Zdaj lahko prodajalca oceniš." in vstopnica je "Prodano"

Scenario: prejem pred potrditvijo
  Given zahteva še čaka potrditve
  When gumb "Prejel sem vstopnico" ni na voljo
  Then kupec ne more potrditi prejema
```

### US-12: Kontakt po potrditvi

**Kot** kupec in prodajalec **želim** videti e-naslov druge strani po potrditvi, **da** se dogovorita za predajo.

**Prioriteta:** Must

```gherkin
Scenario: pred potrditvijo kontakt ni viden
  Given sem poslal zahtevo, ki čaka potrditve
  When pogledam podrobnosti vstopnice in zavihek "Nakupi"
  Then e-naslov prodajalca ni prikazan

Scenario: po potrditvi je kontakt viden
  Given prodajalec je potrdil mojo zahtevo
  When odprem podrobnosti vstopnice
  Then je prikazan "Kontakt prodajalca" z njegovim e-naslovom
  And prodajalec v zavihku "Prodaje" vidi e-naslov kupca
```

**Znana omejitev:** e-naslov je že v dokumentu vstopnice in v dokumentu uporabnika, zato ga lahko prebere vsak prijavljen uporabnik (NFR-05).

### US-13: Ocena prodajalca

**Kot** kupec **želim** oceniti prodajalca po zaključenem nakupu, **da** naslednji kupci vedo, s kom imajo opravka.

**Prioriteta:** Must

Ocena je obvezna z 1 do 5 zvezdicami. Komentar je neobvezen, do 300 znakov. Ena ocena za eno rezervacijo.

```gherkin
Scenario: uspešna ocena
  Given sem zaključil nakup pri prodajalcu
  When v zavihku "Nakupi" pritisnem "Oceni prodajalca", izberem 4 zvezdice, napišem komentar in pošljem
  Then se prikaže sporočilo "Hvala za oceno!" in na profilu prodajalca se posodobi povprečje

Scenario: druga ocena za isti nakup
  Given sem že ocenil ta nakup
  When poskusim oceniti še enkrat
  Then gumb "Oceni prodajalca" je nadomeščen z "Ocenjeno"

Scenario: ocena pred zaključitvijo
  Given nakup je potrjen, vendar prejem še ni potrjen
  When pogledam zavihek "Nakupi"
  Then gumb "Oceni prodajalca" ni prikazan
```

### US-14: Moji nakupi in prodaje

**Kot** uporabnik **želim** pregledati vse svoje nakupe in prodaje z njihovimi stanji, **da** vem, kaj je treba še narediti.

**Prioriteta:** Must

Zaslon ima dva zavihka: "Nakupi" in "Prodaje". Vsaka kartica prikaže naslov, ceno, stanje, ponudbo in kraj (če je vpisan), kontakt (po potrditvi) in gumbe glede na vlogo in stanje.

| Vloga | Stanje | Gumbi |
|---|---|---|
| kupec | čaka potrditve | Prekliči zahtevo |
| kupec | potrjeno | Prejel sem vstopnico, Prekliči |
| kupec | zaključeno | Oceni prodajalca (oziroma "Ocenjeno") |
| prodajalec | čaka potrditve | Potrdi, Zavrni |
| prodajalec | potrjeno | Prekliči rezervacijo |

```gherkin
Scenario: prazen zavihek
  Given nisem še poslal nobene zahteve
  When odprem zavihek "Nakupi"
  Then se prikaže sporočilo "Še nimaš nakupov."
```

### US-15: Moj profil

**Kot** uporabnik **želim** videti svoj profil z oceno, statistiko in odjavo, **da** pregledam svoje delovanje.

**Prioriteta:** Should

Profil prikaže vzdevek, povprečno oceno (npr. "★ 4.3 (3 ocene)" oziroma "Še ni ocen"), e-naslov, vlogo, statistiko (aktivne, prodane, nakupi), gumb za zavihka nakupov in prodaj ter seznam mojih vstopnic.

```gherkin
Scenario: prikaz profila z oceno
  Given sem prodajalec, ki ima tri ocene s povprečjem 4,3
  When odprem profil
  Then se ob vzdevku prikaže "★ 4.3 (3 ocene)"

Scenario: profil brez ocen
  Given še nisem prejel nobene ocene
  When odprem profil
  Then se prikaže "Še ni ocen"

Scenario: odjava
  Given sem prijavljen
  When na profilu pritisnem ikono za odjavo
  Then se odpre zaslon za prijavo
```

### US-16: Pogoji uporabe

**Kot** uporabnik **želim** prebrati pogoje uporabe pred registracijo, **da** vem, kaj se od mene pričakuje.

**Prioriteta:** Should

```gherkin
Scenario: odpiranje pogojev
  Given sem na zaslonu Registracija
  When pritisnem na povezavo "pogoji uporabe"
  Then se odpre zaslon "Pogoji uporabe" z devetimi točkami

Scenario: sprejem pogojev
  Given sem na zaslonu "Pogoji uporabe"
  When pritisnem "Sprejmem pogoje"
  Then se vrnem na registracijo in potrditveno polje je obkljukano
```

### US-17: Odstranitev objave s strani administratorja

**Kot** administrator **želim** odstraniti neprimerno objavo, **da** zaščitim uporabnike.

**Prioriteta:** Should

```gherkin
Scenario: administrator izbriše tujo vstopnico
  Given sem prijavljen kot administrator in odprem vstopnico, ki jo je objavil drug uporabnik
  When pritisnem "Izbriši" in potrdim
  Then vstopnica izgine s seznama

Scenario: navaden uporabnik ne more brisati tuje vstopnice
  Given nisem administrator
  When odprem vstopnico drugega uporabnika
  Then gumb "Izbriši" ni prikazan
```

**Znana omejitev:** administrator nima pregleda uporabnikov v aplikaciji.

### Won't (zavestno izpuščeno)

- **Filtriranje po ceni, datumu, lokaciji in vrsti dogodka:** filtrirni gumb je bil odstranjen. Ostane iskanje po nazivu in lokaciji, ki za osnovni tok zadostuje.
- **Kategorije dogodkov:** objava nima polja za kategorijo, ker bi za smiselno uporabo potrebovali usklajen seznam.
- **Obvestila:** zahtevajo strežniške funkcije (Cloud Functions), ki zahtevajo načrt Blaze.
- **Klepet:** zahteva ločeno zbirko sporočil in pravila zanjo.
- **Plačilo v aplikaciji in zadržanje denarja:** zahteva plačilnega ponudnika in strežniške funkcije.
- **Zasebno dokazilo o nakupu:** zahteva ločeno zasebno shrambo. Fotografija je trenutno javna.
- **Ocena kupca s strani prodajalca:** pravila in uporabniški vmesnik nista izvedena.
- **Pregled uporabnikov za administratorja:** uporabniškega vmesnika ni.

---

## 3. Nefunkcionalne zahteve

Vse zahteve so merljive. Pri zmogljivosti so navedeni napravo in pogoji merjenja. Vrednosti so cilji, način merjenja je opisan v stolpcu Kako preverimo.

| Oznaka | Kategorija | Zahteva | Kako preverimo |
|---|---|---|---|
| NFR-01 | Zmogljivost | Domača stran s 50 vstopnicami (brez fotografij) se od odprtja aplikacije do prikaza seznama prikaže v manj kot 2 s na Android napravi. | Štoparica pri hladnem zagonu, tri ponovitve, povprečje. |
| NFR-02 | Zmogljivost | Iskanje po seznamu 50 vstopnic prikaže rezultat v manj kot 0,3 s po vnosu znaka. | Ročno na isti napravi. |
| NFR-03 | Varnost (MASVS-NETWORK) | Vsa komunikacija s storitvami Firebase poteka prek HTTPS. V kodi ni naslovov s protokolom `http://`. | `grep -rn "http://" lib/` ne najde nobenega naslova. |
| NFR-04 | Varnost (MASVS-AUTH) | Vstopnice, zahteve in ocene lahko ustvari samo prijavljen uporabnik s potrjenim e-naslovom. Preverjanje poteka v pravilih Firestore na strežniku, ne samo v aplikaciji. | Firebase konzola → Firestore → Rules → Rules playground: zapis z računom brez potrjenega e-naslova mora biti zavrnjen. |
| NFR-05 | Zasebnost (MASVS-PRIVACY) | E-naslov kupca in prodajalca je viden samo drugi strani po potrditvi nakupa. | **Ni izpolnjeno.** E-naslov prodajalca je v dokumentu vstopnice (`ownerEmail`) in v dokumentu uporabnika (`email`), zato ga lahko prebere vsak prijavljen uporabnik. Načrtovano: kontakt se shrani samo v rezervaciji. |
| NFR-06 | Varnost (MASVS-STORAGE) | Aplikacija ne shranjuje gesel ali žetonov v shrambo naprave. Sejo hrani Firebase Authentication. | `grep -rn "SharedPreferences" lib/` ne najde nobenega zadetka. |
| NFR-07 | Zanesljivost | Brez povezave aplikacija prikaže zadnje prebrane vstopnice iz predpomnilnika Firestore. Zapisi (objava, zahteva, potrditev) čakajo v čakalni vrsti in se pošljejo ob povezavi. | Vklopi letalski način, odpri domačo stran, objavi vstopnico, izklopi letalski način in preveri, da se zapis pošlje. **Znana omejitev:** aplikacija uporabnika ne obvešča o čakajočih zapisih. |
| NFR-08 | Dostopnost | Gumbi na zaslonih Prijava, Registracija, Objava vstopnice in Podrobnosti so visoki vsaj 48 dp. Gumbi v zavihku "Moji nakupi in prodaje" imajo privzeto višino in te zahteve ne izpolnjujejo. | Pregled na napravi in Accessibility Scanner (Android). |
| NFR-09 | Združljivost | Aplikacija deluje na Android napravah, ki jih podpirata Flutter in Firebase SDK. Najnižja podprta različica je določena z minSdk v android/app/build.gradle. | Namestitev APK na napravo z najnižjo podprto različico. |
| NFR-10 | Omejitve podatkov | Fotografija po stiskanju ima največ 900 000 znakov zapisa (približno 650 KB), dokument vstopnice pa ostane pod 1 MiB. Največja stranica fotografije je 1080 px. | Izberi veliko fotografijo. Aplikacija mora prikazati "Slika je prevelika …" ali objavo uspešno shraniti. |

### 3.1 Osebni podatki in dovoljenja

| Podatek ali dovoljenje | Zakaj ga potrebujemo | Kdaj ga zbiramo | Kje je shranjen |
|---|---|---|---|
| E-naslov | prijava, potrditev, ponastavitev gesla, kontakt po potrditvi | ob registraciji ali prijavi z Googlom | Firebase Authentication in dokument `users` |
| Vzdevek | prikaz na profilu in v zahtevah | ob registraciji (pri Googlu ime iz računa) | `users.name` |
| Fotografija vstopnice | prikaz vstopnice | ob objavi, če jo uporabnik izbere | `events.imageUrl`, javno vidna |
| Kraj srečanja, sporočilo, ponujena cena | dogovor med kupcem in prodajalcem | ob zahtevi za nakup | `reservations`, vidno kupcu in prodajalcu |
| Ocena in komentar | ocenjevanje prodajalcev | po zaključenem nakupu | `ratings`, javno vidna |

Aplikacija ne zahteva nobenega nevarnega (runtime) dovoljenja. Izbira fotografije uporablja sistemski izbirnik, zato ne potrebuje dostopa do galerije. Potrebuje samo normalno dovoljenje za internet.

---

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

#### Prijava
![Prijava](img/prijava.png)

Uporabnik vpiše e-pošto in geslo, lahko ponastavi geslo ali se prijavi z Googlom. **Pokriva:** US-02, US-03

#### Registracija
![Registracija](img/registracija.png)

Uporabnik vpiše vzdevek, e-pošto, geslo in njegovo ponovitev, potrdi pogoje uporabe in ustvari račun. **Pokriva:** US-01, US-16

#### Potrdi e-naslov
![Potrdi e-naslov](img/potrditev.png)

Uporabnik potrdi e-naslov s povezavo, lahko pošlje povezavo ponovno ali se odjavi. **Pokriva:** US-04

#### Pogoji uporabe
![Pogoji uporabe](img/pogoji.png)

Devet točk pogojev. Gumb "Sprejmem pogoje" vrne uporabnika na registracijo. **Pokriva:** US-16

#### Domača stran
![Domača stran](img/domaca.png)

Seznam vstopnic po datumu, iskalna vrstica in kartice z datumom, naslovom, lokacijo, ceno in stanjem. Dolg pritisk na kartico pokaže možnosti Uredi in Izbriši, če je vstopnica moja ali če sem administrator. **Pokriva:** US-05, US-07, US-17

#### Podrobnosti vstopnice
![Podrobnosti](img/podrobnosti.png)

Fotografija, podatki, prodajalec in njegova ocena, tri koraki nakupa ter gumb, ki je odvisen od stanja. **Pokriva:** US-08, US-09, US-12

#### Nov dogodek
![Nov dogodek](img/objava.png)

Obrazec za objavo ali urejanje vstopnice. **Pokriva:** US-06, US-07

#### Moji nakupi in prodaje
![Zavihek Nakupi](img/nakupi.png)

![Zavihek Prodaje](img/prodaje.png)

Dva zavihka s karticami zahtev in njihovimi gumbi. **Pokriva:** US-10, US-11, US-13, US-14

#### Moj profil
![Profil](img/profil.png)

Vzdevek, povprečna ocena, statistika, seznam mojih vstopnic in odjava. **Pokriva:** US-15

---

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

Aplikacija nima lastnega strežnika. Podatke hrani Firebase, poslovna pravila, ki zahtevajo zaupanje (vloge, dovoljena prehajanja stanj), pa izvajajo pravila Firestore.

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

Vsebniki:

- **Flutter aplikacija (Android):** zasloni, storitve in modeli. Glavni izdelek oddaje.
- **Firebase Authentication:** prijava z e-pošto, potrditev, ponastavitev gesla in prijava z Googlom.
- **Cloud Firestore:** zbirke `users`, `events`, `reservations` in `ratings` ter pravila v datoteki `firestore.rules`.
- **Predpomnilnik Firestore na napravi:** omogoča branje brez povezave.
- **Spletna različica (Firebase Hosting):** isti kod, zgrajen za brskalnik. Uporablja se samo za testiranje in ni del oddaje.

### 5.3 Plasti aplikacije

```mermaid
flowchart TB
    UI["Zasloni in gradniki (screens, widgets)"] --> SVC["Storitve (services)"]
    UI --> MOD["Modeli (models)"]
    SVC --> MOD
    SVC --> SDK["Firebase SDK (Auth, Firestore)"]
```

- **Zasloni in gradniki** (`screens/`, `widgets/`): prikazujejo podatke in sprejemajo vnos. Stanje zaslona upravljajo `StatefulWidget` in `StreamBuilder`, ki poslušata Firestore v živo. Ločenega ViewModela ni.
- **Storitve** (`services/`): `AuthService`, `EventService`, `ReservationService` in `StorageService`. Storitve zavijajo klice Firebase. Poslovne napake (npr. "Vstopnica ni več na voljo.") so v slovenščini, tehnične napake Firebase pa se prikažejo kot "Napaka: …".
- **Modeli** (`models/`): `EventItem`, `Reservation` in `AppUser`. Pretvarjajo dokumente Firestore v objekte in obratno.
- **Knjižnice:** `firebase_core`, `firebase_auth`, `cloud_firestore`, `google_sign_in`, `image_picker`, `google_fonts`, `flutter_svg`.

---

## 6. Podatkovni model

Podatki so v Cloud Firestore. Aplikacija poleg predpomnilnika Firestore in seje Firebase Authentication nič ne shranjuje na napravo.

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

### users

ID dokumenta je UID iz Firebase Authentication.

| Atribut | Tip | Obvezen | Opis |
|---|---|---|---|
| email | string | da | e-naslov prijave |
| name | string | da | vzdevek (pri Googlu ime iz računa) |
| role | string | da | `user` ali `admin`. Spremeni jo lahko samo administrator v konzoli |

Polji `ratingSum` in `ratingCount` v modelu `AppUser` obstajata, vendar jih aplikacija ne uporablja. Ocene se računajo iz zbirke `ratings`.

### events

| Atribut | Tip | Obvezen | Opis |
|---|---|---|---|
| ownerId | string | da | UID prodajalca |
| ownerEmail | string | da | e-naslov prodajalca (znana omejitev, NFR-05) |
| day | string | da | `"1"` do `"31"` |
| month | string | da | `"1"` do `"12"`. Stari zapisi so lahko besedilo, npr. `"jun"` |
| year | string | da | `"2000"` do `"2100"` |
| time | string | da | `"HH:mm"`, npr. `"19:00"` |
| title | string | da | naziv dogodka |
| venue | string | da | lokacija |
| price | number | da | cena v evrih, celo število, najmanj 0 |
| status | string | da | `available`, `reserved` ali `sold` |
| reservedBy | string | da | UID kupca s potrjeno rezervacijo, sicer `""` |
| imageUrl | string | ne | fotografija kot `data:image/jpeg;base64,…`, največ 900 000 znakov; `""`, če je ni |
| createdAt | timestamp | da | čas objave |

Stari dokumenti brez polja `status` morajo imeti polje dodano ročno: `available`, pri prodanih `sold`. Aplikacija brez `status` prebere polje `sold` kot bool.

### reservations

| Atribut | Tip | Obvezen | Opis |
|---|---|---|---|
| eventId | string | da | ID vstopnice |
| eventTitle | string | da | naziv ob zahtevi (kopija za prikaz) |
| sellerId | string | da | UID prodajalca |
| sellerEmail | string | da | e-naslov prodajalca |
| buyerId | string | da | UID kupca |
| buyerEmail | string | da | e-naslov kupca |
| price | number | da | cena vstopnice ob zahtevi |
| offerPrice | number | da | ponujena cena kupca |
| meetingPlace | string | da | kraj srečanja, največ 120 znakov |
| message | string | ne | sporočilo prodajalcu, največ 300 znakov |
| status | string | da | `requested`, `confirmed`, `rejected`, `cancelled` ali `completed` |
| createdAt | timestamp | da | čas zahteve |
| updatedAt | timestamp | da | čas zadnje spremembe stanja |

### ratings

ID dokumenta je ID rezervacije, zato je ena rezervacija lahko ocenjena samo enkrat.

| Atribut | Tip | Obvezen | Opis |
|---|---|---|---|
| reservationId | string | da | ID rezervacije (enak kot ID dokumenta) |
| sellerId | string | da | UID ocenjenega prodajalca |
| buyerId | string | da | UID kupca, ki oceni |
| eventTitle | string | da | naziv vstopnice |
| stars | number | da | celo število od 1 do 5 |
| comment | string | ne | komentar, največ 300 znakov |
| createdAt | timestamp | da | čas ocene |

Potrebnih sestavljenih indeksov ni, ker vse poizvedbe uporabljajo enakosti na enem ali dveh poljih.

---

## 7. Zunanji vmesniki

### 7.1 Firebase Authentication

| | |
|---|---|
| **Namen** | Registracija in prijava z e-pošto in geslom, potrditev e-naslova, ponastavitev gesla. |
| **Dokumentacija** | https://firebase.google.com/docs/auth |
| **Avtentikacija** | Samodejno v Firebase SDK-ju (ID žeton uporabnika). Aplikacija ne uporablja API ključev za zapisovanje. |
| **Omejitve** | Firebase omeji pogoste zahteve (`too-many-requests`). Ponastavitev in potrditev e-pošte sta omejeni po številu pošiljanj. |

Klic prijave v aplikaciji:

```dart
await FirebaseAuth.instance.signInWithEmailAndPassword(
  email: email,
  password: geslo,
);
```

**Napake** (koda → sporočilo v aplikaciji):

| Koda napake | Sporočilo |
|---|---|
| `invalid-email` | Neveljaven e-naslov. |
| `invalid-credential`, `wrong-password`, `user-not-found` | Napačen e-naslov ali geslo. |
| `email-already-in-use` | Ta e-naslov je že registriran. |
| `weak-password` | Geslo mora imeti vsaj 6 znakov. |
| `too-many-requests` | Preveč poskusov. Počakaj nekaj minut. |
| `network-request-failed` | Ni povezave z internetom. |
| `popup-closed-by-user`, `cancelled-popup-request` | Prijava z Googlom je bila prekinjena. |
| `operation-not-allowed` | Ta način prijave ni vklopljen v Firebase konzoli. |
| druge | Prišlo je do napake. Poskusi znova. |

### 7.2 Cloud Firestore

| | |
|---|---|
| **Namen** | Branje in pisanje zbirk `events`, `reservations`, `ratings` in `users`. |
| **Dokumentacija** | https://firebase.google.com/docs/firestore |
| **Avtentikacija** | Enako kot pri Firebase Authentication. Pravila v `firestore.rules` preverijo prijavo, potrjen e-naslov, lastništvo in dovoljena prehajanja stanj. |
| **Omejitve** | Največ 1 MiB na dokument. Brez povezave zapisi čakajo v čakalni vrsti. |

Primer dokumenta v zbirki `events`:

```json
{
  "ownerId": "Xk3pQ9zLr2",
  "ownerEmail": "marko@primer.si",
  "day": "12",
  "month": "6",
  "year": "2027",
  "time": "19:00",
  "title": "Festival Ljubljana",
  "venue": "Križanke, Ljubljana",
  "price": 35,
  "status": "available",
  "reservedBy": "",
  "imageUrl": "data:image/jpeg;base64,/9j/4AAQSkZJRgABAQ",
  "createdAt": "2026-12-15T10:00:00Z"
}
```

**Napake:** če pravila zavrnejo zapis (`permission-denied`), aplikacija prikaže `Napaka: tehnični opis`. Napake brez povezave ne prikažejo sporočila, zapis pa čaka v čakalni vrsti.

### 7.3 Google Sign-In

| | |
|---|---|
| **Namen** | Prijava z Google računom. |
| **Dokumentacija** | https://pub.dev/packages/google_sign_in |
| **Avtentikacija** | Na Androidu SHA-1 prstni odtis aplikacije v Firebase konzoli. Na spletu okno Googla. |
| **Omejitve** | Prijava deluje samo z aplikacijo, katere SHA-1 je dodan v Firebase. |

### API-ji naprave

| API | Dovoljenje | Za kaj |
|---|---|---|
| Galerija (`image_picker`) | ni potrebno (sistemski izbirnik) | izbira fotografije vstopnice |
| Internet | normalno dovoljenje (`INTERNET`) | komunikacija s Firebase |

Če uporabnik izbiro fotografije prekliče, se ne zgodi nič.

---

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

Zahteva za nakup (`reservations.status`):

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

Vstopnica (`events.status`):

```mermaid
stateDiagram-v2
    [*] --> available : objava
    available --> reserved : prodajalec potrdi zahtevo
    reserved --> available : preklic potrjene rezervacije
    reserved --> sold : kupec potrdi prejem
    sold --> [*]
```

Vstopnica se prestavi v stanje `reserved` samo ob potrditvi in v stanje `sold` samo ob prejemu. Stanja ni mogoče spremeniti ročno z urejanjem.

### 8.5 Algoritem: prikaz povprečne ocene prodajalca

- **Vhod:** vse ocene prodajalca, to je dokumenti v zbirki `ratings` z njegovim `sellerId`. Vsaka ima celo število `stars` od 1 do 5.
- **Izhod:** število ocen `count` (celo število) in povprečje `average` (decimalno število), prikazano z eno decimalko.
- **Pravilo:** `average = vsota(stars) / count`. Če je `count = 0`, prikaže "Še ni ocen". Sicer prikaže `★ average (count oziroma beseda)`.
- **Oblika besede "ocena":** število, ki se konča na 1 (razen 11), je "ocena"; na 2 (razen 12) "oceni"; na 3 ali 4 (razen 13 in 14) "ocene"; vse ostalo "ocen". Primeri: 1 ocena, 2 oceni, 3 ocene, 5 ocen, 12 ocen, 21 ocena.
- **Robni primeri:** brez ocen prikaže "Še ni ocen". Dokument ocene brez `stars` se ne šteje. Ena ocena 5 prikaže "★ 5.0 (1 ocena)".
- **Primer:** ocene 5, 4 in 4 imajo vsoto 13 in `count` 3. Povprečje je 4,333…, zato prikaz je "★ 4.3 (3 ocene)".

### 8.6 Algoritem: veljavnost datuma dogodka

- **Vhod:** dan (niz), mesec (1 do 12), leto (niz) in današnji datum.
- **Izhod:** veljaven datum ali napaka "Datum ne obstaja" oziroma "Datum dogodka je v preteklosti".
- **Pravilo:** datum je veljaven, če se po pretvorbi v datum dan, mesec in leto ujemajo z vnešenimi vrednostmi. Ne sme biti pred današnjim dnem.
- **Robni primeri:** 31. 2. je neveljaven. 29. 2. 2028 je veljaven. Današnji dan je veljaven, včerajšnji ni.
- **Primer:** vnos 31. 2. 2027 vrne "Datum ne obstaja. Preveri dan, mesec in leto."

---

## 9. Sledljivost

| Zgodba | Prioriteta | Zasloni | Preverjanje | Stanje |
|---|---|---|---|---|
| US-01 Registracija | Must | Registracija | ročni test, scenariji 1 do 3 | narejeno |
| US-02 Prijava | Must | Prijava | ročni test, scenariji 1 do 3 | narejeno |
| US-03 Prijava z Googlom | Should | Prijava | ročni test na napravi | narejeno |
| US-04 Potrditev e-naslova | Must | Potrdi e-naslov | ročni test, scenariji 1 do 3 | narejeno |
| US-05 Pregled in iskanje | Must | Domača stran | ročni test, scenariji 1 do 3 | narejeno |
| US-06 Objava vstopnice | Must | Nov dogodek | ročni test, scenariji 1 do 6 | narejeno |
| US-07 Urejanje in brisanje | Must | Nov dogodek, Podrobnosti | ročni test, scenariji 1 do 3 | narejeno |
| US-08 Podrobnosti | Must | Podrobnosti | ročni test, scenariji 1 do 2 | narejeno |
| US-09 Zahteva za nakup | Must | Podrobnosti | ročni test, scenariji 1 do 5 | narejeno |
| US-10 Potrditev, zavrnitev, preklic | Must | Moji nakupi in prodaje | ročni test, scenariji 1 do 4 | narejeno |
| US-11 Potrditev prejema | Must | Moji nakupi in prodaje | ročni test, scenariji 1 do 2 | narejeno |
| US-12 Kontakt po potrditvi | Must | Podrobnosti, Moji nakupi in prodaje | ročni test, scenariji 1 do 2 | delno (NFR-05) |
| US-13 Ocena prodajalca | Must | Moji nakupi in prodaje, Profil | ročni test, scenariji 1 do 3 | narejeno |
| US-14 Moji nakupi in prodaje | Must | Moji nakupi in prodaje | ročni test, scenarij 1 | narejeno |
| US-15 Moj profil | Should | Profil | ročni test, scenariji 1 do 3 | narejeno |
| US-16 Pogoji uporabe | Should | Registracija, Pogoji uporabe | ročni test, scenariji 1 do 2 | narejeno |
| US-17 Odstranitev objave s strani administratorja | Should | Domača stran, Podrobnosti | ročni test z računom administratorja | delno (ni pregleda uporabnikov) |

Zgodba je narejena, ko so njeni scenariji ročno preverjeni na Android napravi.

---

## 10. Zgodovina sprememb

| Različica | Datum | Spremembe |
|---|---|---|
| 0.1 | 15. 12. 2026 | Prva različica specifikacije |
