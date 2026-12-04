# OLA 5 – Dataanalyse

Repoet indeholder koden til alle tre opgaver, med en mappe pr. opgave:

- `opgave1/` – IoT-sensor, API og database på AWS
- `opgave2/` – webscraping af Bilbasen på AWS
- `opgave3/` – spørgeskema og CLM
- `datasets/` – data til opgave 1 og 3

Åbn `OLA 5.Rproj`, så arbejdsmappen er hovedmappen, og stierne til `datasets/` virker.

Adgangskoder og serverens IP-adresse ligger i `.Renviron` (`LOCALPW`, `AWSPW` og `AWS_HOST` til opgave 1 og `MYSQL_PW` til opgave 2) og er ikke med i repoet.

### R-pakker
```r
install.packages(c("tidyverse", "DBI", "RMariaDB", "RMySQL", "chromote",
                   "rvest", "httr", "plumber", "ordinal"))
```

---

## Opgave 1 – Tælling af personer med en ultralydssensor

En HC-SR04-sensor på en NodeMCU måler afstanden på tværs af en gang. Når afstanden falder under en grænse, går der en person forbi.

### R-kode
Kør filerne i denne rækkefølge:
1. `opgave1.R` – indlæser de tre kontrollerede forsøg fra `datasets/`, tester grænse og støjregel (grid search) og laver plots.
2. `api.R` – plumber-API på AWS-serveren, der modtager målinger og gemmer dem i MySQL. Kører på serveren.
3. `send_til_api.R` – sender målingerne fra CSV-filerne til API'et, ligesom boardet ville gøre. Er kørt én gang – kør ikke igen.
4. `algoritme_fra_db.R` – henter målingerne fra MySQL og kører algoritmen på dem.

`plot_*.png` er figurerne i rapporten.

### Arduino-kode
- `distance_logger.ino` – måler afstanden hvert 0,2 sekund, gemmer målingerne som CSV på boardet og lader os downloade filen. Det er den, vi brugte til de tre forsøg.
- `sensor_to_api.ino` – sender hver måling direkte til API'et på AWS med en GET-request. Den direkte forbindelse fra boardet til API'et blev ikke testet, fordi vi ikke længere havde adgang til boardet. I stedet sendte vi de indsamlede CSV-data til API'et med `send_til_api.R`.

### Server og database
- `server_opsaetning.md` – trin for trin-guide til, hvordan serveren blev sat op.
- `schema.sql` – opretter databasen `iot` og tabellen `measurements`.

### Resultat
Med grænse 80 cm og støjregel 1 sekund tæller algoritmen 10, 9 og 10 personer, hvor der faktisk gik 10 forbi i hvert forsøg.

---

## Opgave 2 – Webscraping af Bilbasen på AWS

Scriptet scraper to søgninger på Bilbasen (VW ID.5 og ID.7) hver dag via cron og gemmer resultatet i MySQL. Det blev kørt på serveren fra Nabiras eget repository og er samlet her bagefter.

- `scrape_bilbasen.R` – scraper søgningerne, gemmer bilerne i MySQL og finder nye biler, solgte biler og prisændringer.
- `skema.sql` – opretter databasen `bilbasen_ola5_opgave2` med tabellerne `bil`, `observation` og `koersel`.
- `dokumentation_selects.sql` – de SQL-forespørgsler, vi brugte til at kontrollere kørslerne.
- `logfil_ola5_opgave2.txt` – logfilen (`scrape_log.txt` på serveren) efter kørsel 1 og 2.
- `EER Diagram.png` – diagram over databasen.

---

## Opgave 3 – Spørgeskema og CLM

Kør filerne fra hovedmappen i denne rækkefølge:
```r
source("opgave3/opgave3_1.R")
source("opgave3/opgave3_2.R")
source("opgave3/opgave3_3.R")
```

1. `opgave3_1.R` – indlæser data fra `datasets/` og viser fordelingen af svarene på spørgsmålet om lån.
2. `opgave3_2.R` – klargør data, undersøger de forklarende variable og estimerer CLM-modellerne.
3. `opgave3_3.R` – viser medianbalancen for dårlige, neutrale og gode svar.

`plot_opgave3_*.png` er figurerne i rapporten.
