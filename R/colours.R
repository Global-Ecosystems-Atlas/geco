#' Turn information in a dataframe into a named vector
#' @description The function takes two columns from a dataframe and creates a named vector for use as a column palette
#'
#' @param dat A dataframe containing the class column and the colour column
#' @param class_column A character with the name of the column in the dataframe that contains the class names to become the names of the vector
#' @param colour_column A character with the name of the column in the dataframe that contains the colour hex codes to become the values of the vector
#'
#' @return A named vector
#' @export
#'
#' @examples
#' df <- data.frame(class = c("A", "B", "C"),
#' colour = c("#FF0000", "#00FF00", "#0000FF"))
#' make_palette_vector(dat = df,
#' class_column = "class",
#' colour_column = "colour")
make_palette_vector <- function(dat, class_column, colour_column){

  # Add a check the class column and the colour column are names of columns in the dataframe

  vect_palette <- as.character(dat[[colour_column]])
  names(vect_palette) <- dat[[class_column]]

  return(vect_palette)
}


# Codes of the two classes that are not part of the typology
geco_special_codes <- c("NODATA", "NOTREF")


#' Check biome or realm codes (internal)
#' @param valid The codes that are allowed.
#' @noRd
check_geco_codes <- function(x, valid, arg = rlang::caller_arg(x), call = rlang::caller_env()) {
  if (is.null(x)) {
    return(invisible(x))
  }

  if (!is.character(x) || length(x) == 0 || anyNA(x)) {
    cli::cli_abort(
      c(
        "{.arg {arg}} must be a character vector of class codes.",
        "x" = "You supplied a {.cls {class(x)}} of length {length(x)}.",
        "i" = "Valid codes are {.val {valid}}."
      ),
      call = call
    )
  }

  unknown <- setdiff(x, valid)
  if (length(unknown) > 0) {
    cli::cli_abort(
      c(
        "{.arg {arg}} contains codes that are not in the typology.",
        "x" = "Unknown: {.val {unknown}}.",
        "i" = "Valid codes are {.val {valid}}."
      ),
      call = call
    )
  }

  invisible(x)
}


#' Get the data for one level, optionally subset by biome or realm (internal)
#'
#' Subsetting uses the look up table. NODATA and NOTREF belong to no biome or
#' realm, so they are always dropped when `biome` or `realm` is set.
#' @param level One of "efg", "biome", "realm".
#' @noRd
geco_palette_data <- function(level, version, biome = NULL, realm = NULL,
                              include_special = TRUE, call = rlang::caller_env()) {

  check_bool(include_special, call = call)

  dat <- geco_table(level, version = version, base_url = geco_default_base_url, call = call)
  code_column <- paste0(level, "_code")

  if (!is.null(biome) || !is.null(realm)) {
    lookup <- geco_table("lookup", version = version, base_url = geco_default_base_url, call = call)

    check_geco_codes(biome, setdiff(unique(lookup$biome_code), geco_special_codes),
                     arg = "biome", call = call)
    check_geco_codes(realm, setdiff(unique(lookup$realm_code), geco_special_codes),
                     arg = "realm", call = call)

    in_subset <- rep(TRUE, nrow(lookup))
    if (!is.null(biome)) in_subset <- in_subset & lookup$biome_code %in% biome
    if (!is.null(realm)) in_subset <- in_subset & lookup$realm_code %in% realm

    dat <- dat[dat[[code_column]] %in% lookup[[code_column]][in_subset], , drop = FALSE]
  } else if (!include_special) {
    dat <- dat[!dat[[code_column]] %in% geco_special_codes, , drop = FALSE]
  }

  if (nrow(dat) == 0) {
    cli::cli_abort(
      c(
        "No classes match the requested {.arg biome} and {.arg realm}.",
        "i" = "Check that the biome belongs to the realm."
      ),
      call = call
    )
  }

  dat
}


#' Describe a biome or realm subset for a plot subtitle (internal)
#' @noRd
describe_geco_subset <- function(biome = NULL, realm = NULL) {
  parts <- c(
    if (!is.null(biome)) paste0("biome: ", paste(biome, collapse = ", ")),
    if (!is.null(realm)) paste0("realm: ", paste(realm, collapse = ", "))
  )

  if (length(parts) == 0) NULL else paste(parts, collapse = "; ")
}


