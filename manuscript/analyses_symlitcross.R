

# SYMLIT CROSSCULTURAL
# GK 10/2026

# this script produces all the in-text results, tables and illustrations for the manuscript
# the files are stored in the folder --> results models illustrations
# these files are sourced when knitting the manuscript

# packages -----------------------------------

# NOTE: this will install these packages on your machine in case they are missing
if (!require(tidyverse)) install.packages('tidyverse'); library(tidyverse)
if (!require(knitr)) install.packages('knitr'); library(knitr) #
if (!require(kableExtra)) install.packages('kableExtra'); library(kableExtra) #
if (!require(lsr)) install.packages('lsr'); library(lsr) # Analysis, CohenD
if (!require(ggthemes)) install.packages('ggthemes'); library(ggthemes)
if (!require(lme4)) install.packages('lme4'); library(lme4)
if (!require(brms)) install.packages('brms'); library(brms) #
if (!require(loo)) install.packages('loo'); library(loo) #
if (!require(tidybayes)) install.packages('tidybayes'); library(tidybayes) #
if (!require(cmdstanr)) install.packages('cmdstanr'); library(cmdstanr) #
if (!require(officer)) install.packages('officer'); library(officer)
if (!require(ggview)) install.packages('ggview'); library(ggview)
if (!require(magick)) install.packages('magick'); library(magick)
if (!require(grid)) install.packages('grid'); library(grid)
if (!require(flextable)) install.packages('flextable'); library(flextable)
library(patchwork)
library(cowplot)


# read data ------------

data_symlit_congo <- readRDS("../data/data_symlit_congo.rds")
subjectlist <- readRDS("../data/subjeclist.rds")

anyNA(data_symlit_congo)
anyNA(subjectlist)


# Bayes ------------------

## prep data ------------

data.bayes  <- data_symlit_congo %>% 
  filter(status == "keep") %>% 
  filter(trial != "fam") %>% 
  select(condition, community, in_school, id, sex, aged, agem, agey, correct, trial, rt, cue, date_test, status) %>%
  mutate(sex = case_when(
    sex == "f" ~ "female",
    sex == "m" ~ "male",
    TRUE ~ sex  )) %>% 
  mutate(sex = factor(sex, levels = c(
    "male", 
    "female"))) %>%  
  mutate(ageinyears = aged/365.25, 
         c.age      = ageinyears - mean(ageinyears, na.rm = TRUE),
         trial      = as.numeric(trial),
         c.trial    = trial - mean(trial, na.rm = TRUE)) %>% 
  mutate(conditionlong = case_when(
    condition == "fsim" ~ "Form Analogy",
    condition == "nuob" ~ "Number",
    condition == "pars" ~ "Pars Pro Toto",
    condition == "repr" ~ "Representation",
    condition == "siob" ~ "Size",
    TRUE ~ condition  )) %>% 
  mutate(conditionlong = factor(conditionlong, levels = c(
    "Representation", # first level becomes reference
    "Pars Pro Toto",
    "Number",
    "Size",
    "Form Analogy"))) %>% 
  mutate(community = str_to_title(community)) %>% 
  mutate(community = factor(community, levels = c(
    "Bandongo", # first level becomes reference
    "Bayaka"))) %>% 
  mutate(
    agesplit = case_when(
      aged < median(aged, na.rm = TRUE)  ~ "Younger",
      aged >= median(aged, na.rm = TRUE) ~ "Older",
      TRUE ~ NA_character_
    ),
    agesplit = factor(agesplit, levels = c("Younger", "Older")))


## bayes count trials --------

# data.bayes.trials <- data.bayes %>%
#   group_by(conditionlong) %>%
#   summarize(
#     Trials = n(),
#     N = n_distinct(id))

## Run Models --------------

### SAVE TIME # CONTINUE WITH # LOAD MODELS BELOW

