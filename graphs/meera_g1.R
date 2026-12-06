# ===========================================================================
# GRAPH 1 (Weeks 1-7, Lab 7: multiple lines) - younger fighter's win rate
# across age-gap bins, one line per weight band plus an all-divisions line.
# Also builds `ufc_age`, the sample shared with meera_g2.R and the age models
# in the report's statistical analysis section.
# ===========================================================================
ufc_age <- ufc_raw |>
  filter(gender == "MALE",
         winner %in% c("Red", "Blue"),
         !is.na(r_age), !is.na(b_age),
         r_age != b_age) |>
  mutate(
    age_gap     = abs(r_age - b_age),
    younger_won = if_else(r_age < b_age, winner == "Red", winner == "Blue"),
    gap_bin     = cut(age_gap, breaks = c(0, 2, 4, 6, 9, Inf),
                      labels = c("1–2", "3–4", "5–6", "7–9", "10+")),
    division    = case_when(
      weight_class %in% c("Flyweight", "Bantamweight", "Featherweight") ~ "Lighter (125–145 lb)",
      weight_class %in% c("Lightweight", "Welterweight")                ~ "Middle (155–170 lb)",
      weight_class %in% c("Middleweight", "Light Heavyweight",
                          "Heavyweight")                                ~ "Heavier (185+ lb)"
    ),
    division = factor(division, levels = c("Lighter (125–145 lb)",
                                           "Middle (155–170 lb)",
                                           "Heavier (185+ lb)"))
  ) |>
  filter(!is.na(division))

by_division <- ufc_age |>
  group_by(division, gap_bin) |>
  summarise(n = n(), p = mean(younger_won), .groups = "drop")

all_divisions <- ufc_age |>
  group_by(gap_bin) |>
  summarise(n = n(), p = mean(younger_won), .groups = "drop") |>
  mutate(division = "All divisions")

age_summary <- bind_rows(by_division, all_divisions) |>
  mutate(se = sqrt(p * (1 - p) / n),
         division = factor(division, levels = c("All divisions",
                                                "Lighter (125–145 lb)",
                                                "Middle (155–170 lb)",
                                                "Heavier (185+ lb)")),
         is_overall = division == "All divisions")

dodge <- position_dodge(width = 0.4)

g1 <- ggplot(age_summary, aes(x = gap_bin, y = p, color = division, group = division)) +
  geom_line(aes(linewidth = is_overall), position = dodge) +
  geom_point(position = dodge) +
  scale_color_manual(values = c("All divisions" = "black",
                                "Lighter (125–145 lb)" = "orange",
                                "Middle (155–170 lb)" = "darkgreen",
                                "Heavier (185+ lb)" = "cornflowerblue")) +
  scale_linewidth_manual(values = c(`FALSE` = 0.6, `TRUE` = 1.4), guide = "none") +
  scale_y_continuous(labels = scales::percent) +
  annotate("rect", xmin = 1.75, xmax = 4.25, ymin = 0.555, ymax = 0.61, alpha = 0.12) +
  annotate("text", x = 2.6, y = 0.64, size = 3.3,
           label = "Middle and heavier fighters level off\nbetween a 3–4 and 7–9 year gap") +
  annotate("text", x = 4.75, y = 0.80, hjust = 1, size = 3.3,
           label = "Lighter fighters: younger one\nwins 80% at a 10+ year gap") +
  labs(title = "Does Youth Win? Younger Fighter's Win Rate by Age Gap and Division",
       subtitle = "Men's UFC bouts, 2010–2026",
       x = "Age gap between fighters (years)",
       y = "Percent of fights won by younger fighter",
       color = "Weight division") +
  theme_315()