#' Plot a palette as a tile chart (internal helper)
#'
#' Rows are plotted in the order they appear in `dat`, first row at the top.
#' @noRd
plot_geco_palette <- function(dat, name_column, hex_column, title, y_label,
                              subtitle = NULL, text_size = 3, axis_text_size = 8) {

  names_chr <- as.character(dat[[name_column]])
  plot_data <- data.frame(
    name = factor(names_chr, levels = rev(unique(names_chr))),
    hex_code = dat[[hex_column]],
    x = 1
  )

  p <- ggplot(plot_data, aes(x = .data$x, y = .data$name, fill = .data$hex_code)) +
    geom_tile() +
    geom_text(aes(label = .data$hex_code), colour = "black", size = text_size) +
    scale_fill_identity() +
    labs(title = title, subtitle = subtitle, x = "", y = y_label) +
    theme_bw() +
    theme(axis.text.y = element_text(size = axis_text_size),
          axis.text.x = element_blank(),
          axis.title.x = element_blank(),
          axis.ticks.x = element_blank())

  print(p)
  invisible(p)
}


#' Get the Global Ecosystems Atlas ecosystem colour palette
#'
#' @param naming_column A character with the name of the column in the ecosystems
#'   dataframe that contains the class names to become the names of the vector. The
#'   options are `"efg"`, `"efg_name"`, `"efg_code"` or `"efg_pixel_value"`.
#' @param view if TRUE, plots the ecosystem colours with the hex codes. If `biome`
#'   or `realm` is set, only those ecosystems are plotted.
#' @param biome `NULL` (all biomes, the default) or a character vector of biome
#'   codes, for example `"T1"`, to return only the ecosystems in those biomes. See
#'   `geco_biome("biome_code")` for the codes.
#' @param realm `NULL` (all realms, the default) or a character vector of realm
#'   codes, for example `"T"`, to return only the ecosystems in those realms. If both
#'   `biome` and `realm` are set, an ecosystem must be in both.
#' @param include_special If `TRUE` (the default), the `NODATA` and `NOTREF`
#'   classes are included. They belong to no biome or realm, so they are always
#'   dropped when `biome` or `realm` is set.
#' @inheritParams geco_efg_data
#'
#' @return a named vector of hex codes for the Global Ecosystems Atlas ecosystem colour
#'   palette. Unless dropped with `include_special` or by subsetting, it includes the
#'   `NODATA` and `NOTREF` classes, both white.
#'
#' @importFrom ggplot2 ggplot geom_tile geom_text scale_fill_identity labs theme_bw theme element_text element_blank aes
#' @importFrom rlang .data
#'
#' @export
#' @examples
#' geco_efg()
#' geco_efg("efg_code")
#'
#' # Only the ecosystems of one biome, or of one realm
#' geco_efg("efg_code", biome = "T1")
#' geco_efg("efg_code", realm = "T")
#'
#' # Without the NODATA and NOTREF classes
#' geco_efg("efg_code", include_special = FALSE) |> head()
geco_efg <- function(naming_column = c("efg", "efg_name", "efg_code", "efg_pixel_value"),
                     view = FALSE,
                     biome = NULL,
                     realm = NULL,
                     include_special = TRUE,
                     version = NULL) {

  naming_column <- rlang::arg_match(naming_column)
  check_bool(view)

  dat <- geco_palette_data("efg", version = version, biome = biome, realm = realm,
                           include_special = include_special)
  vect <- make_palette_vector(dat, naming_column, "efg_hex_code")

  if (view) {
    many_classes <- nrow(dat) > 40
    plot_geco_palette(dat, naming_column, "efg_hex_code",
                      title = "Global Ecosystems Atlas ecosystem colours",
                      subtitle = describe_geco_subset(biome, realm),
                      y_label = "Ecosystem Functional Groups (EFGs)",
                      text_size = if (many_classes) 1 else 3,
                      axis_text_size = if (many_classes) 4 else 8)
  }

  return(vect)
}


#' Get the Global Ecosystems Atlas biome colour palette
#'
#' @param naming_column A character with the name of the column in the biome
#'   dataframe that contains the class names to become the names of the vector. The
#'   options are `"biome"`, `"biome_name"`, `"biome_code"` or `"biome_pixel_value"`.
#' @param view if TRUE, plots the biome colours with the hex codes. If `realm` is
#'   set, only those biomes are plotted.
#' @param realm `NULL` (all realms, the default) or a character vector of realm
#'   codes, for example `"T"`, to return only the biomes in those realms. See
#'   `geco_realm("realm_code")` for the codes.
#' @inheritParams geco_efg
#'
#' @return a named vector of hex codes for the Global Ecosystems Atlas biome colour
#'   palette. Unless dropped with `include_special` or by subsetting, it includes the
#'   `NODATA` and `NOTREF` classes, both white.
#'
#' @importFrom ggplot2 ggplot geom_tile geom_text scale_fill_identity labs theme_bw theme element_text element_blank aes
#' @importFrom rlang .data
#'
#' @export
#' @examples
#' geco_biome()
#' geco_biome("biome_code")
#'
#' # Only the biomes of one realm
#' geco_biome("biome_code", realm = "T")
geco_biome <- function(naming_column = c("biome", "biome_name", "biome_code", "biome_pixel_value"),
                       view = FALSE,
                       realm = NULL,
                       include_special = TRUE,
                       version = NULL) {

  naming_column <- rlang::arg_match(naming_column)
  check_bool(view)

  dat <- geco_palette_data("biome", version = version, realm = realm,
                           include_special = include_special)
  vect <- make_palette_vector(dat, naming_column, "biome_hex_code")

  if (view) {
    plot_geco_palette(dat, naming_column, "biome_hex_code",
                      title = "Global Ecosystems Atlas biome colours",
                      subtitle = describe_geco_subset(realm = realm),
                      y_label = "Biomes")
  }

  return(vect)
}


