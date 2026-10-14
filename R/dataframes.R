# Base location of the Global Ecosystems Atlas metadata repository (raw files).
# Files live in <base_url>/<folder>/<version>/<file>, where <folder> is
# "colour_palettes" or "pixel_values" and <version> is "latest" or a release folder.
geco_default_base_url <- "https://raw.githubusercontent.com/Global-Ecosystems-Atlas/metadata/main"


#' Build the url of one metadata file
#' @noRd
geco_file_url <- function(base_url, folder, file, version) {
  paste(sub("/+$", "", base_url), folder, version, file, sep = "/")
}


#' Read one csv file from the metadata repository
#' @noRd
read_geco_csv <- function(url, call = rlang::caller_env()) {
  tryCatch(
    utils::read.csv(url, encoding = "UTF-8"),
    error = \(e) {
      cli::cli_abort(
        c(
          "Could not read {.url {url}}.",
          "i" = "Check your internet connection, {.arg version} and {.arg base_url}."
        ),
        parent = e,
        call = call
      )
    }
  )
}


#' Add the pixel value columns to a colour palette table
#'
#' Palette and pixel value files are separate since v1.0.0 of the metadata
#' files. Rows are matched on `key` (the `*_code` column), which must be unique
#' and present in both tables.
#' @noRd
join_geco_tables <- function(palette, pixel_values, key, call = rlang::caller_env()) {
  idx <- match(palette[[key]], pixel_values[[key]])

  if (anyNA(idx) || anyDuplicated(pixel_values[[key]]) > 0) {
    cli::cli_abort(
      c(
        "Can't match the colour palette to the pixel values.",
        "x" = "{.field {key}} must be unique and present in both files.",
        "i" = "The palette and pixel value files may be from different versions."
      ),
      call = call
    )
  }

  new_cols <- setdiff(names(pixel_values), names(palette))
  palette[new_cols] <- lapply(pixel_values[new_cols], \(x) x[idx])
  palette
}


#' Download the colour palette and pixel values for one level of the typology
#'
#' Used to build the bundled snapshots (data-raw/geco_snapshots.R) and when a
#' version is not bundled.
#' @param level One of "efg", "biome", "realm".
#' @noRd
download_geco_level <- function(level, version, base_url, call = rlang::caller_env()) {
  palette_url <- geco_file_url(
    base_url, "colour_palettes", paste0("gea_", level, "_colour_palette.csv"), version
  )
  pixel_url <- geco_file_url(
    base_url, "pixel_values", paste0("gea_", level, "_pixel_values.csv"), version
  )

  join_geco_tables(
    palette = read_geco_csv(palette_url, call = call),
    pixel_values = read_geco_csv(pixel_url, call = call),
    key = paste0(level, "_code"),
    call = call
  )
}


#' Download the look up table
#' @noRd
download_geco_lookup <- function(version, base_url, call = rlang::caller_env()) {
  read_geco_csv(
    geco_file_url(base_url, "pixel_values", "gea_all_pixel_values.csv", version),
    call = call
  )
}


#' Find the bundled snapshot for a version
#'
#' `geco_snapshots` is internal data (R/sysdata.rda) built by
#' data-raw/geco_snapshots.R. It is a list with one element per version, oldest
#' first, so the last element is the newest.
#'
#' @return The snapshot (a list of tables), or `NULL` if the files for `version`
#'   have to be downloaded: `"latest"`, or a version that is not bundled.
#' @noRd
get_geco_snapshot <- function(version) {
  if (is.null(version)) {
    return(geco_snapshots[[length(geco_snapshots)]])
  }
  if (identical(version, "latest")) {
    return(NULL)
  }
  geco_snapshots[[version]]
}


#' Get one table, from the bundled snapshot or from GitHub
#' @param table One of "efg", "biome", "realm", "lookup".
#' @noRd
geco_table <- function(table, version, base_url, call = rlang::caller_env()) {
  if (!is.null(version)) {
    check_string(version, call = call)
  }
  check_string(base_url, call = call)

  snapshot <- get_geco_snapshot(version)
  if (!is.null(snapshot)) {
    return(snapshot[[table]])
  }

  if (identical(version, "latest")) {
    cli::cli_inform(
      c("i" = "Downloading the latest files from GitHub. They may differ from the data bundled with {.pkg geco}."),
      .frequency = "once",
      .frequency_id = "geco_latest"
    )
  }

  if (identical(table, "lookup")) {
    download_geco_lookup(version, base_url, call = call)
  } else {
    download_geco_level(table, version, base_url, call = call)
  }
}


