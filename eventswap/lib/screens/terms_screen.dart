import 'package:flutter/material.dart';
import '../theme.dart';

class _Section {
  const _Section(this.title, this.body);
  final String title;
  final String body;
}

const _sections = <_Section>[
  _Section(
    '1. Uvod',
    'EventSwap je aplikacija, kjer uporabniki med seboj prodajajo in kupujejo vstopnice za dogodke. '
        'EventSwap ni organizator dogodkov in ni prodajalec vstopnic.',
  ),
  _Section(
    '2. Račun',
    'Za uporabo potrebuješ veljaven e-naslov in resnične podatke. '
        'Odgovoren si za varnost svojega računa in za vse dejavnosti, ki potekajo prek njega.',
  ),
  _Section(
    '3. Objava vstopnic',
    'Objaviš lahko samo vstopnice, ki si jih zakonito pridobil in jih smeš preprodati. '
        'Pred objavo preveri pogoje organizatorja, ker nekateri dogodki preprodajo prepovedujejo ali zahtevajo ime imetnika. '
        'Lažne, podvojene in ukradene vstopnice so prepovedane. Na sliki zakrij črtno kodo ali QR kodo.',
  ),
  _Section(
    '4. Cena in nakup',
    'Prodajalec določi ceno, kupec lahko ponudi drugo ceno. Nakup je potrjen, ko ga prodajalec potrdi v aplikaciji. '
        'Plačilo se dogovorita neposredno med seboj. EventSwap denarja ne hrani.',
  ),
  _Section(
    '5. Ocene',
    'Ocene morajo temeljiti na resnični izkušnji in biti poštene. Žaljive ali lažne ocene lahko odstranimo.',
  ),
  _Section(
    '6. Prepovedano vedenje',
    'Prepovedani so žaljenje drugih, goljufije, lažni profili in vsebina, ki krši zakone. '
        'Administrator lahko odstrani objave in račune, ki kršijo te pogoje.',
  ),
  _Section(
    '7. Osebni podatki',
    'Shranjujemo e-naslov, vzdevek, profilno sliko ter podatke o objavah, zahtevah in nakupih, '
        'da lahko aplikacijo zagotavljamo. Podatke o kontaktu uporabljamo za dogovor o nakupu.',
  ),
  _Section(
    '8. Spremembe pogojev',
    'Pogoje lahko posodobimo. O pomembnejših spremembah bomo uporabnike obvestili v aplikaciji.',
  ),
  _Section(
    '9. Kontakt',
    'Za vprašanja nam piši na marksincek05@gmail.com.',
  ),
];

/// Pogoji uporabe. Prikažejo se iz registracije; "Sprejmem" vrne true.
class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.bg,
        appBar: AppBar(
          backgroundColor: AppColors.bg,
          elevation: 0,
          foregroundColor: AppColors.ink,
          title: Text('Pogoji uporabe', style: manrope(size: 18, weight: FontWeight.w800)),
        ),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                  children: [
                    for (final s in _sections) ...[
                      Text(s.title, style: manrope(size: 16, weight: FontWeight.w800)),
                      const SizedBox(height: 6),
                      Text(s.body, style: manrope(size: 14, color: AppColors.soft)),
                      const SizedBox(height: 18),
                    ],
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.stub,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(52),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text('Sprejmem pogoje',
                      style: manrope(size: 16, weight: FontWeight.w700, color: Colors.white)),
                ),
              ),
            ],
          ),
        ),
      );
}
