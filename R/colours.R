#' Global Ecosystems Atlas brand colours
#'
#' There hues used as the Global Ecosystems Atlas brand hues, in six different shades. The darkest (shade = 100) colours are the defaults, with the lighter shades to use as secondary colours.
geco_palettes <- list(geco_brand_100 = c("#75780f", '#002947', "#360305"),
                       geco_brand_75 = c("#9E9E4B", "#495D72", "#783431"),
                       geco_brand_60 = c("#BDBD57", "#668091", "#A34D4A"),
                       geco_brand_45 = c("#DAD670", "#8E9CA7", "#BD756E"),
                       geco_brand_35 = c("#F0ED94", "#AEB8C1", "#D88C85"),
                       geco_brand_20 = c("#FDFFBD", "#D1D6D9", "#EDB8B4"),
                       geco_brand_5  = c("#FFFFE1", "#F2F2F2", "#FFF1E8"))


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


#' Get the Global Ecosystems Atlas brand colours
#'
#' @param shade Shade of the colour where 100 is the darkest and 5 is the lightest. The options are 5, 20, 35, 45, 60, 75, or 100
#' @param view if TRUE, plots the brand colour in various shades with the hex codes.
#' @param colour A character with the name of the colour to return. The options are "Green", "Blue", or "Maroon". If NULL, it will return all three colours for the specified shade.
#' @return A vector of hex codes for the Global Ecosystems Atlas brand colours
#' @importFrom ggplot2 ggplot geom_tile geom_text aes scale_fill_identity theme_bw labs
#' @export
#' @examples
#' geco_brand()
#' geco_brand(20)
#' geco_brand(view = TRUE)
geco_brand <- function(shade = 100, colour = NULL, view = FALSE){

  if (view) {
    dat <- data.frame(hex_code = unlist(geco_palettes),
                      shade = rep(c(100, 75, 60, 45, 35, 20, 5), each = 3),
                      colour = rep(c("Green", "Blue", "Maroon"), times = 7))
    text_col <- ifelse(dat$shade %in% c(100, 75, 60), "white", "black")
    shade_levels <- unique(dat$shade)
    p <- ggplot(dat, aes(x = colour, y = factor(shade, levels = shade_levels), fill = hex_code)) +
      geom_tile() +
      geom_text(aes(label = hex_code), colour = text_col, size = 3) +
      scale_fill_identity() +
      labs(title = "Global Ecosystems Atlas Brand Colours",
           x = "",
           y = "Shade") +
      theme_bw()
    print(p)
  }

  if (!shade %in% c(5, 20, 35, 45, 60, 75, 100)) stop("Shade must be one of 5, 20, 35, 45, 60, 75, or 100")

  output_pal <- geco_palettes[[paste0("geco_brand_", shade)]]
  # names(output_pal) <- c('Green', 'Blue', 'Maroon')

  if (!any(colour %in% c("Green", "Blue", "Maroon") || is.null(colour))) stop("Colour must be one of 'Green', 'Blue', or 'Maroon' to return one colour, or NULL to return all three")

  if(!is.null(colour)){
    if(colour %in% c("Green", "Blue", "Maroon")){
      idx <- switch(colour,
                    "Green" = 1,
                    "Blue" = 2,
                    "Maroon" = 3)
      output_pal <- output_pal[idx]

    }
  }
  return(output_pal)

}

#' Get the Global Ecosystems Atlas ecosystem colour palette
#'
#' @param naming_column A character with the name of the column in the ecosystems dataframe that contains the class names to become the names of the vector. The options are "EFG", "EFG_Name", or "EFG_Code"
#' @param view if TRUE, plots the ecosystem colours with the hex codes.
#'
#' @return a named vector of hex codes for the Global Ecosystems Atlas ecosystem colour palette
#'
#' @importFrom ggplot2 ggplot geom_tile geom_text scale_fill_identity labs theme_bw theme element_text element_blank aes
#'
#' @export
#' @examples
#' geco_ecosystem()
#' geco_ecosystem("EFG_Code")
geco_ecosystem <- function(naming_column = "EFG", view = FALSE){

  if(!naming_column %in% c("EFG", "EFG_Name", "EFG_Code", "PixelValue")) stop("Naming column must be one of 'EFG', 'EFG_Name', or 'EFG_Code'")

  dat <- geco_ecosystem_data()
  vect <- make_palette_vector(dat, naming_column, "HexCode")


  if (view) {
    dat2 <- data.frame(name = dat[, {{ naming_column }}],
                       hex_code = dat[, "HexCode"],
                       x = 1)

    ggplot(dat2, aes(x = x, y = name, fill = hex_code)) +
      geom_tile() +
      geom_text(aes(label = hex_code), colour = "black", size = 1) +
      scale_fill_identity() +
      labs(title = "Global Ecosystems Atlas ecosystem colours",
           x = "",
           y = "Ecosystems") +
      theme_bw() +
      theme(axis.text.y = element_text(size = 4),
            axis.text.x = element_blank(),
            axis.title.x = element_blank(),
            axis.ticks.x = element_blank())
  }


  return(vect)
}


#' Setup colour palette for ggplot2
#'
#' @param naming_column A character with the name of the column in the ecosystems dataframe that contains the class names to become the names of the vector. The options are "EFG", "EFG_Name", or "EFG_Code"
#'
#' @param ... additional arguments to pass to scale_colour_manual
#'
#' @importFrom ggplot2 scale_colour_manual
#'
#' @export
#' @examples
#' dat <- data.frame(EFG = c("T1.1 Tropical/Subtropical lowland rainforests",
#' "T1.2 Tropical/Subtropical dry forests and thickets",
#' "T1.3 Tropical/Subtropical montane rainforests"),
#' code = c('T1.1', 'T1.2', 'T1.3'),
#' x = c(1, 2, 3),
#' y = c(1, 2, 3))
#'
#' library(ggplot2)
#' ggplot(dat, aes(x = x, y = y, colour = EFG)) +
#' geom_point() +
#' scale_colour_ecosystem()
#'
#' ggplot(dat, aes(x = x, y = y, colour = code)) +
#' geom_point() +
#' scale_colour_ecosystem(naming_column = "EFG_Code")
scale_colour_ecosystem <- function(..., naming_column = "EFG"){

  scale_colour_manual(..., values = geco_ecosystem(naming_column))

}
