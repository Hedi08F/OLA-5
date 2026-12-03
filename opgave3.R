library(dplyr)
library(ggplot2)
library(tidyr)
library(ordinal)   # install.packages("ordinal") første gang

# OPGAVE 3 - Spørgeskema og Cumulative Link Models

# Indlæsning af data


# Datafilen: regnskaber_industri_transport_byg_5_25000_ansatte_anonym.csv
# Filen er semikolonsepareret med decimalkomma og latin1-tegnsæt.
# OBS: Hvis jeres udgave af filen har en ekstra linje øverst, skal skip = 1,
# og hvis æ, ø og å ser forkerte ud, så prøv fileEncoding = "UTF-8".
regnskaber <- read.csv2("datasets/regnskaber_industri_transport_byg_5_25000_ansatte_anonym.csv",
                        skip = 0,
                        fileEncoding = "latin1",
                        check.names = FALSE)

# Kontrol af datasættets dimensioner og variabelnavne
dim(regnskaber)
names(regnskaber)[1:5]

# Fælles opsætning af figurerne, så alle tre ser ens ud
kilde <- "Kilde: Spørgeskema og regnskabsdata for virksomheder med 5-25.000 ansatte i industri, transport og byggeri.\nSpørgsmålet om lånemuligheder er fiktivt. Egne beregninger."

svar_farver <- c("Meget dårlige" = "#d73027", "Dårlige" = "#fc8d59",
                 "Neutrale" = "#bdbdbd", "Gode" = "#91cf60",
                 "Meget gode" = "#1a9850", "Ved ikke" = "#e0e0e0")

tema <- theme_minimal(base_size = 12) +
  theme(plot.title = element_text(face = "bold"),
        plot.caption = element_text(hjust = 0, colour = "grey40", size = 9),
        panel.grid.minor = element_blank())

# Den afhængige variabel (Y) er første kolonne
regnskaber$y <- regnskaber[[1]]

# Svarkategorier og manglende værdier
table(regnskaber$y, useNA = "ifany")



# OPGAVE 3.1 - Illustration af spørgsmålet


# Ensretning: "Dårlig" og "Dårlige" er samme svar
regnskaber$y[regnskaber$y == "Dårlig"] <- "Dårlige"

# Svarkategoriernes rækkefølge
regnskaber$y <- factor(regnskaber$y,
                       levels = c("Meget dårlige", "Dårlige", "Neutrale",
                                  "Gode", "Meget gode", "Ved ikke"))

# Procentvis svarfordeling
round(prop.table(table(regnskaber$y)) * 100, 2)

p31 <- ggplot(regnskaber, aes(x = y, fill = y)) +
  geom_bar(aes(y = after_stat(count / sum(count) * 100)), show.legend = FALSE) +
  geom_text(stat = "count",
            aes(y = after_stat(count / sum(count) * 100),
                label = after_stat(paste0(round(count / sum(count) * 100, 1), " %"))),
            vjust = -0.5, size = 3.8) +
  scale_fill_manual(values = svar_farver) +
  scale_y_continuous(labels = function(x) paste0(x, " %"), limits = c(0, 50),
                     expand = expansion(mult = c(0, 0.02))) +
  labs(title = "Syv ud af ti virksomheder vurderer lånemulighederne som gode",
       subtitle = paste0("\"Hvordan ser du mulighederne for at låne penge til din virksomhed?\" (n = ",
                         format(nrow(regnskaber), big.mark = "."), ")"),
       x = NULL, y = "Andel af virksomhederne",
       caption = kilde) +
  tema

print(p31)
ggsave("plot_opgave3_1.png", p31, width = 9, height = 6, dpi = 300)


# OPGAVE 3.2 - Cumulative Link Model

# Fjern "Ved ikke", da det ikke er en del af den ordnede skala
regnskaber_clm <- regnskaber %>%
  filter(y != "Ved ikke")

regnskaber_clm$y <- factor(regnskaber_clm$y,
                           levels = c("Meget dårlige", "Dårlige", "Neutrale",
                                      "Gode", "Meget gode"),
                           ordered = TRUE)

table(regnskaber_clm$y)

# Vi bruger 2020, fordi det er det seneste år med næsten fuldstændige regnskabsdata.
# Med 2021 mister vi størstedelen af observationerne, hvilket reducerer modellens statistiske styrke.
regnskaber_clm$balance   <- regnskaber_clm$`Balance 2020 (1.000 kr)`
regnskaber_clm$soliditet <- regnskaber_clm$`Soliditetsgrad 2020 (%)`
regnskaber_clm$afkast    <- regnskaber_clm$`Afkastningsgrad 2020 (%)`

summary(regnskaber_clm$balance)

