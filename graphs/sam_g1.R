

# ===========================================================================
# GRAPH 1 (Weeks 1-7, Lab 5: ECDF) - survival curves by division
# ===========================================================================
key <- profile |>
  mutate(lab = paste0(weight_class, "  (n = ", format(n, big.mark = ",", trim = TRUE), ")"),
         ypos = seq(50, 6, length.out = 11))

g1 <- ggplot(bouts3, aes(x = minutes, colour = weight_class)) +
  # complement of the ECDF: share of bouts still going at each elapsed minute
  stat_ecdf(aes(y = 100 * (1 - after_stat(y))), linewidth = 0.85) +

  # ---- in-panel ordered key (replaces an 11-item legend) ----
  annotate("text", x = 0.1, y = 56, label = "DIVISION, LIGHTEST TO HEAVIEST",
           hjust = 0, size = 3.1, colour = "grey35", fontface = "bold") +
  geom_text(data = key, aes(x = 0.1, y = ypos, label = lab, colour = weight_class),
            hjust = 0, size = 3.4, fontface = "bold", inherit.aes = FALSE) +

  # ---- A2: the plateau (the answer to "all the way up?") ----
  annotate("segment", x = 15.12, xend = 15.12, y = 37.9, yend = 39.4,
           colour = "grey20", linewidth = 0.6) +
  annotate("segment", x = 15.12, xend = 15.35, y = 38.65, yend = 38.65,
           colour = "grey20", linewidth = 0.6) +
  annotate("text", x = 15.45, y = 38.65, hjust = 0, vjust = 0.5, size = 3.3,
           colour = "grey10", lineheight = 1.05,
           label = paste0("THE ORDERING STOPS HERE\n",
                          "Light Heavyweight 38.9%  vs  Heavyweight 38.4%\n",
                          "Bootstrap 95% CI for the difference includes zero\n",
                          "(n = 434, 401) - the top two divisions are one\n",
                          "profile, not two.")) +

  # ---- A3: Middleweight is the transition, honestly hedged ----
  annotate("point", x = 9, y = 57.1, size = 2.1, colour = "grey15") +
  annotate("segment", x = 9.15, xend = 9.9, y = 56.2, yend = 24.5,
           colour = "grey40", linewidth = 0.4) +
  annotate("text", x = 9.8, y = 20, hjust = 0, vjust = 1, size = 3.3,
           colour = "grey15", lineheight = 1.05,
           label = paste0("Middleweight is the transition, not a member:\n",
                          "it groups with the heavy divisions in 6 of 12\n",
                          "clustering specifications and with the middle\n",
                          "group in 5.")) +

  # ---- final bell marker ----
  annotate("segment", x = 15, xend = 15, y = 0, yend = 72,
           linetype = "dashed", colour = "grey60", linewidth = 0.4) +
  annotate("text", x = 14.85, y = 76, label = "15:00\nfinal bell", hjust = 1,
           size = 3.1, colour = "grey45", lineheight = 0.95) +

  # ---- right-edge orientation labels ----
  annotate("text", x = 15.12, y = 67.1, label = "Women's Strawweight",
           hjust = 0, size = 3.5, colour = pal_div[1], fontface = "bold") +
  annotate("text", x = 15.12, y = 49.6, label = "Welterweight",
           hjust = 0, size = 3.5, colour = pal_div[8], fontface = "bold") +

  scale_colour_manual(values = pal_div) +
  scale_x_continuous(breaks = c(0, 5, 10, 14.98), labels = c("0", "5", "10", "15")) +
  scale_y_continuous(breaks = seq(0, 100, 25), labels = function(x) paste0(x, "%")) +
  # stop just short of 15:00 so the ECDF's drop to zero at the bell is not drawn
  coord_cartesian(xlim = c(0, 14.98), ylim = c(0, 100), expand = FALSE, clip = "off") +
  labs(
    title = "Fight length tracks weight - until it stops at the top",
    subtitle = "Share of standard three-round UFC bouts still going, minute by minute. The right edge is the share reaching the final bell.",
    x = "Minutes elapsed", y = "Share of bouts still going",
    caption = paste0(
      "Standard three-round bouts only, Mar 2010 - Mar 2026 (n = 5,837); 9 bouts labelled three-round but ending in round 5 were dropped as miscoded.\n",
      "The four women's divisions are also among the five lightest, so gender and weight cannot be separated here.")
  ) +
  theme_bw(base_size = 13) +
  theme(legend.position = "none",
        plot.title = element_text(face = "bold", size = 16),
        plot.subtitle = element_text(colour = "grey30", size = 10.5),
        plot.caption = element_text(colour = "grey40", size = 7.5, hjust = 0),
        panel.grid.minor = element_blank(),
        panel.grid.major.x = element_blank(),
        panel.grid.major.y = element_line(colour = "grey92"),
        plot.margin = margin(10, 250, 10, 10))

ggsave("graph1_survival.png", g1, width = 13.2, height = 6.6, dpi = 200)

