# OLA 5 – Opgave 1: Tælling af personer med en ultralydssensor

En HC-SR04-sensor på en NodeMCU måler afstanden ned i en gang. Når afstanden falder under en grænse, går der en person forbi.

## Filer
- `opgave1.R` – indlæser de tre kontrollerede forsøg, tester grænse og støjregel (grid search) og laver plots.
- `api.R` – plumber-API på AWS-serveren, der modtager målinger og gemmer dem i MySQL.
- `send_til_api.R` – sender målingerne fra CSV-filerne til API'et, ligesom boardet ville gøre. Er kørt én gang – kør ikke igen.
- `algoritme_fra_db.R` – henter målingerne fra MySQL og kører algoritmen på dem.
- `datasets/` – rådata fra de tre forsøg (30. november 2026).
- `plot_*.png` – figurerne i rapporten.

## Rækkefølge
1. `opgave1.R`
2. `api.R` (kører på serveren)
3. `send_til_api.R`
4. `algoritme_fra_db.R`

## Resultat
Med grænse 80 cm og støjregel 1 sekund tæller algoritmen 10, 9 og 10 personer, hvor der faktisk gik 10 forbi i hvert forsøg.

## Adgangskoder
Adgangskoder ligger i `.Renviron` og er ikke med i repoet.

## Arduino-kode
- `distance_logger.ino` – måler afstanden hvert 0,2 sekund, gemmer målingerne som CSV på boardet og lader os downloade filen. Det er den, vi brugte til de tre forsøg.
- `sensor_to_api.ino` – sender hver måling direkte til API'et på AWS med en GET-request. Den direkte forbindelse fra boardet til API'et blev ikke testet, fordi vi ikke længere havde adgang til boardet. I stedet sendte vi de indsamlede CSV-data til API'et med `send_til_api.R`.

## Server og database
- `server_opsaetning.md` – trin for trin-guide til, hvordan serveren blev sat op.
- `schema.sql` – opretter databasen `iot` og tabellen `measurements`.


## Opgave 3 – Spørgeskema og CLM
Kør filerne i denne rækkefølge:
1. `opgave3_1.R` – indlæser data og viser fordelingen af svarene på spørgsmålet om lån.
2. `opgave3_2.R` – klargør data, undersøger de forklarende variable og estimerer CLM-modellerne.
3. `opgave3_3.R` – viser medianbalancen for dårlige, neutrale og gode svar.


