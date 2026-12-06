# ---------------------------------------------------------------------------
# Jacob Quan | Question 2: finish mix by era and division
# Graph 1 (Weeks 1-7 technique): MOSAIC PLOT of Finish Type by Division, per era
# ---------------------------------------------------------------------------

# --- 1. Clean: group the raw finish codes into three outcomes ---------------
finish_data <- ufc |>
  mutate(
    finish_type = case_when(
      finish == "KO/TKO"                        ~ "KO/TKO",
      finish == "SUB"                           ~ "Submission",
      finish %in% c("U-DEC", "S-DEC", "M-DEC")  ~ "Decision"
    ),                                          # CNC, DQ, Overturned -> NA
    year = lubridate::year(date)
  ) |>
  filter(weight_class %in% div_order, !is.na(finish_type)) |>
  mutate(
    weight_class = factor(weight_class, levels = div_order),
    finish_type  = factor(finish_type, levels = c("KO/TKO", "Submission", "Decision")),
    era = case_when(
      year <= 2014 ~ "2010-2014",
      year <= 2019 ~ "2015-2019",
      TRUE         ~ "2020-2026"
    )
  )

short_names <- c(
  "Flyweight" = "Fly", "Bantamweight" = "Bantam", "Featherweight" = "Feather",
  "Lightweight" = "Light", "Welterweight" = "Welter", "Middleweight" = "Middle",
  "Light Heavyweight" = "L. Heavy", "Heavyweight" = "Heavy",
  "Women's Strawweight" = "W Straw", "Women's Flyweight" = "W Fly",
  "Women's Bantamweight" = "W Bantam"
)

# --- 2. Column widths = each division's share of that era's fights -----------
widths <- finish_data |>
  count(era, weight_class, name = "div_n") |>
  arrange(era, weight_class) |>
  group_by(era) |>
  mutate(xmax = cumsum(div_n) / sum(div_n),
         xmin = lag(xmax, default = 0),
         xmid = (xmin + xmax) / 2) |>
  ungroup()

# --- 3. Tile heights = finish mix within each division and era --------------
tiles <- finish_data |>
  count(era, weight_class, finish_type, name = "n") |>
  group_by(era, weight_class) |>
  mutate(share = n / sum(n)) |>
  arrange(era, weight_class, finish_type) |>
  mutate(ymax = cumsum(share), ymin = ymax - share) |>
  ungroup() |>
  left_join(widths, by = c("era", "weight_class"))

gap <- 0.002

g1 <- ggplot(tiles) +
  geom_rect(aes(xmin = xmin + gap, xmax = xmax - gap,
                ymin = ymin + gap, ymax = ymax - gap, fill = finish_type)) +
  geom_text(data = filter(tiles, xmax - xmin > 0.035),
            aes(x = xmid, y = (ymin + ymax) / 2, label = scales::percent(share, accuracy = 1)),
            color = "white", size = 3, fontface = "bold") +
  geom_text(data = filter(widths, xmax - xmin > 0.029),   # skip labels on very thin columns
            aes(x = xmid, y = 1.05, label = short_names[as.character(weight_class)]),
            size = 2.8) +
  facet_wrap(~ era, ncol = 1) +
  scale_fill_manual(values = c("KO/TKO" = "#C0392B", "Submission" = "#2E86C1", "Decision" = "#7F8C8D")) +
  scale_y_continuous(labels = scales::percent_format(), breaks = seq(0, 1, 0.5)) +
  scale_x_continuous(breaks = NULL) +
  coord_cartesian(ylim = c(0, 1.1), clip = "off") +
  labs(
    title = "How UFC Fights End: Finish Mix by Division and Era",
    subtitle = "Column width = division's share of that era's fights;\ntile height = share of its fights ending each way",
    x = NULL, y = "Share of fights", fill = "Finish type",
    caption = "Source: TidyTuesday 2026-07-07 (fightr). Excludes DQs, no contests, overturned results, catch weight, and women's featherweight."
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
    strip.text = element_text(face = "bold", size = 12),
    panel.grid = element_blank()
  )