# Fjern manglende og ikke-positive værdier, så alle modeller bygger på samme data,
# og så balancen kan log-transformeres
regnskaber_clm <- regnskaber_clm %>%
  filter(!is.na(balance), balance > 0,
         !is.na(soliditet), !is.na(afkast))

nrow(regnskaber_clm)   # forventet: 4423

# Log-transformation, fordi balancen spænder fra få hundrede tusind til mange milliarder kroner
regnskaber_clm$log_balance <- log(regnskaber_clm$balance)
summary(regnskaber_clm$log_balance)

# Fuld model med tre forklarende variable
model_fuld <- clm(y ~ log_balance + soliditet + afkast, data = regnskaber_clm)
summary(model_fuld)

# Reduceret model med kun balance
model1 <- clm(y ~ log_balance, data = regnskaber_clm)
summary(model1)

# Giver soliditet og afkast en bedre model? (likelihood ratio-test)
anova(model1, model_fuld)
AIC(model1, model_fuld)

# Odds ratio ved en fordobling af balancen
exp(model1$beta * log(2))

# Test af proportional odds-antagelsen og scale-antagelsen
nominal_test(model1)
scale_test(model1)

# Udvidet CLM med scale-effekt
model2 <- clm(y ~ log_balance, scale = ~ log_balance, data = regnskaber_clm)
summary(model2)
anova(model1, model2)
convergence(model2)

# Prædikterede sandsynligheder
ny_data <- data.frame(log_balance = seq(min(regnskaber_clm$log_balance),
                                        max(regnskaber_clm$log_balance),
                                        length.out = 100))

pred <- predict(model2, newdata = ny_data, type = "prob")
head(pred$fit)

# Sandsynlighederne i langt format til ggplot.
# Balancen vises i mio. kr. på en logaritmisk akse, så den er lettere at læse end log-værdien.
pred_df <- as.data.frame(pred$fit)
names(pred_df) <- levels(regnskaber_clm$y)
pred_df$balance <- exp(ny_data$log_balance)

pred_lang <- pred_df |>
  pivot_longer(-balance, names_to = "svar", values_to = "sandsynlighed") |>
  mutate(svar = factor(svar, levels = levels(regnskaber_clm$y)))

p32 <- ggplot(pred_lang, aes(x = balance, y = sandsynlighed, colour = svar)) +
  geom_line(linewidth = 1.2) +
  scale_colour_manual(values = svar_farver, name = "Svar") +
  scale_x_log10(breaks = 10^(2:8),
                labels = c("0,1", "1", "10", "100", "1.000", "10.000", "100.000")) +
  scale_y_continuous(labels = scales::percent, limits = c(0, 1)) +
  labs(title = "Store virksomheder har langt større sandsynlighed for at svare \"Meget gode\"",
       subtitle = "Forudsagte sandsynligheder fra CLM med balance som forklarende variabel",
       x = "Balance i 2020 (mio. kr., logaritmisk akse)",
       y = "Forudsagt sandsynlighed",
       caption = kilde) +
  tema

print(p32)
ggsave("plot_opgave3_2.png", p32, width = 9, height = 6, dpi = 300)


# OPGAVE 3.3 - Svarfordeling efter balancestørrelse

# Del virksomhederne i fire lige store grupper efter balance
regnskaber_33 <- regnskaber_clm |>
  mutate(balance_gruppe = cut(balance,
                              breaks = quantile(balance, probs = seq(0, 1, 0.25)),
                              include.lowest = TRUE,
                              labels = c("Mindste 25 %", "25-50 %",
                                         "50-75 %", "Største 25 %")))

# Andel af hvert svar i hver gruppe
fordeling <- regnskaber_33 |>
  count(balance_gruppe, y) |>
  group_by(balance_gruppe) |>
  mutate(andel = n / sum(n)) |>
  ungroup()

fordeling

# Stablet søjlediagram i procent
p33 <- ggplot(fordeling, aes(x = balance_gruppe, y = andel, fill = y)) +
  geom_col() +
  geom_text(aes(label = ifelse(andel > 0.04, scales::percent(andel, accuracy = 1), "")),
            position = position_stack(vjust = 0.5), size = 3.5) +
  scale_y_continuous(labels = scales::percent) +
  scale_fill_manual(values = svar_farver, name = "Svar") +
  labs(title = "Større virksomheder vurderer lånemulighederne bedre",
       subtitle = paste0("Svarfordeling i fire lige store grupper efter balance (n = ",
                         format(nrow(regnskaber_33), big.mark = "."), ")"),
       x = "Virksomhedens balance i 2020 (kvartiler)",
       y = "Andel af virksomhederne",
       caption = kilde) +
  tema

print(p33)
ggsave("plot_opgave3_3.png", p33, width = 9, height = 6, dpi = 300)