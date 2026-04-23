#' Get the Global Ecosystems Atlas ecosystem dataframe
#' @description This function returns a dataframe of the ecosystem data from the Global Ecosystems Atlas. It has the pixel values, the colours, ecosystem functional group name and code as per the Global Ecosystem Typology.
#' @param url The url to the ecosystems dataframe. If NULL, it will use the default url for the look up table in the Global Ecosystems Atlas metadata repository. The url must be a csv file with the same format as the default url. This is a backup argument incase the github url changes before we can update the package.
#' @return A dataframe
#' @importFrom utils read.csv
#' @export
#' @examples
#' geco_ecosystem_data()
geco_ecosystem_data <- function(url = NULL) {

  if (is.null(url)) {
    url <- "https://raw.github.com/Global-Ecosystems-Atlas/metadata/main/palettes/gea_efg_palette.csv"
  }

  if (!RCurl::url.exists(url)) {
    stop("Could not reach the URL. Check your internet connection or the URL.")
  }

  palette_df   <- read.csv(url)
  return(palette_df)
}

#' Get the Global Ecosystems Atlas biome dataframe
#' @description This function returns a dataframe of the biome data from the Global Ecosystems Atlas. It has the pixel values, the colours, the biome name and code as per the Global Ecosystem Typology.
#' @param url The url to the biome dataframe. If NULL, it will use the default url for the look up table in the Global Ecosystems Atlas metadata repository. The url must be a csv file with the same format as the default url. This is a backup argument incase the github url changes before we can update the package.
#' @return A dataframe
#' @export
#' @importFrom utils read.csv
#' @examples
#' geco_biome_data()
geco_biome_data <- function(url = NULL) {

  if (is.null(url)) {
    url <- "https://raw.github.com/Global-Ecosystems-Atlas/metadata/main/palettes/gea_biome_palette.csv"
  }

  if (!RCurl::url.exists(url)) {
    stop("Could not reach the URL. Check your internet connection or the URL.")
  }

  palette_df <- read.csv(url)
  return(palette_df)
}


#' Get the Global Ecosystems Atlas realm dataframe
#' @description This function returns a dataframe of the realm data from the Global Ecosystems Atlas. It has the pixel values, the colours, the realm name and code as per the Global Ecosystem Typology.
#' @param url The url to the realm dataframe. If NULL, it will use the default url for the look up table in the Global Ecosystems Atlas metadata repository. The url must be a csv file with the same format as the default url. This is a backup argument incase the github url changes before we can update the package.
#' @return A dataframe
#' @export
#' @importFrom utils read.csv
#' @examples
#' geco_realm_data()
geco_realm_data <- function(url = NULL) {

  if (is.null(url)) {
    url <- "https://raw.github.com/Global-Ecosystems-Atlas/metadata/main/palettes/gea_realm_palette.csv"
  }

  if (!RCurl::url.exists(url)) {
    stop("Could not reach the URL. Check your internet connection or the URL.")
  }

  palette_df <- read.csv(url)
  return(palette_df)
}

#' Get the Global Ecosystems Atlas look up table
#' @description This function returns a dataframe with all the ecosystem functional groups, biomes, realms and pixel values from the Global Ecosystems Typology and Global Ecosystems Atlas.
#' @param url The url to the look up table. If NULL, it will use the default url for the look up table in the Global Ecosystems Atlas metadata repository at https://raw.github.com/Global-Ecosystems-Atlas/metadata/main/pixel-values/all_pixelvalues.csv. The url must be a csv file with the same format as the default url. This is a backup argument incase the github url changes before we can update the package.
#' @return A dataframe
#' @export
#' @importFrom utils read.csv
#' @examples
#' geco_lookup()
geco_lookup <- function(url = NULL) {

  if (is.null(url)) {
    url <- "https://raw.github.com/Global-Ecosystems-Atlas/metadata/main/pixel-values/all_pixelvalues.csv"
  }

  if (!RCurl::url.exists(url)) {
    stop("Could not reach the URL. Check your internet connection or the URL.")
  }

  lookup <- read.csv(url)
  return(lookup)
}
