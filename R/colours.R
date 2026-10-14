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

  vect_palette <- as.character(dat[[colour_column]])
  names(vect_palette) <- dat[[class_column]]

  return(vect_palette)
}


#' Plot a palette as a tile chart (internal helper)
#'
#' Rows are plotted in the order they appear in `dat`, first row at the top.
#' @noRd
plot_geco_palette <- function(dat, name_column, hex_column, title, y_label,
                              text_size = 3, axis_text_size = 8) {
  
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
    labs(title = title, x = "", y = y_label) +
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
#' @param view if TRUE, plots the ecosystem colours with the hex codes.
#' @inheritParams geco_efg_data
#'
#' @return a named vector of hex codes for the Global Ecosystems Atlas ecosystem colour
#'   palette. It includes the `NODATA` and `NOTREF` classes, both white.
#'
#' @importFrom ggplot2 ggplot geom_tile geom_text scale_fill_identity labs theme_bw theme element_text element_blank aes
#' @importFrom rlang .data
#'
#' @export
#' @examples
#' geco_efg()
#' geco_efg("efg_code")
geco_efg <- function(naming_column = c("efg", "efg_name", "efg_code", "efg_pixel_value"),
                     view = FALSE,
                     version = NULL) {

  naming_column <- rlang::arg_match(naming_column)
  check_bool(view)

  dat <- geco_efg_data(version = version)
  vect <- make_palette_vector(dat, naming_column, "efg_hex_code")

  if (view) {
    plot_geco_palette(dat, naming_column, "efg_hex_code",
                      title = "Global Ecosystems Atlas ecosystem colours",
                      y_label = "Ecosystems",
                      text_size = 1, axis_text_size = 4)
  }

  return(vect)
}



#' Get the Global Ecosystems Atlas biome colour palette
#'
#' @param naming_column A character with the name of the column in the biome
#'   dataframe that contains the class names to become the names of the vector. The
#'   options are `"biome"`, `"biome_name"`, `"biome_code"` or `"biome_pixel_value"`.
#' @param view if TRUE, plots the biome colours with the hex codes.
#' @inheritParams geco_efg_data
#'
#' @return a named vector of hex codes for the Global Ecosystems Atlas biome colour
#'   palette. It includes the `NODATA` and `NOTREF` classes, both white.
#'
#' @importFrom ggplot2 ggplot geom_tile geom_text scale_fill_identity labs theme_bw theme element_text element_blank aes
#' @importFrom rlang .data
#'
#' @export
#' @examples
#' geco_biome()
#' geco_biome("biome_code")
geco_biome <- function(naming_column = c("biome", "biome_name", "biome_code", "biome_pixel_value"),
                       view = FALSE,
                       version = NULL) {
  
  naming_column <- rlang::arg_match(naming_column)
  check_bool(view)
  
  dat <- geco_biome_data(version = version)
  vect <- make_palette_vector(dat, naming_column, "biome_hex_code")
  
  if (view) {
    plot_geco_palette(dat, naming_column, "biome_hex_code",
                      title = "Global Ecosystems Atlas biome colours",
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
#' @inheritParams geco_efg_data
#'
#' @return a named vector of hex codes for the Global Ecosystems Atlas realm colour
#'   palette. It includes the `NODATA` and `NOTREF` classes, both white.
#'
#' @importFrom ggplot2 ggplot geom_tile geom_text scale_fill_identity labs theme_bw theme element_text element_blank aes
#' @importFrom rlang .data
#'
#' @export
#' @examples
#' geco_realm()
#' geco_realm("realm_code")
geco_realm <- function(naming_column = c("realm", "realm_name", "realm_code", "realm_pixel_value"),
                       view = FALSE,
                       version = NULL) {
  
  naming_column <- rlang::arg_match(naming_column)
  check_bool(view)
  
  dat <- geco_realm_data(version = version)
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