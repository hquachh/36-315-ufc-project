# ---------------------------------------------------------------------------
# Jacob Quan | Question 2: finish mix by era and division
# Graph 2 (Weeks 8-14 technique): TIME SERIES with a moving-average trend
# ---------------------------------------------------------------------------

# --- 1. Clean: same finish grouping as Graph 1 -------------------------------
finish_ts <- ufc |>
  mutate(
    finish_type = case_when(
      finish == "KO/TKO"                        ~ "KO/TKO",
      finish == "SUB"                           ~ "Submission",
      finish %in% c("U-DEC", "S-DEC", "M-DEC")  ~ "Decision"
    ),
    year = lubridate::year(date)
  ) |>
  filter(weight_class %in% div_order, !is.na(finish_type), year <= 2025) |>   # 2026 is a partial year
  mutate(
    weight_group = case_when(
      weight_class %in% c("Flyweight", "Bantamweight", "Featherweight", "Lightweight") ~ "Light (Fly to Lightweight)",
      weight_class %in% c("Welterweight", "Middleweight")                              ~ "Middle (Welter, Middle)",
      weight_class %in% c("Light Heavyweight", "Heavyweight")                          ~ "Heavy (Light Heavy, Heavy)",
      TRUE                                                                             ~ "Women's divisions"
    )
  )

# --- 2. Yearly counts of each finish type, by weight group -------------------
yearly_counts <- finish_ts |>
  count(year, weight_group, finish_type, name = "k") |>
  complete(nesting(year, weight_group), finish_type, fill = list(k = 0)) |>   # keep zero-count years
  group_by(year, weight_group) |>
  mutate(n_fights = sum(k)) |>
  ungroup() |>
  filter(n_fights > 0) |>
  mutate(finish_type = factor(finish_type, levels = c("KO/TKO", "Submission", "Decision")))

# --- 3. Centered 3-year moving average ---------------------------------------
# For each year, pool the fights from the year before, the year itself and the
# year after, then take (fights ending this way) / (all fights). Pooling the
# counts, rather than averaging three percentages, weights busy years more.
half_window <- 1    # half-width: 1 -> 3-year window; use 2 for a smoother 5-year window

yearly <- yearly_counts |>
  group_by(weight_group, finish_type) |>
  arrange(year, .by_group = TRUE) |>
  mutate(
    share    = k / n_fights,                                                  # raw yearly share
    ma_share = map_dbl(year, function(y) {
      in_win <- abs(year - y) <= half_window
      sum(k[in_win]) / sum(n_fights[in_win])
    })
  ) |>
  ungroup() |>
  filter(n_fights >= 15)       # drop group-years with too few fights to be stable

g2 <- ggplot(yearly, aes(x = year, color = weight_group)) +
  geom_line(aes(y = share), alpha = 0.3, linewidth = 0.5) +                  # raw yearly values
  geom_line(aes(y = ma_share), linewidth = 1.2) +                            # 3-year moving average
  facet_wrap(~ finish_type) +
  scale_y_continuous(labels = scales::percent_format(), limits = c(0, 0.85)) +
  scale_x_continuous(breaks = seq(2010, 2025, by = 5)) +
  scale_color_manual(values = c(
    "Light (Fly to Lightweight)" = "#2E86C1",
    "Middle (Welter, Middle)"    = "#28B463",
    "Heavy (Light Heavy, Heavy)" = "#C0392B",
    "Women's divisions"          = "#8E44AD"
  )) +
  labs(
    title = "Year by Year: How Each Finish Type Has Changed, by Weight Group",
    subtitle = "Yearly share of fights ending each way (faint lines = raw yearly values, bold = centered 3-year moving average)",
    x = "Year", y = "Share of fights", color = "Weight group",
    caption = "Source: TidyTuesday 2026-07-07 (fightr). Excludes DQs, no contests, overturned results, catch weight, and 2026 (partial year)."
  ) +
  theme_315() +
  theme(
    legend.position = "bottom", legend.justification = "center",
    legend.title = element_text(face = "bold"),
    plot.title = element_text(face = "bold", size = 16, hjust = 0.5, margin = margin(b = 6)),
    plot.subtitle = element_text(size = 11, color = "gray35", hjust = 0.5, margin = margin(b = 12)),
    plot.title.position = "plot",
    plot.caption = element_text(hjust = 0.5, size = 9, color = "gray35"),
    plot.caption.position = "plot",
    strip.text = element_text(face = "bold", size = 12)
  )