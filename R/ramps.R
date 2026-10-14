# Colour ramps built from the colours of Global Ecosystem Typology classes.
# Each ramp runs between two EFG colours, so it stays tied to the Atlas palette.

geco_ramp_ends <- list(
  blue = c("M3.1", "M3.7"),
  purple = c("M1.9", "M1.1"),
  green = c("F1.7", "F1.1"),
  orange = c("T4.4", "T4.1")
)

#' Colour ramps from Global Ecosystems Atlas colours
#'
#' @description Continuous colour ramps that run between the colours of two
#'   EFGs, so they match the colours used on Atlas maps. Each returns `n`
#'   colours as a character vector of hex codes.
#'
#'   | Ramp | From | To |
#'   |------|------|----|
#'   | blue | M3.1 (`#1B7693`) | M3.7 (`#DBF7FF`) |
#'   | purple | M1.9 (`#5653A6`) | M1.1 (`#F1EBFF`) |
#'   | green | F1.7 (`#2D7763`) | F1.1 (`#C4FFBE`) |
#'   | orange | T4.4 (`#FF6B00`) | T4.1 (`#FFD21C`) |
#'
#'   Colours are interpolated in CIE Lab space, so the steps look even.
#'   The first colour is always exactly the start of the ramp and the last
#'   colour exactly the end, so `n = 2` returns the two EFG colours.
#'
#' @param n Number of colours to return: a single whole number, at least 1.
#' @param reverse If `TRUE`, the ramp runs from its last colour to its first.
#' @param palette One of `"blue"`, `"purple"`, `"green"` or `"orange"`.
#' @inheritParams geco_efg_data
#'
#' @return A character vector of `n` hex colours (`#RRGGBB`).
#' @export
#' @examples
#' geco_blue(5)
#' geco_purple(5, reverse = TRUE)
#' geco_ramp("green", 7)
#'
#' # Show a ramp
#' scales_show <- function(x) plot(seq_along(x), rep(1, length(x)), col = x,
#'                              pch = 15, cex = 4, axes = FALSE, xlab = "", ylab = "")
#' scales_show(geco_orange(9))
geco_ramp <- function(palette = c("blue", "purple", "green", "orange"),
                      n,
                      reverse = FALSE,
                      version = NULL) {

  palette <- rlang::arg_match(palette)
  check_ramp_n(n)
  check_bool(reverse)

  ends <- geco_efg("efg_code", version = version)[geco_ramp_ends[[palette]]]
  ends <- unname(ends)
  if (reverse) ends <- rev(ends)

  if (n == 1) {
    return(ends[[1]])
  }

  ramp <- grDevices::colorRampPalette(ends, space = "Lab")(n)

  # The Lab round trip can shift a channel by one level, so set the ends exactly
  ramp[c(1, n)] <- ends
  ramp
}

#' @rdname geco_ramp
#' @export
geco_blue <- function(n, reverse = FALSE, version = NULL) {
  geco_ramp("blue", n, reverse = reverse, version = version)
}

#' @rdname geco_ramp
#' @export
geco_purple <- function(n, reverse = FALSE, version = NULL) {
  geco_ramp("purple", n, reverse = reverse, version = version)
}

#' @rdname geco_ramp
#' @export
geco_green <- function(n, reverse = FALSE, version = NULL) {
  geco_ramp("green", n, reverse = reverse, version = version)
}

#' @rdname geco_ramp
#' @export
geco_orange <- function(n, reverse = FALSE, version = NULL) {
  geco_ramp("orange", n, reverse = reverse, version = version)
}

check_ramp_n <- function(n, call = rlang::caller_env()) {
  if (!is.numeric(n) || length(n) != 1L || is.na(n) || n < 1 || n != round(n)) {
    cli::cli_abort(
      c(
        "{.arg n} must be a single whole number of at least 1.",
        "x" = "You supplied {.obj_type_friendly {n}}."
      ),
      call = call,
      class = "geco_error_ramp_n"
    )
  }
  invisible(n)
}


#' Continuous colour and fill scales from the Atlas colour ramps
#'
#' ggplot2 scales that colour a continuous variable with a colour ramp of
#' [geco_ramp()]. They are for numeric variables only. For discrete variables
#' use [scale_colour_geco_d()], and for classes of the typology use
#' [scale_colour_efg()] and its relatives.
#'
#' @param palette One of `"blue"`, `"purple"`, `"green"` or `"orange"`.
#' @param reverse If `TRUE`, the ramp runs from its last colour to its first.
#' @param ... Passed to `ggplot2::scale_colour_gradientn()` or
#'   `ggplot2::scale_fill_gradientn()`.
#' @inheritParams geco_efg_data
#'
#' @details The gradient runs between the two end colours of the ramp, and
#'   ggplot2 interpolates between them.
#'
#' @return A ggplot2 scale.
#' @name scale_geco_c
#' @examples
#' library(ggplot2)
#'
#' ggplot(faithfuld, aes(waiting, eruptions, fill = density)) +
#'   geom_raster() +
#'   scale_fill_geco_c("purple")
#'
#' ggplot(faithfuld, aes(waiting, eruptions, colour = density)) +
#'   geom_point() +
#'   scale_colour_geco_c("orange", reverse = TRUE)
NULL

#' @rdname scale_geco_c
#' @export
scale_colour_geco_c <- function(palette = c("blue", "purple", "green", "orange"),
                              reverse = FALSE,
                              ...,
                              version = NULL) {

  palette <- rlang::arg_match(palette)
  check_bool(reverse)

  ggplot2::scale_colour_gradientn(
    colours = geco_ramp(palette, 2, reverse = reverse, version = version),
    ...
  )
}

#' @rdname scale_geco_c
#' @export
scale_color_geco_c <- scale_colour_geco_c

#' @rdname scale_geco_c
#' @export
scale_fill_geco_c <- function(palette = c("blue", "purple", "green", "orange"),
                            reverse = FALSE,
                            ...,
                            version = NULL) {

  palette <- rlang::arg_match(palette)
  check_bool(reverse)

  ggplot2::scale_fill_gradientn(
    colours = geco_ramp(palette, 2, reverse = reverse, version = version),
    ...
  )
}
