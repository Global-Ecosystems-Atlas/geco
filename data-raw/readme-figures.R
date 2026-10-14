# Build the palette images shown in README.Rmd.
# Run from the package root:  source("data-raw/readme-figures.R")
# Output: PNG files in man/figures/. Commit them, because the README links to them.

library(tidyverse)
devtools::load_all()

fig_dir <- "man/figures"
dir.create(fig_dir, showWarnings = FALSE, recursive = TRUE)

# Save the plot drawn by a call with `view = TRUE`
save_view <- function(file, width, height, expr) {
  grDevices::png(file.path(fig_dir, file), width = width, height = height, res = 120)
  on.exit(grDevices::dev.off())
  invisible(expr)
}


# Classes ----------------------------------------------------------------

save_view("palette-efg.png", 1000, 2400, geco_efg(view = TRUE))
save_view("palette-biome.png", 900, 800, geco_biome(view = TRUE))
save_view("palette-realm.png", 900, 450, geco_realm(view = TRUE))


# Colour ramps -----------------------------------------------------------

ramp_names <- c("blue", "purple", "green", "orange")

ramp_data <- ramp_names |>
  map(\(name) tibble(
    ramp = factor(name, levels = rev(ramp_names)),
    step = 1:9,
    colour = geco_ramp(name, n = 9)
  )) |>
  list_rbind()

p_ramps <- ggplot(ramp_data, aes(step, ramp, fill = colour)) +
  geom_tile(colour = "white", linewidth = 1) +
  scale_fill_identity() +
  labs(title = "Colour ramps", subtitle = "Use them using geco_{name}(n) or geco_ramp({name}, n)", x = NULL, y = NULL) +
  theme_minimal() +
  theme(panel.grid = element_blank(), axis.text.x = element_blank())

ggsave(file.path(fig_dir, "palette-ramps.png"), p_ramps, width = 7, height = 2.5, dpi = 120)


# Discrete palette -------------------------------------------------------

discrete_pal <- geco_discrete(10, naming_column = "efg_code")

discrete_data <- tibble(
  position = 1:10,
  code = names(discrete_pal),
  colour = unname(discrete_pal),
  # white text on dark tiles, black on light ones
  label_colour = if_else(
    map_dbl(colour, \(x) sum(grDevices::col2rgb(x) * c(0.299, 0.587, 0.114))) < 140,
    "white", "black"
  )
)

p_discrete <- ggplot(discrete_data, aes(position, 1, fill = colour)) +
  geom_tile(colour = "white", linewidth = 1) +
 # geom_text(aes(label = code, colour = label_colour), size = 3) +
  scale_fill_identity() +
  scale_colour_identity() +
  scale_x_continuous(breaks = 1:10) +
  labs(title = "Discrete palette", x = "n", y = NULL) +
  theme_minimal() +
  theme(panel.grid = element_blank(), axis.text.y = element_blank())

ggsave(file.path(fig_dir, "palette-discrete.png"), p_discrete, width = 8, height = 2, dpi = 120)
