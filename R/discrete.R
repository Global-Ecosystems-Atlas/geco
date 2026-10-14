# Discrete palettes: sets of EFG colours chosen to stay distinguishable for
# people with colour vision deficiency.
#
# Each palette is a character vector of EFG codes in nesting order: the first n
# codes are the best n-colour palette, so smaller palettes sit inside larger
# ones. To add a palette, add an element to this list; the functions and scales
# pick it up from the names.
#
# "distinct" was built by greedy selection (largest minimum CIEDE2000 distance
# under normal vision and simulated deuteranopia, protanopia and tritanopia).
# The distances depend on the colours in metadata version 1.0.0.
geco_discrete_palettes <- list(
  distinct = c("T5.5", "M1.4", "S1.2", "SM1.2", "M2.5",
               "T4.5", "TF1.4", "MT1.1", "T5.4", "T7.3")
)

#' Discrete colour palettes
#'
#' @description Returns the first `n` colours of a discrete palette made of EFG
#'   colours. The palettes are nested: the colours of a smaller palette are the
#'   first colours of a larger one, so adding a class never changes the colours
#'   already used.
#'
#'   The `"distinct"` palette (the only one so far, with up to 10 colours) was
#'   chosen so that its colours stay distinguishable under simulated
#'   deuteranopia, protanopia and tritanopia as well as normal vision. The
#'   colours are the most dissimilar of the Atlas colours, not guaranteed to be
#'   safe for everyone, and the last colours are closer together than the first.
#'   The selection depends on the colours in metadata version 1.0.0.
#'
#' @param n Number of colours: a single whole number from 1 to the size of the
#'   palette (10 for `"distinct"`).
#' @param palette Name of the discrete palette. Currently only `"distinct"`.
#' @param naming_column Column used to name the vector: one of `"efg"`,
#'   `"efg_name"`, `"efg_code"` or `"efg_pixel_value"`.
#' @param view If `TRUE`, draw the colours.
#' @inheritParams geco_efg_data
#'
#' @return A named character vector of `n` hex colours (`#RRGGBB`), in nesting
#'   order.
#' @export
#' @examples
#' geco_discrete(4)
#' geco_discrete(6, naming_column = "efg_code")
#' geco_discrete(10, view = TRUE)
geco_discrete <- function(n = 10,
                          palette = names(geco_discrete_palettes),
                          naming_column = c("efg", "efg_name", "efg_code", "efg_pixel_value"),
                          view = FALSE,
                          version = NULL) {

  palette <- rlang::arg_match(palette, names(geco_discrete_palettes))
  naming_column <- rlang::arg_match(naming_column)
  check_bool(view)

  codes <- geco_discrete_palettes[[palette]]
  check_discrete_n(n, max = length(codes), palette = palette)

  dat <- geco_palette_data("efg", version = version, include_special = FALSE)
  dat <- dat[match(codes[seq_len(n)], dat$efg_code), , drop = FALSE]
  vect <- make_palette_vector(dat, naming_column, "efg_hex_code")

  if (view) {
    plot_geco_palette(dat, naming_column, "efg_hex_code",
                      title = paste0("Global Ecosystems Atlas discrete palette: ", palette),
                      y_label = "Ecosystems")
  }

  vect
}

check_discrete_n <- function(n, max, palette, call = rlang::caller_env()) {
  if (!is.numeric(n) || length(n) != 1L || is.na(n) || n < 1 || n > max || n != round(n)) {
    cli::cli_abort(
      c(
        "{.arg n} must be a single whole number from 1 to {max}.",
        "x" = "You supplied {.obj_type_friendly {n}}.",
        "i" = "The {.val {palette}} palette has {max} colours."
      ),
      call = call,
      class = "geco_error_discrete_n"
    )
  }
  invisible(n)
}


#' Discrete colour and fill scales from the Atlas discrete palettes
#'
#' ggplot2 scales that colour a discrete variable with a discrete palette of
#' [geco_discrete()]. A variable with k levels gets the first k colours of the
#' palette, in level order, so the colours are stable if you add a level at the
#' end. Use a factor to control the level order.
#'
#' @param palette Name of the discrete palette. Currently only `"distinct"`.
#' @param ... Passed to `ggplot2::scale_colour_manual()` or
#'   `ggplot2::scale_fill_manual()`.
#' @inheritParams geco_efg_data
#'
#' @details A variable with more levels than the palette has colours gives the
#'   ggplot2 error about insufficient values. For classes of the typology, where
#'   each class keeps its own colour, use [scale_colour_efg()] and its relatives.
#'
#' @return A ggplot2 scale.
#' @name scale_geco_d
#' @examples
#' library(ggplot2)
#'
#' ggplot(mpg, aes(class, fill = class)) +
#'   geom_bar() +
#'   scale_fill_geco_d()
NULL

#' @rdname scale_geco_d
#' @importFrom ggplot2 scale_colour_manual
#' @export
scale_colour_geco_d <- function(palette = names(geco_discrete_palettes), ..., version = NULL) {

  palette <- rlang::arg_match(palette, names(geco_discrete_palettes))

  scale_colour_manual(
    ...,
    values = unname(geco_discrete(length(geco_discrete_palettes[[palette]]),
                                  palette = palette, version = version))
  )
}

#' @rdname scale_geco_d
#' @export
scale_color_geco_d <- scale_colour_geco_d

#' @rdname scale_geco_d
#' @importFrom ggplot2 scale_fill_manual
#' @export
scale_fill_geco_d <- function(palette = names(geco_discrete_palettes), ..., version = NULL) {

  palette <- rlang::arg_match(palette, names(geco_discrete_palettes))

  scale_fill_manual(
    ...,
    values = unname(geco_discrete(length(geco_discrete_palettes[[palette]]),
                                  palette = palette, version = version))
  )
}
