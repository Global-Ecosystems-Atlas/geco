# Columns that can be translated from. Hex codes are not included because
# several classes share a colour, so a hex code does not identify one class.
geco_translate_from <- c(
  "efg", "efg_name", "efg_code", "efg_pixel_value",
  "biome", "biome_name", "biome_code", "biome_pixel_value",
  "realm", "realm_name", "realm_code", "realm_pixel_value"
)

# Columns that can be translated to
geco_translate_to <- c(
  geco_translate_from,
  "efg_hex_code", "biome_hex_code", "realm_hex_code"
)

# Larger numbers are finer levels of the typology
geco_level_rank <- c(realm = 1L, biome = 2L, efg = 3L)


#' Translate between class names, codes, pixel values and colours
#'
#' @description Converts a vector of class identifiers from one form to another, for
#'   example EFG pixel values to EFG codes, EFG codes to the biome they belong to, or
#'   pixel values to hex colours. The result has the same length and order as `x`, so
#'   it can be used directly in `mutate()` or as a plain vector.
#'
#' @details Translation goes from a level of the typology to the same level or a
#'   coarser one: EFG to EFG, biome or realm; biome to biome or realm; realm to realm.
#'   Going from a coarser to a finer level is not possible, because one biome contains
#'   several EFGs and the answer would not be unique. Hex codes can be a `to` but not a
#'   `from`, because some classes share a colour.
#'
#'   The special classes `NODATA` (pixel value 0) and `NOTREF` (pixel value 255) are
#'   translated like any other class.
#'
#'   Matching is exact. A character `x` of digits (for example `"1"`) matches a pixel
#'   value of `1`.
#'
#' @param x An atomic vector (character, numeric or factor) of values to translate.
#'   `NA` values return `NA`.
#' @param from,to Character with the name of the column to translate from and to. One
#'   of `"efg"`, `"efg_name"`, `"efg_code"` or `"efg_pixel_value"`, or the same with
#'   `biome` or `realm` as the prefix. `to` can also be `"efg_hex_code"`,
#'   `"biome_hex_code"` or `"realm_hex_code"`.
#' @param unmatched What to do when a value of `x` is not found in `from`: `"warn"`
#'   (the default) returns `NA` with a warning that lists some of the values, `"na"`
#'   returns `NA` silently, and `"error"` stops.
#' @inheritParams geco_efg_data
#'
#' @return A vector the same length as `x`. It is an integer vector when `to` is a
#'   pixel value and a character vector otherwise.
#' @export
#' @examples
#' # Pixel values to EFG codes
#' geco_translate(c(1, 2, 3), from = "efg_pixel_value", to = "efg_code")
#'
#' # EFG code to the biome and realm it belongs to
#' geco_translate(c("T1.1", "M1.1"), "efg_code", "biome_name")
#' geco_translate(c("T1.1", "M1.1"), "efg_code", "realm_code")
#'
#' # Biome to realm
#' geco_translate(c("T1", "M1"), "biome_code", "realm_code")
#'
#' # Pixel values to colours
#' geco_translate(c(1, 120), "efg_pixel_value", "efg_hex_code")
#'
#' # Add a column to a data frame
#' dat <- data.frame(pixel = c(1, 2, 120))
#' dat$efg_code <- geco_translate(dat$pixel, "efg_pixel_value", "efg_code")
#' dat
geco_translate <- function(x, from, to, version = NULL,
                           unmatched = c("warn", "na", "error")) {

  if (is.null(x) || !is.atomic(x)) {
    cli::cli_abort(c(
      "{.arg x} must be an atomic vector.",
      "x" = "You supplied a {.cls {class(x)}}."
    ))
  }

  from <- rlang::arg_match(from, geco_translate_from)
  to <- rlang::arg_match(to, geco_translate_to)
  unmatched <- rlang::arg_match(unmatched)

  level_from <- sub("_.*$", "", from)
  level_to <- sub("_.*$", "", to)

  if (geco_level_rank[[level_from]] < geco_level_rank[[level_to]]) {
    cli::cli_abort(c(
      "Can't translate from {.val {from}} to {.val {to}}.",
      "x" = "{.val {level_from}} is a coarser level than {.val {level_to}}, so one value can match several classes.",
      "i" = "{.arg to} must be at the same level as {.arg from}, or a coarser one (efg, then biome, then realm)."
    ))
  }

  lookup <- geco_table("lookup", version = version, base_url = geco_default_base_url)

  if (endsWith(to, "_hex_code")) {
    palette <- geco_table(level_to, version = version, base_url = geco_default_base_url)
    code_column <- paste0(level_to, "_code")
    lookup[[to]] <- palette[[to]][match(lookup[[code_column]], palette[[code_column]])]
  }

  idx <- match(x, lookup[[from]])
  not_found <- is.na(idx) & !is.na(x)

  if (any(not_found) && unmatched != "na") {
    bad <- unique(as.character(x[not_found]))
    shown <- bad[seq_len(min(length(bad), 5L))]
    msg <- c(
      "Some values of {.arg x} are not in {.val {from}}.",
      "x" = "Unmatched ({length(bad)} distinct): {.val {shown}}.",
      "i" = "Use {.code unmatched = \"na\"} to return {.code NA} without a warning."
    )

    if (unmatched == "error") {
      cli::cli_abort(msg)
    } else {
      cli::cli_warn(msg)
    }
  }

  lookup[[to]][idx]
}