#' List the versions of the metadata files bundled with geco
#'
#' @description `geco` includes a snapshot of each released version of the Global
#'   Ecosystems Atlas colour palette and pixel value files, so the data functions
#'   work without an internet connection and give the same result for a given
#'   version of the package.
#'
#' @return A character vector of version folder names, oldest first. The last one
#'   is the default used by the other functions.
#' @export
#' @examples
#' geco_versions()
geco_versions <- function() {
  names(geco_snapshots)
}


#' Get the Global Ecosystems Atlas ecosystem dataframe
#'
#' @description Returns the ecosystem functional group (EFG) names, codes, colours and
#'   pixel values from the Global Ecosystem Typology, as used in the Global Ecosystems
#'   Atlas. The data come from the colour palette and pixel value files of the Atlas
#'   metadata repository, joined by `efg_code`.
#'
#' @param version `NULL`, or a character with the name of a version folder of the
#'   metadata repository, for example `"v1_0_0"` (note the underscores).
#'   * `NULL` (the default) uses the newest version bundled with the package. This
#'     works offline and gives the same result for a given version of `geco`.
#'   * `"latest"` downloads the most recent files from the metadata repository.
#'     This needs an internet connection and may differ from the bundled data.
#'   * Any other version folder name is read from the package if it is bundled
#'     (see [geco_versions()]), and downloaded otherwise.
#' @param base_url A character with the base url of the metadata repository. It is only
#'   used when files are downloaded. Files are read from
#'   `<base_url>/colour_palettes/<version>/` and `<base_url>/pixel_values/<version>/`.
#'   This is a backup argument in case the repository moves before the package is
#'   updated.
#'
#' @return A data frame with one row per EFG. Columns are `efg`, `efg_code`,
#'   `efg_name`, `efg_hex_code`, `efg_rgb_code`, `efg_pixel_value` and
#'   `standalone_efg`. Two non-EFG rows are included: `NODATA` (no data, pixel value 0)
#'   and `NOTREF` (not referable, pixel value 255).
#' @export
#' @examples
#' geco_efg_data()
#'
#' # A specific bundled version
#' geco_efg_data(version = geco_versions()[1])
geco_efg_data <- function(version = NULL, base_url = geco_default_base_url) {
  geco_table("efg", version = version, base_url = base_url)
}


#' Get the Global Ecosystems Atlas biome dataframe
#'
#' @description Returns the biome names, codes, colours and pixel values from the Global
#'   Ecosystem Typology, as used in the Global Ecosystems Atlas. The data come from the
#'   colour palette and pixel value files of the Atlas metadata repository, joined by
#'   `biome_code`.
#'
#' @inheritParams geco_efg_data
#'
#' @return A data frame with one row per biome. Columns are `biome`, `biome_code`,
#'   `biome_name`, `biome_hex_code`, `biome_rgb_code` and `biome_pixel_value`. The
#'   `NODATA` and `NOTREF` rows are included.
#' @export
#' @examples
#' geco_biome_data()
geco_biome_data <- function(version = NULL, base_url = geco_default_base_url) {
  geco_table("biome", version = version, base_url = base_url)
}


#' Get the Global Ecosystems Atlas realm dataframe
#'
#' @description Returns the realm names, codes, colours and pixel values from the Global
#'   Ecosystem Typology, as used in the Global Ecosystems Atlas. The data come from the
#'   colour palette and pixel value files of the Atlas metadata repository, joined by
#'   `realm_code`.
#'
#' @inheritParams geco_efg_data
#'
#' @return A data frame with one row per realm. Columns are `realm`, `realm_code`,
#'   `realm_name`, `realm_hex_code`, `realm_rgb_code` and `realm_pixel_value`. The
#'   `NODATA` and `NOTREF` rows are included.
#' @export
#' @examples
#' geco_realm_data()
geco_realm_data <- function(version = NULL, base_url = geco_default_base_url) {
  geco_table("realm", version = version, base_url = base_url)
}


#' Get the Global Ecosystems Atlas look up table
#'
#' @description Returns a data frame with the EFG, biome and realm names, codes and pixel
#'   values from the Global Ecosystem Typology and the Global Ecosystems Atlas. It
#'   contains no colours; see [geco_efg_data()], [geco_biome_data()] and
#'   [geco_realm_data()].
#'
#' @inheritParams geco_efg_data
#'
#' @return A data frame with one row per EFG, including the `NODATA` and `NOTREF` rows.
#'   Columns are `efg`, `efg_code`, `efg_name`, `efg_pixel_value`, the same four columns
#'   for `biome` and `realm`, and `standalone_efg`.
#' @export
#' @examples
#' geco_lookup()
geco_lookup <- function(version = NULL, base_url = geco_default_base_url) {
  geco_table("lookup", version = version, base_url = base_url)
}
