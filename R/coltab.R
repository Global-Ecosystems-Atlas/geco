#' Get a colour table for a pixel value raster
#'
#' @description Returns the Global Ecosystems Atlas colours as a table of pixel
#'   values and red, green, blue and alpha levels (0 to 255). This is the form
#'   that raster and GIS software use to colour a raster of pixel values, so a
#'   raster of EFGs, biomes or realms is drawn with the Atlas colours.
#'
#'   `geco` does not depend on any raster package. The table is a plain data
#'   frame that you pass to the one you use.
#'
#' @details With the terra package, set the table on a raster like this:
#'
#' ```r
#' library(terra)
#' r <- rast("efg_map.tif")
#' coltab(r) <- geco_coltab("efg")
#' plot(r)
#' ```
#'
#' `NODATA` and `NOTREF` are white and fully opaque. Set `alpha` to 0 on those rows
#' to make them transparent.
#'
#' @param level One of `"efg"`, `"biome"` or `"realm"`: which level of the
#'   typology the raster values are pixel values of.
#' @param include_special If `TRUE` (the default), the rows for `NODATA` (pixel value
#'   0) and `NOTREF` (pixel value 255) are included, so those pixels are coloured too.
#' @inheritParams geco_efg_data
#'
#' @return A data frame with one row per class and the integer columns `value`
#'   (the pixel value), `red`, `green`, `blue` and `alpha`.
#' @export
#' @examples
#' geco_coltab("efg") |> head()
#' geco_coltab("realm", include_special = FALSE)
geco_coltab <- function(level = c("efg", "biome", "realm"),
                        include_special = TRUE,
                        version = NULL) {

  level <- rlang::arg_match(level)

  dat <- geco_palette_data(level, version = version, include_special = include_special)
  hex <- dat[[paste0(level, "_hex_code")]]

  data.frame(
    value = dat[[paste0(level, "_pixel_value")]],
    red = strtoi(substr(hex, 2, 3), base = 16L),
    green = strtoi(substr(hex, 4, 5), base = 16L),
    blue = strtoi(substr(hex, 6, 7), base = 16L),
    alpha = 255L
  )
}
