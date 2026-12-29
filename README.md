# Titanium Loft — gedeeld online duivenbeheer

Deze versie is voorbereid op GitHub Pages + Supabase. Ze bevat:
- Login en aparte accounts voor jou en je broer
- Gedeelde loft via één uitnodigingscode
- Online duivenbestand met foto's en ouder-ringnummers
- Visuele stamboom tot vier generaties (op basis van exact overeenkomende ringnummers)
- Foto/upload van stamboomkaarten en OCR-tekstherkenning
- Controleformulier vóór gegevens in de online duif/stamboom worden opgeslagen
- Kweekkoppels en kweekresultaten
- Wedstrijd- en OLR-resultaten
- Eenvoudig overzicht van geregistreerde prestaties
- Familieanalyse: ouders, grootouders, broers/zussen en nakomelingen
- Prestaties per familielid op basis van gekoppelde wedstrijd- en kweekgegevens
- JSON-back-up

## 1. Maak de online database
1. Ga naar https://supabase.com en maak een gratis project aan.
2. Open **SQL Editor → New query**.
3. Kopieer de volledige inhoud van `supabase-setup.sql`, plak die in de editor en klik **Run**.
4. Ga naar **Project Settings → API** en kopieer de **Project URL** en de **anon/public key**.
5. Open `index.html` en vervang bovenaan in het script:
   - `VUL_HIER_JULLIE_SUPABASE_PROJECT_URL_IN`
   - `VUL_HIER_JULLIE_SUPABASE_ANON_KEY_IN`
   door de waarden uit Supabase. Gebruik nooit de `service_role` key in de website.

## 2. Publiceer via GitHub Pages
1. Maak op https://github.com een repository `titanium-loft`.
2. Upload `index.html` naar de hoofdmap.
3. Upload `supabase-setup.sql` en deze README ook, zodat je de setup bijhoudt.
4. Open **Settings → Pages**.
5. Kies **Deploy from a branch**, branch `main`, folder `/(root)`, en klik **Save**.
6. Open de getoonde GitHub Pages URL.

## 3. Maak accounts en deel de loft
1. Open de website en maak je eigen account aan.
2. Log in en ga naar **Instellingen**.
3. Kies een moeilijk te raden loftcode en koppel de loft.
4. Je broer maakt een eigen account aan op dezelfde website en vult exact dezelfde loftcode in.
5. Beide accounts zien de duiven en resultaten van dezelfde loft. Gebruik elk je eigen wachtwoord.

## 4. Stamboomkaart scannen — belangrijke nauwkeurigheid
De scan gebruikt OCR (Tesseract) om tekst uit de foto te halen. OCR is geen betrouwbare automatische stamboominterpretatie: het kan 1/I, 0/O, ringnummers, kolommen en ouderrelaties verkeerd lezen. Daarom:
- De website vult herkende tekst en mogelijke ringnummers als voorstel in.
- De website raadt niet blind welke tekst vader, moeder of grootouder is.
- Controleer de originele kaart en verbeter elk veld.
- Pas na jouw bevestiging worden de duifgegevens opgeslagen.
- Ouders worden in de digitale stamboom gekoppeld op basis van exact hetzelfde ringnummer. Voeg die ouderduiven dus ook toe aan het duivenbestand.
- Het origineel van de kaart kan als afbeelding worden opgeslagen in de beveiligde Supabase Storage bucket.

Voor een volgende, productieklare stap is een gespecialiseerde document-AI nodig die verschillende lay-outs van stamboomkaarten herkent, met bronvakken en betrouwbaarheidspercentages. Ook dan moet een gebruiker de relaties bevestigen vóór definitieve opslag.

## Beveiliging en beperkingen
- De anon/public Supabase key hoort in de browser; de databasebeveiliging gebeurt via Row Level Security. Deel nooit de service-role key.
- Deze starter laat ingelogde gebruikers een loftcode invoeren. Gebruik een unieke, niet-openbare code en deel die alleen met je broer.
- Stel in Supabase Authentication eventueel e-mailbevestiging in.
- De huidige OCR draait in de browser. De foto wordt pas naar de opslag gestuurd wanneer je op **Gecontroleerde gegevens opslaan** klikt.
- De website is een starter: test met enkele fictieve records en controleer databasebeveiliging vóór gebruik met jullie volledige administratie.
