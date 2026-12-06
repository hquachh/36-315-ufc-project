# ===========================================================================
# GRAPH 2 (Weeks 8-14, Labs 8 + 9) - clustered heat map of timing profiles
# ===========================================================================
leaf_order <- rownames(sig)[hc$order]

heat <- profile |>
  select(weight_class, n, pct_r1, pct_r2, pct_r3_stop, pct_dist) |>
  pivot_longer(starts_with("pct_"), names_to = "bin", values_to = "pct") |>
  mutate(
    bin = factor(bin,
                 levels = c("pct_r1", "pct_r2", "pct_r3_stop", "pct_dist"),
                 labels = c("Finished in\nround 1", "Finished in\nround 2",
                            "Finished in\nround 3", "Went the\ndistance")),
    row = factor(weight_class, levels = leaf_order),
    row_lab = paste0(weight_class, "  (n = ", format(n, big.mark = ",", trim = TRUE), ")"))

row_labs <- heat |> distinct(row, row_lab) |> arrange(row) |> pull(row_lab)

g2_heat <- ggplot(heat, aes(x = bin, y = row, fill = pct)) +
  geom_tile(colour = "white", linewidth = 1.1) +
  # printed value in every cell: colour becomes a redundant channel, not the
  # sole encoding, so low within-column contrast stops mattering
  geom_text(aes(label = sprintf("%.1f%%", pct),
                colour = pct > 38), size = 3.9, fontface = "bold") +
  scale_fill_viridis_c(option = "mako", direction = -1, begin = 0.12, end = 0.95,
                       name = "Share of the division's bouts",
                       limits = c(0, 70), breaks = seq(0, 70, 10),
                       labels = function(x) paste0(x, "%")) +
  scale_colour_manual(values = c(`TRUE` = "white", `FALSE` = "grey10"), guide = "none") +
  scale_y_discrete(labels = row_labs) +
  scale_x_discrete(position = "top") +
  labs(x = NULL, y = NULL) +
  guides(fill = guide_colourbar(barwidth = 13, barheight = 0.5, title.position = "top")) +
  theme_minimal(base_size = 12) +
  theme(axis.text.x.top = element_text(face = "bold", size = 10.5, lineheight = 0.95),
        axis.text.y = element_text(size = 10.5),
        panel.grid = element_blank(),
        legend.position = "bottom",
        legend.margin = margin(0, 0, 0, 0),
        legend.box.spacing = unit(6, "pt"),
        legend.title = element_text(size = 9.5, colour = "grey30"),
        plot.margin = margin(5, 5, 5, 0))

# ---- dendrogram, drawn alongside (row order IS the clustering) ----
dd <- dendextend::as.ggdend(as.dendrogram(hc))
g2_dend <- ggplot(dd$segments) +
  geom_segment(aes(x = y, y = x, xend = yend, yend = xend),
               colour = "grey35", linewidth = 0.5) +
  scale_x_reverse(expand = expansion(mult = c(0.02, 0))) +
  scale_y_continuous(limits = c(0.5, 11.5), expand = c(0, 0)) +
  labs(x = NULL, y = NULL) +
  theme_void() +
  theme(plot.margin = margin(30, 0, 22, 5))

g2 <- (g2_dend | g2_heat) + plot_layout(widths = c(1, 5.2)) +
  plot_annotation(
    title = "Three fight-length profiles, and one division that refuses to pick a side",
    subtitle = "Divisions clustered on their timing signature alone. Rows ordered by the dendrogram; each row sums to 100%.",
    caption = paste0(
      "Standard three-round bouts only, Mar 2010 - Mar 2026 (n = 5,837). Complete-linkage clustering on scaled Euclidean distance.\n",
      "Bins are timing-only: a bout's finishing method is deliberately not used. Rows are compositional, so the four columns are not independent.\n",
      "Across 4 feature sets x 3 linkages, {Light Heavyweight, Heavyweight} and {Women's Strawweight, Women's Flyweight} hold in 12 of 12; Middleweight moves."),
    theme = theme(
      plot.title = element_text(face = "bold", size = 15.5),
      plot.subtitle = element_text(colour = "grey30", size = 10.5),
      plot.caption = element_text(colour = "grey40", size = 7.5, hjust = 0)))

ggsave("graph2_heatmap.png", g2, width = 11, height = 5.5, dpi = 200)