# # community*condition*age
# threeway.bm <- brm(
#   formula = correct ~ community*conditionlong*c.age +c.trial+sex+(1|id),
#   data    = data.bayes,
#   family  = bernoulli(),
#   chains  = 4,
#   cores   = 4,
#   threads = threading(2),
#   iter    = 5000,
#   backend = "cmdstanr")
# threeway.bm <- add_criterion(threeway.bm, c("loo", "waic"))
# saveRDS(threeway.bm, "../models/threeway.bm.rds")
# 
# # community*age + community*age
# commXcond.commXage.bm <- brm(
#   formula = correct ~ community*conditionlong + community*c.age +c.trial+sex+(1|id),
#   data    = data.bayes,
#   family  = bernoulli(),
#   chains  = 4,
#   cores   = 4,
#   threads = threading(2),
#   iter    = 5000,
#   backend = "cmdstanr")
# commXcond.commXage.bm <- add_criterion(commXcond.commXage.bm, c("loo", "waic"))
# saveRDS(commXcond.commXage.bm, "../models/commXcond.commXage.bm.rds")
# 
# # Condition*Age + Community
# condXage.bm <- brm(
#   formula = correct ~ conditionlong*c.age + community +c.trial+sex+(1|id),
#   data    = data.bayes,
#   family  = bernoulli(),
#   chains  = 4,
#   cores   = 4,
#   threads = threading(2),
#   iter    = 5000,
#   backend = "cmdstanr")
# condXage.bm <- add_criterion(condXage.bm, c("loo", "waic"))
# saveRDS(condXage.bm, "../models/condXage.bm.rds")
# 
# # Condition*Community + Age
# condXcomm.bm <- brm(
#   formula = correct ~ conditionlong*community + c.age +c.trial+sex+(1|id),
#   data    = data.bayes,
#   family  = bernoulli(),
#   chains  = 4,
#   cores   = 4,
#   threads = threading(2),
#   iter    = 5000,
#   backend = "cmdstanr")
# condXcomm.bm <- add_criterion(condXcomm.bm, c("loo", "waic"))
# saveRDS(condXcomm.bm, "../models/condXcomm.bm.rds")
# 
# # Community + Condition + Age
# maineffects.bm <- brm(
#   formula = correct ~ community + conditionlong + c.age +c.trial+sex+(1|id),
#   data    = data.bayes,
#   family  = bernoulli(),
#   chains  = 4,
#   cores   = 4,
#   threads = threading(2),
#   iter    = 5000,
#   backend = "cmdstanr")
# maineffects.bm <- add_criterion(maineffects.bm, c("loo", "waic"))
# saveRDS(maineffects.bm, "../models/maineffects.bm.rds")
# 
# # Null
# null.bm <- brm(
#   formula = correct ~ c.trial + sex + (1 | id),
#   data    = data.bayes,
#   family  = bernoulli(),
#   chains  = 4,
#   cores   = 4,
#   threads = threading(2),
#   iter    = 5000,
#   backend = "cmdstanr")
# null.bm <- add_criterion(null.bm, c("loo", "waic"))
# saveRDS(null.bm, "../models/null.bm.rds")

## Load models -----------

threeway.bm           <- readRDS("../models/threeway.bm.rds")
commXcond.commXage.bm <- readRDS("../models/commXcond.commXage.bm.rds")
condXage.bm           <- readRDS("../models/condXage.bm.rds")
condXcomm.bm          <- readRDS("../models/condXcomm.bm.rds")
null.bm               <- readRDS("../models/null.bm.rds")
maineffects.bm        <- readRDS("../models/maineffects.bm.rds")

# summary(maineffects.bm)

## Model Comp and Weights ----------------
# 
# Comparisons.waic <- loo_compare(
#   null.bm,
#   maineffects.bm,
#   condXcomm.bm,
#   condXage.bm,
#   commXcond.commXage.bm,
#   threeway.bm,
#   criterion = "waic")%>%as_tibble(rownames = "index")
# Comparisons.waic <- data.frame(Comparisons.waic, row.names = "index")
# 
# Comparisons <- loo_compare(
#   null.bm,
#   maineffects.bm,
#   condXcomm.bm,
#   condXage.bm,
#   commXcond.commXage.bm,
#   threeway.bm) %>%as_tibble(rownames = "index")
# Comparisons <- data.frame(Comparisons, row.names = "index")
# 
# Weights <-  model_weights(
#   null.bm,
#   maineffects.bm,
#   condXcomm.bm,
#   condXage.bm,
#   commXcond.commXage.bm,
#   threeway.bm,
#   criterion = "waic")
# 
# # # Saving the model (to not rerun it every time)
# saveRDS(Comparisons.waic, "../models/Comparisons.waic.rds")
# saveRDS(Comparisons, "../models/Comparisons.rds")
# saveRDS(Weights, "../models/Weights.rds")


