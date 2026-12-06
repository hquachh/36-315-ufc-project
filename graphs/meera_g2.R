# ===========================================================================
# GRAPH 2 (Weeks 8-14, Lab 8: heat maps) - younger fighter's win rate by the
# ages of BOTH fighters, so the age gap can be split into its two parts.
# `ufc_age` is built in meera_g1.R; source it if this script is run on its own.
# ===========================================================================
if (!exists("ufc_age")) source("graphs/meera_g1.R")

age_grid <- ufc_age |>
  mutate(
    younger_age = pmin(r_age, b_age),
    older_age   = pmax(r_age, b_age),
    younger_bin = cut(younger_age, breaks = c(17, 24, 27, 30, 33, 36, Inf),
                      labels = c("24 or under", "25–27", "28–30", "31–33", "34–36", "37+")),
    older_bin   = cut(older_age, breaks = c(19, 27, 30, 33, 36, 39, Inf),
                      labels = c("27 or under", "28–30", "31–33", "34–36", "37–39", "40+"))
  ) |>
  group_by(younger_bin, older_bin) |>
  summarise(n = n(), p = mean(younger_won), .groups = "drop") |>
  mutate(small = n < 30,
         cell_label = paste0(round(100 * p), "%\nn = ", n))

g2 <- ggplot(age_grid, aes(x = older_bin, y = younger_bin, fill = p)) +
  geom_tile(color = "white") +
  geom_tile(data = filter(age_grid, small), fill = NA,
            color = "darkorange", linewidth = 1.2) +
  geom_text(aes(label = cell_label), size = 3.2) +
  scale_fill_gradient2(low = "firebrick", mid = "white", high = "steelblue",
                       midpoint = 0.5, labels = scales::percent) +
  labs(title = "Is It the Gap or the Age? Younger Fighter's Win Rate by Both Fighters' Ages",
       subtitle = "Men's UFC bouts, 2010–2026. Orange outlines mark cells with fewer than 30 fights.",
       x = "Older fighter's age",
       y = "Younger fighter's age",
       fill = "Younger fighter\nwin rate") +
  theme_315() +
  theme(panel.grid.major = element_blank(), legend.position = "right")
