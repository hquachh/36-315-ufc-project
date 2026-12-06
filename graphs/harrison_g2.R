# Harrison | Weeks 8-14: centered moving average of calibration error
# Source harrison_g1.R first to build the fight-level calibration data.
harrison_full_years <- harrison_data |>
  filter(between(year, 2011, 2025))
harrison_median <- median(harrison_full_years$total_experience)
harrison_experience_levels <- c(
  paste0("Lower experience (", harrison_median, " or fewer)"),
  paste0("Higher experience (more than ", harrison_median, ")")
)

harrison_yearly <- harrison_full_years |>
  mutate(experience_group = factor(
    if_else(total_experience <= harrison_median, harrison_experience_levels[1],
            harrison_experience_levels[2]), levels = harrison_experience_levels
  )) |>
  group_by(year, matchup, experience_group) |>
  summarize(error_pp = mean(error_pp), fights = n(), .groups = "drop") |>
  complete(year = 2011:2025, matchup, experience_group) |>
  group_by(matchup, experience_group) |>
  arrange(year, .by_group = TRUE) |>
  mutate(
    # Each calendar year gets equal weight. Incomplete windows stay missing.
    error_pp = if_else(fights >= 10, error_pp, NA_real_),
    moving_avg = (lag(error_pp) + error_pp + lead(error_pp)) / 3
  ) |>
  ungroup() |>
  filter(between(year, 2012, 2024))

g2 <- ggplot(harrison_yearly, aes(x = year, y = moving_avg, color = matchup)) +
  geom_hline(yintercept = 0, linetype = "dashed", color = "grey45") +
  geom_line(linewidth = 1, na.rm = TRUE) +
  geom_point(size = 2, na.rm = TRUE) +
  facet_wrap(~ experience_group, nrow = 1) +
  scale_color_manual(values = harrison_colors) +
  scale_x_continuous(breaks = seq(2012, 2024, by = 3)) +
  labs(
    title = "UFC betting calibration over time",
    subtitle = "Centered three-year average by the fighters' combined prior UFC fights",
    x = "Center year",
    y = "Actual minus predicted win rate (pp)",
    color = NULL,
    caption = "Each window uses three full calendar years with at least 10 bouts per group per year."
  ) +
  theme_315()