Comparisons.waic <- readRDS("../models/Comparisons.waic.rds")
Comparisons      <- readRDS("../models/Comparisons.rds")
Weights          <- readRDS("../models/Weights.rds")

# print(Comparisons.waic, digits = 2, simplify = TRUE)
# print(Comparisons, digits = 2, simplify = TRUE)
# Weights

# # BEST MODEL: maineffects.bm
# # Why: condXage and maineffects perform best overall but maineffects is more parsimonious


## PPC &ESS ----------------

### Check plots ...they look good, as expected in binomial models
pp_check(maineffects.bm) # fine
pp_check(maineffects.bm, type = "bars") # fine

### EFFECTICE SAMPLE SIZES
summary(maineffects.bm)

### inspect rhat --> always 1 --> good
### inspect Bull_ESS --> always > 1000 --> good

## Prepare Reporting ----------------

# for reporting BULK_ESS and Coefficients
maineffects.coef <- summarise_draws(as_draws_df(maineffects.bm)) # ! standard is just 90% CrI

# as_draws_df() from posterior uses 90% CrIs
# adding 2.5% and 97.5% quantiles here
draws_df <- as_draws_df(maineffects.bm)
quantiles_df <- as.data.frame(t(apply(draws_df, 2, quantile, probs = c(0.025, 0.975))))
quantiles_df <- tibble::rownames_to_column(quantiles_df, var = "variable")
names(quantiles_df)[2:3] <- c("q2.5", "q97.5")

maineffects.coef <- left_join(maineffects.coef, quantiles_df, by = "variable") 


# for table:
maineffects.coef.table <- maineffects.coef %>% 
  filter(grepl("^b_", variable)) %>% 
  mutate(variable = gsub("b_", "", variable)) %>% 
  mutate(variable = gsub("sexfemale", "Sex (Female)", variable)) %>%
  mutate(variable = gsub("conditionlong", "", variable)) %>% 
  mutate(variable = gsub("communityBayaka", "Community (Bayaka)", variable)) %>%
  mutate(variable = gsub(":", " × ", variable)) %>% 
  mutate(variable = gsub("c.age", "Age*", variable)) %>% 
  mutate(variable = gsub("FormAnalogy", "Form Analogy", variable)) %>% 
  mutate(variable = gsub("ParsProToto", "Pars Pro Toto", variable)) %>% 
  mutate(variable = gsub("c.trial", "Trial*", variable)) %>% 
  #mutate(variable = str_to_title(variable)) %>% 
  rename(
    Predictor = variable,
    Estimate = mean,
    SD = sd,
    MAD = mad,
    `2.5% CrI` = q2.5, 
    `97.5% CrI` = q97.5, 
    `Bulk ESS` = ess_bulk,
    `Tail ESS` = ess_tail) %>%
  mutate(
    `95% CrI` = paste0("[", sprintf("%.2f", `2.5% CrI`), ", ", sprintf("%.2f", `97.5% CrI`), "]"),
    `Bulk ESS` = format(round(`Bulk ESS`), big.mark = ","),
    `Tail ESS` = format(round(`Tail ESS`), big.mark = ",")) %>%
  select(Predictor, Estimate, SD, MAD, `95% CrI`, `Bulk ESS`, `Tail ESS`) %>% 
  arrange(factor(Predictor, levels = c(
    "Intercept",       # Row 1
    "Community (Bayaka)",    # Row 2
    "Age*",            # Row 3
    "Pars Pro Toto", 
    "Number",
    "Size",
    "Form Analogy",
    "Sex (Female)",
    "Trial*")))

maineffects.coef.table

# for reporting in text:
maineffects.coef <- maineffects.coef %>% 
  filter(grepl("^b_", variable)) %>% 
  mutate(variable = gsub("b_", "", variable)) %>% 
  mutate(variable = gsub("conditionlong", "", variable)) %>% 
  data.frame(row.names = "variable")

saveRDS(maineffects.coef, "../results/maineffects.coef.rds")
saveRDS(maineffects.coef.table, "../results/maineffects.coef.table.rds")


## for knitting table -----------