#' Get the Global Ecosystems Atlas realm colour palette
#'
#' @param naming_column A character with the name of the column in the realm
#'   dataframe that contains the class names to become the names of the vector. The
#'   options are `"realm"`, `"realm_name"`, `"realm_code"` or `"realm_pixel_value"`.
#' @param view if TRUE, plots the realm colours with the hex codes.
#' @inheritParams geco_efg
#'
#' @return a named vector of hex codes for the Global Ecosystems Atlas realm colour
#'   palette. Unless dropped with `include_special`, it includes the `NODATA` and
#'   `NOTREF` classes, both white.
#'
#' @importFrom ggplot2 ggplot geom_tile geom_text scale_fill_identity labs theme_bw theme element_text element_blank aes
#' @importFrom rlang .data
#'
#' @export
#' @examples
#' geco_realm()
#' geco_realm("realm_code", include_special = FALSE)
geco_realm <- function(naming_column = c("realm", "realm_name", "realm_code", "realm_pixel_value"),
                       view = FALSE,
                       include_special = TRUE,
                       version = NULL) {

  naming_column <- rlang::arg_match(naming_column)
  check_bool(view)

  dat <- geco_palette_data("realm", version = version, include_special = include_special)
  vect <- make_palette_vector(dat, naming_column, "realm_hex_code")

  if (view) {
    plot_geco_palette(dat, naming_column, "realm_hex_code",
                      title = "Global Ecosystems Atlas realm colours",
                      y_label = "Realms",
                      text_size = 4, axis_text_size = 10)
  }

  return(vect)
}


#' Setup colour palette for ggplot2
#'
#' @param naming_column A character with the name of the column in the ecosystems
#'   dataframe that contains the class names to become the names of the vector. The
#'   options are `"efg"`, `"efg_name"`, `"efg_code"` or `"efg_pixel_value"`.
#'   `"efg_pixel_value"` only works if the plotted variable is a factor or character,
#'   not an integer.
#' @inheritParams geco_efg_data
#'
#' @param ... additional arguments to pass to scale_colour_manual
#'
#' @return A ggplot2 discrete colour scale.
#'
#' @importFrom ggplot2 scale_colour_manual
#'
#' @export
#' @examples
#' dat <- data.frame(efg = c("T1.1 Tropical/Subtropical lowland rainforests",
#' "T1.2 Tropical/Subtropical dry forests and thickets",
#' "T1.3 Tropical/Subtropical montane rainforests"),
#' code = c('T1.1', 'T1.2', 'T1.3'),
#' x = c(1, 2, 3),
#' y = c(1, 2, 3))
#'
#' library(ggplot2)
#' ggplot(dat, aes(x = x, y = y, colour = efg)) +
#' geom_point() +
#' scale_colour_efg()
#'
#' ggplot(dat, aes(x = x, y = y, colour = code)) +
#' geom_point() +
#' scale_colour_efg(naming_column = "efg_code")
scale_colour_efg <- function(..., naming_column = "efg", version = NULL){

  scale_colour_manual(..., values = geco_efg(naming_column, version = version))

}

#' @rdname scale_colour_efg
#' @export
scale_color_efg <- scale_colour_efg


