# OLA 5 – Opgave 1: Tælling af personer med en ultralydssensor

En HC-SR04-sensor på en NodeMCU måler afstanden ned i en gang. Når afstanden falder under en grænse, går der en person forbi.

## Filer
- `opgave1.1.R` – indlæser de tre kontrollerede forsøg, tester grænse og støjregel (grid search) og laver plots.
- `api.R` – plumber-API på AWS-serveren, der modtager målinger og gemmer dem i MySQL.
- `send_til_api.R` – sender målingerne fra CSV-filerne til API'et, ligesom boardet ville gøre. Er kørt én gang – kør ikke igen.
- `algoritme_fra_db.R` – henter målingerne fra MySQL og kører algoritmen på dem.
- `datasets/` – rådata fra de tre forsøg (30. november 2026).
- `plot_*.png` – figurerne i rapporten.

## Rækkefølge
1. `opgave1.1.R`
2. `api.R` (kører på serveren)
3. `send_til_api.R`
4. `algoritme_fra_db.R`

## Resultat
Med grænse 80 cm og støjregel 1 sekund tæller algoritmen 10, 9 og 10 personer, hvor der faktisk gik 10 forbi i hvert forsøg.

## Adgangskoder
Adgangskoder ligger i `.Renviron` og er ikke med i repoet.