# # ```{r apa-table, echo=FALSE, message=FALSE, warning=FALSE}
# library(dplyr)
# library(flextable)
# library(officer)
# 
# # 1. Round numeric columns to 2 decimal places (APA 7 standard) and trim whitespace
# df_apa <- maineffects.coef.table %>%
#   mutate(
#     Estimate   = sprintf("%.2f", Estimate),
#     SD         = sprintf("%.2f", SD),
#     MAD        = sprintf("%.2f", MAD),
#     `Bulk ESS` = trimws(`Bulk ESS`),
#     `Tail ESS` = trimws(`Tail ESS`)
#   )
# 
# # 2. Format as an APA 7 flextable
# flextable(df_apa) %>%
#   # Font & sizing
#   font(fontname = "Times New Roman", part = "all") %>%
#   fontsize(size = 11, part = "all") %>%
#   
#   # Alignment: Left-align Predictor, center-align numbers
#   align(j = 1, align = "left", part = "all") %>%
#   align(j = 2:7, align = "center", part = "all") %>%
#   
#   # Italicize statistical abbreviations in header (APA 7 rule)
#   italic(j = c("SD", "MAD"), part = "header") %>%
#   
#   # Remove all borders, then apply APA 7 horizontal lines only
#   border_remove() %>%
#   hline_top(border = fp_border(color = "black", width = 1.5), part = "header") %>%
#   hline_bottom(border = fp_border(color = "black", width = 1), part = "header") %>%
#   hline_bottom(border = fp_border(color = "black", width = 1.5), part = "body") %>%
#   
#   
#   add_footer_lines(
#     values = "Note. Estimates, standard deviations (SD), and median absolute deviations (MAD) are on the log-odds scale. 95% CrI = 95% equal-tailed credible interval; ESS = effective sample size. *Predictors were mean-centered."
#   ) %>%
#   italic(part = "footer") %>%
#   fontsize(size = 10, part = "footer") %>%
#   
#   # Clean column spacing for knitting
#   autofit()


# PLOTTING ----------------------------------------

## Prepare Conditions ---------------------------

maineffects.bm  <- readRDS("../models/maineffects.bm.rds")

# Extract conditional effects for the interaction display
ce <- conditional_effects(
  maineffects.bm, 
  effects = "conditionlong:community"
)

## Prepare Age curves ---------------------------

# Community + Condition + Age
community_age_plot.bm <- brm(
  formula = correct ~ community + c.age +c.trial+sex+(1|id),
  data    = data.bayes,
  family  = bernoulli(),
  chains  = 4,
  cores   = 4,
  threads = threading(2),
  iter    = 5000,
  backend = "cmdstanr")

community_age_plot.bm <- add_criterion(community_age_plot.bm, c("loo", "waic"))

saveRDS(community_age_plot.bm, "../models/community_age_plot.bm.rds")

community_age_plot.bm        <- readRDS("../models/community_age_plot.bm.rds")

nd1 <- data.bayes %>%
  group_by(community) %>%
  reframe(
    # ! only create predictions when there is data
    c.age = seq(from = min(c.age), to = max(c.age), length.out = 50),
    sex = "male",
    c.trial = 0
  ) %>%
  mutate(community = factor(community, levels = c("Bandongo", "Bayaka")))


f1 <- fitted(community_age_plot.bm, 
             newdata = nd1, 
             re_formula = NA) %>% 
  as_tibble() %>%
  bind_cols(nd1)%>%
  mutate(age = c.age + mean(data.bayes$agey)) %>% # convert age back to the original scale by adding the mean of the data
  mutate(community = factor(community, levels = c("Bandongo", "Bayaka")))

d1 <- data.bayes %>%
  group_by(id, agey, community)%>%
  summarise(mean = mean(correct)) %>% 
  mutate(community = factor(community, levels = c("Bandongo", "Bayaka")))

p1 <- f1 %>%
  group_by(community) %>%
  summarise(
    # Interpolate exact age (in years) where lower bound Q2.5 crosses 0.5
    age_cross = approx(x = Q2.5, y = age, xout = 0.5)$y,
    days = age_cross * 365.25,
    months = round(days / 30.5),
    years = round(age_cross, 2))