#' Setup biome colour palette for ggplot2
#'
#' @param naming_column A character with the name of the column in the biome
#'   dataframe that contains the class names to become the names of the vector. The
#'   options are `"biome"`, `"biome_name"`, `"biome_code"` or `"biome_pixel_value"`.
#'   `"biome_pixel_value"` only works if the plotted variable is a factor or character,
#'   not an integer.
#' @inheritParams geco_efg_data
#'
#' @param ... additional arguments to pass to scale_colour_manual
#'
#' @return A ggplot2 discrete colour scale.
#'
#' @importFrom ggplot2 scale_colour_manual
#'
#' @export
#' @examples
#' dat <- data.frame(biome_code = c("T1", "T2", "T3", "M1"),
#'                   x = 1:4, y = 1:4)
#'
#' library(ggplot2)
#' ggplot(dat, aes(x = x, y = y, colour = biome_code)) +
#'   geom_point(size = 4) +
#'   scale_colour_biome(naming_column = "biome_code")
scale_colour_biome <- function(..., naming_column = "biome", version = NULL) {

  scale_colour_manual(..., values = geco_biome(naming_column, version = version))

}

#' @rdname scale_colour_biome
#' @export
scale_color_biome <- scale_colour_biome


#' Setup realm colour palette for ggplot2
#'
#' @param naming_column A character with the name of the column in the realm
#'   dataframe that contains the class names to become the names of the vector. The
#'   options are `"realm"`, `"realm_name"`, `"realm_code"` or `"realm_pixel_value"`.
#'   `"realm_pixel_value"` only works if the plotted variable is a factor or character,
#'   not an integer.
#' @inheritParams geco_efg_data
#'
#' @param ... additional arguments to pass to scale_colour_manual
#'
#' @return A ggplot2 discrete colour scale.
#'
#' @importFrom ggplot2 scale_colour_manual
#'
#' @export
#' @examples
#' dat <- data.frame(realm_code = c("T", "F", "M", "TF"),
#'                   x = 1:4, y = 1:4)
#'
#' library(ggplot2)
#' ggplot(dat, aes(x = x, y = y, colour = realm_code)) +
#'   geom_point(size = 4) +
#'   scale_colour_realm(naming_column = "realm_code")
scale_colour_realm <- function(..., naming_column = "realm", version = NULL) {

  scale_colour_manual(..., values = geco_realm(naming_column, version = version))

}

#' @rdname scale_colour_realm
#' @export
scale_color_realm <- scale_colour_realm


#' Setup ecosystem fill palette for ggplot2
#'
#' The fill version of [scale_colour_efg()], for bars, areas, polygons and tiles.
#'
#' @inheritParams scale_colour_efg
#' @param ... additional arguments to pass to scale_fill_manual
#'
#' @return A ggplot2 discrete fill scale.
#'
#' @importFrom ggplot2 scale_fill_manual
#'
#' @export
#' @examples
#' dat <- data.frame(efg_code = c("T1.1", "T1.2", "M1.1"), n = c(3, 5, 2))
#'
#' library(ggplot2)
#' ggplot(dat, aes(x = efg_code, y = n, fill = efg_code)) +
#'   geom_col() +
#'   scale_fill_efg(naming_column = "efg_code")
scale_fill_efg <- function(..., naming_column = "efg", version = NULL) {

  scale_fill_manual(..., values = geco_efg(naming_column, version = version))

}


#' Setup biome fill palette for ggplot2
#'
#' The fill version of [scale_colour_biome()], for bars, areas, polygons and tiles.
#'
#' @inheritParams scale_colour_biome
#' @param ... additional arguments to pass to scale_fill_manual
#'
#' @return A ggplot2 discrete fill scale.
#'
#' @importFrom ggplot2 scale_fill_manual
#'
#' @export
#' @examples
#' dat <- data.frame(biome_code = c("T1", "T4", "M1"), n = c(3, 5, 2))
#'
#' library(ggplot2)
#' ggplot(dat, aes(x = biome_code, y = n, fill = biome_code)) +
#'   geom_col() +
#'   scale_fill_biome(naming_column = "biome_code")
scale_fill_biome <- function(..., naming_column = "biome", version = NULL) {

  scale_fill_manual(..., values = geco_biome(naming_column, version = version))

}


#' Setup realm fill palette for ggplot2
#'
#' The fill version of [scale_colour_realm()], for bars, areas, polygons and tiles.
#'
#' @inheritParams scale_colour_realm
#' @param ... additional arguments to pass to scale_fill_manual
#'
#' @return A ggplot2 discrete fill scale.
#'
#' @importFrom ggplot2 scale_fill_manual
#'
#' @export
#' @examples
#' dat <- data.frame(realm_code = c("T", "F", "M"), n = c(3, 5, 2))
#'
#' library(ggplot2)
#' ggplot(dat, aes(x = realm_code, y = n, fill = realm_code)) +
#'   geom_col() +
#'   scale_fill_realm(naming_column = "realm_code")
scale_fill_realm <- function(..., naming_column = "realm", version = NULL) {

  scale_fill_manual(..., values = geco_realm(naming_column, version = version))

}