## plot age curves ---------
agecurves_plot <- ggplot() +
  #  geom_hline(yintercept = .5, lty = 2, alpha = .75) +
  
  # Individual performance (Overall)
  geom_point(data = d1, aes(x = agey, y = mean, color = community), alpha = .35, shape = 1) +
  
  # CrI
  geom_ribbon(data = f1, aes(x = age, ymin = Q2.5, ymax = Q97.5, fill = community), alpha = .18) +
  
  # Mean
  geom_line(data = f1, aes(x = age, y = Estimate, col = community), linewidth = 1, alpha = 1) +
  
  theme_minimal() +
  
  scale_x_continuous(limits = c(2.5, 11.5), breaks = seq(3, 11, by = 2), expand = c(0, 0)) +
  scale_y_continuous(limits = c(0, 1), labels = scales::percent, expand = c(0.01, 0.01)) + 
  
  guides(
    color = guide_legend(ncol = 1, byrow = TRUE, title.position = "top"),
    fill = "none"
  ) +
  labs(
    x = "Age in Years", 
    y = "Predicted Probability of Correct Response",
    color = "Community", 
    fill  = "Community"
  ) +
  theme(
    panel.grid.minor.x = element_blank(),
    
    legend.background = element_rect(fill = alpha("white", 1), 
                                     axis.title = element_text(size = 8 , face = "bold"),                                
                                     color = "black", linewidth = 0.5),
    axis.title = element_text(size = 8 , face = "bold"),
    axis.title.y = element_blank(),
    
    
    legend.position = c(0.76, 0.12),
    legend.title = element_text(size = 8, face = "bold", vjust = 0.5), # Smaller legend title
    legend.text = element_text(size = 8),                             # Smaller legend item labels
    legend.key.size = unit(0.3, "cm"),                                # Smaller legend color boxes/symbols
    legend.margin = margin(3, 3, 3, 3))

## condition plot -------------------------------------

condition_plot <- 
  plot(ce)[[1]] + 
  labs(
    x = "Condition",
    y = "Predicted Probability of Correct Response",
    fill = "Community",
    color = "Community"
  ) + 
  scale_y_continuous(limits = c(0, 1), labels = scales::percent, expand = c(0.01, 0.01)) + 
  theme_minimal() + 
  theme(
    #legend.title = element_text(size = 11, face = "bold", vjust = 0.5),
    axis.title = element_text(size = 8 , face = "bold"),
    legend.position = "none")

## combine plots ----------------------

combined_plot <- ggdraw() +
  draw_plot(condition_plot, y = 0, x =  0, width = .705, height = 1) +
  draw_plot(agecurves_plot, y = 0, x =  0.7, width = .3, height = 1) +
  draw_plot_label(label = "A", size = 12, x = 0, y = 1) +
  draw_plot_label(label = "B", size = 12, x = 0.68, y = 1)



combined_plot + canvas(width = 22, height = 8, units = "cm", dpi = 600)

## save plots ----------------------------------

ggsave(
  filename = "../illustrations/results.svg",
  plot = combined_plot,
  width = 22,
  height = 8,
  units = "cm",
  dpi = 600)


ggsave(
  filename = "../illustrations/results.png",
  plot = combined_plot,
  width = 22,
  height = 8,
  units = "cm",
  dpi = 600)


# Demographics -----------

## Drops table ----------------------------------

table_drops <- subjectlist %>% 
  filter(status != "keep")  %>% 
  group_by(dropcategory) %>% 
  summarize(
    N = length(id),
    female = sum(sex == "f"),
    bandongo = sum(community == "bandongo"),
    Min_age_year = min(agey),
    Max_age_year = max(agey))

write_rds(table_drops, "../results/table_drops.rds")
write_csv(table_drops, "../results/table_drops.csv")
knitr::kable(table_drops, format = "html") %>% 
  writeLines("../results/table_drops.html")

## Demographics ----------------------

table_demographics  <- subjectlist %>% 
  filter(status == "keep")  %>%
  group_by(community) %>% 
  summarize(
    N = length(id),
    female = sum(sex == "f"),
    in_school = sum(in_school == "yes"),
    Mean_months = round(mean(agem), 2),
    Min_months = min(agem),
    Max_months = max(agem),
    SD_months = round(sd(agem), 2),
    Mean_year = round(mean(agey), 2),
    Min_year = min(agey),
    Max_year = max(agey),
    SD_year = round(sd(agey), 2)) 

write_rds(table_demographics, "../results/table_demographics.rds")
write_csv(table_demographics, "../results/table_demographics.csv")
knitr::kable(table_demographics, format = "html") %>% 
writeLines("../results/table_demographics.html")


