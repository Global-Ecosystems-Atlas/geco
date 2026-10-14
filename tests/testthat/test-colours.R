test_that("geco_efg returns a named vector", {
  result <- geco_efg()
  expect_true(is.vector(result))
  expect_true(!is.null(names(result)))
})

test_that("geco_efg_data returns a dataframe",
          {
  result <- geco_efg_data()
  expect_true(is.data.frame(result))
          })

test_that("Example from make_palette_vector works", {
  result <- make_palette_vector(dat = data.frame(class = c("A", "B", "C"),
  colour = c("#FF0000", "#00FF00", "#0000FF")),
  class_column = "class",
  colour_column = "colour")
  expect_equal(result, c("A" = "#FF0000", "B" = "#00FF00", "C" = "#0000FF"))
})


# Palette vectors --------------------------------------------------------

test_that("palette functions return named character vectors of hex codes", {
  for (level in c("efg", "biome", "realm")) {
    pal <- get(paste0("geco_", level))()
    dat <- get(paste0("geco_", level, "_data"))()

    expect_type(pal, "character")
    expect_length(pal, nrow(dat))
    expect_true(all(grepl("^#[0-9A-Fa-f]{6}$", pal)), info = level)
    expect_false(anyNA(names(pal)), info = level)
  }
})

test_that("naming_column sets the names of the vector", {
  for (level in c("efg", "biome", "realm")) {
    fn <- get(paste0("geco_", level))
    dat <- get(paste0("geco_", level, "_data"))()

    for (suffix in c("", "_name", "_code", "_pixel_value")) {
      col <- paste0(level, suffix)
      expect_identical(names(fn(col)), as.character(dat[[col]]), info = col)
    }
  }
})

test_that("NODATA and NOTREF are white in every palette", {
  expect_identical(unname(geco_efg("efg_code")[c("NODATA", "NOTREF")]), c("#FFFFFF", "#FFFFFF"))
  expect_identical(unname(geco_biome("biome_code")[c("NODATA", "NOTREF")]), c("#FFFFFF", "#FFFFFF"))
  expect_identical(unname(geco_realm("realm_code")[c("NODATA", "NOTREF")]), c("#FFFFFF", "#FFFFFF"))
})

test_that("a pinned bundled version gives the same result as the default", {
  newest <- utils::tail(geco_versions(), 1)

  expect_identical(geco_efg(version = newest), geco_efg())
  expect_identical(geco_biome(version = newest), geco_biome())
  expect_identical(geco_realm(version = newest), geco_realm())
})


# Dropping the special classes -------------------------------------------

test_that("include_special = FALSE drops NODATA and NOTREF", {
  efg <- geco_efg("efg_code", include_special = FALSE)
  biome <- geco_biome("biome_code", include_special = FALSE)
  realm <- geco_realm("realm_code", include_special = FALSE)

  expect_length(efg, 110)
  expect_length(biome, 25)
  expect_length(realm, 10)

  for (pal in list(efg, biome, realm)) {
    expect_false(any(c("NODATA", "NOTREF") %in% names(pal)))
  }
})

test_that("include_special must be TRUE or FALSE", {
  expect_error(geco_efg(include_special = NA), "TRUE")
  expect_error(geco_biome(include_special = "no"), "TRUE")
  expect_error(geco_realm(include_special = 1), "TRUE")
})


# Subsetting by biome or realm -------------------------------------------

test_that("geco_efg() can be subset by biome", {
  pal <- geco_efg("efg_code", biome = "T1")

  expect_identical(names(pal), c("T1.1", "T1.2", "T1.3", "T1.4"))
  expect_identical(pal, geco_efg("efg_code")[names(pal)])

  expect_length(geco_efg("efg_code", biome = c("T1", "T2")), 10)
})

test_that("geco_efg() can be subset by realm", {
  pal <- geco_efg("efg_code", realm = "T")

  expect_length(pal, 34)
  expect_true(all(grepl("^T[0-9]", names(pal))))
})

test_that("biome and realm together keep the EFGs in both", {
  expect_length(geco_efg("efg_code", biome = c("T1", "T2"), realm = "T"), 10)
  expect_length(geco_efg("efg_code", biome = "TF1", realm = c("T", "TF")), 7)
})

test_that("geco_biome() can be subset by realm", {
  expect_identical(names(geco_biome("biome_code", realm = "T")), paste0("T", 1:7))
  expect_identical(names(geco_biome("biome_code", realm = "TF")), "TF1")
})

test_that("subsetting drops NODATA and NOTREF even when include_special = TRUE", {
  efg <- geco_efg("efg_code", realm = "T", include_special = TRUE)
  biome <- geco_biome("biome_code", realm = "T", include_special = TRUE)

  expect_false(any(c("NODATA", "NOTREF") %in% names(efg)))
  expect_false(any(c("NODATA", "NOTREF") %in% names(biome)))
})

test_that("subsetting uses the pinned version", {
  newest <- utils::tail(geco_versions(), 1)

  expect_identical(
    geco_efg("efg_code", biome = "T1", version = newest),
    geco_efg("efg_code", biome = "T1")
  )
})

test_that("invalid or impossible subsets are errors", {
  expect_error(geco_efg(biome = "ZZ"), "not in the typology")
  expect_error(geco_efg(realm = "NODATA"), "not in the typology")
  expect_error(geco_efg(biome = 1), "character vector")
  expect_error(geco_biome(realm = c("T", NA)), "character vector")
  expect_error(geco_efg(biome = "T1", realm = "M"), "No classes match")
})


# Errors -----------------------------------------------------------------

test_that("an invalid naming_column is an error", {
  expect_error(geco_efg("EFG"), class = "rlang_error")
  expect_error(geco_biome("efg"), class = "rlang_error")
  expect_error(geco_realm("biome_code"), class = "rlang_error")
})

test_that("view must be TRUE or FALSE", {
  expect_error(geco_efg(view = "yes"), "TRUE")
  expect_error(geco_biome(view = NA), "TRUE")
  expect_error(geco_realm(view = c(TRUE, FALSE)), "TRUE")
})


# Plots ------------------------------------------------------------------

test_that("view = TRUE draws a plot and still returns the vector", {
  grDevices::pdf(NULL)
  on.exit(grDevices::dev.off())

  expect_no_error(result <- geco_biome(view = TRUE))
  expect_identical(result, geco_biome())

  expect_no_error(geco_realm(view = TRUE))
})

test_that("view = TRUE plots only the subset and returns the subset", {
  grDevices::pdf(NULL)
  on.exit(grDevices::dev.off())

  expect_no_error(result <- geco_efg("efg_code", biome = "T1", view = TRUE))
  expect_identical(result, geco_efg("efg_code", biome = "T1"))

  expect_no_error(geco_biome(realm = "T", view = TRUE))
})


# ggplot2 scales ---------------------------------------------------------

test_that("scale functions return ggplot2 colour scales", {
  expect_s3_class(scale_colour_efg(), "Scale")
  expect_s3_class(scale_colour_biome(), "Scale")
  expect_s3_class(scale_colour_realm(), "Scale")
})

test_that("scale functions colour points with the palette colours", {
  # EFG, by name
  dat <- data.frame(
    efg = c("T1.1 Tropical/Subtropical lowland rainforests",
            "T1.2 Tropical/Subtropical dry forests and thickets"),
    x = 1:2, y = 1:2
  )
  p <- ggplot2::ggplot(dat, ggplot2::aes(x, y, colour = efg)) +
    ggplot2::geom_point() +
    scale_colour_efg()
  expect_identical(
    ggplot2::layer_data(p)$colour,
    unname(geco_efg()[dat$efg])
  )

  # EFG, by code
  dat_code <- data.frame(efg_code = c("T1.1", "M1.1"), x = 1:2, y = 1:2)
  p <- ggplot2::ggplot(dat_code, ggplot2::aes(x, y, colour = efg_code)) +
    ggplot2::geom_point() +
    scale_colour_efg(naming_column = "efg_code")
  expect_identical(
    ggplot2::layer_data(p)$colour,
    unname(geco_efg("efg_code")[dat_code$efg_code])
  )

  # Biome, by code
  dat_biome <- data.frame(biome_code = c("T1", "T4", "M1"), x = 1:3, y = 1:3)
  p <- ggplot2::ggplot(dat_biome, ggplot2::aes(x, y, colour = biome_code)) +
    ggplot2::geom_point() +
    scale_colour_biome(naming_column = "biome_code")
  expect_identical(
    ggplot2::layer_data(p)$colour,
    unname(geco_biome("biome_code")[dat_biome$biome_code])
  )

  # Realm, by code
  dat_realm <- data.frame(realm_code = c("T", "F", "M"), x = 1:3, y = 1:3)
  p <- ggplot2::ggplot(dat_realm, ggplot2::aes(x, y, colour = realm_code)) +
    ggplot2::geom_point() +
    scale_colour_realm(naming_column = "realm_code")
  expect_identical(
    ggplot2::layer_data(p)$colour,
    unname(geco_realm("realm_code")[dat_realm$realm_code])
  )
})

test_that("pixel values work as a discrete scale when converted to a factor", {
  dat <- data.frame(realm_pixel_value = c(1L, 2L, 7L), x = 1:3, y = 1:3)
  p <- ggplot2::ggplot(dat, ggplot2::aes(x, y, colour = factor(realm_pixel_value))) +
    ggplot2::geom_point() +
    scale_colour_realm(naming_column = "realm_pixel_value")

  expect_identical(
    ggplot2::layer_data(p)$colour,
    unname(geco_realm("realm_pixel_value")[as.character(dat$realm_pixel_value)])
  )
})

test_that("scale functions check naming_column", {
  expect_error(scale_colour_efg(naming_column = "EFG"), class = "rlang_error")
  expect_error(scale_colour_biome(naming_column = "realm"), class = "rlang_error")
})

test_that("fill scale functions return ggplot2 fill scales", {
  expect_s3_class(scale_fill_efg(), "Scale")
  expect_s3_class(scale_fill_biome(), "Scale")
  expect_s3_class(scale_fill_realm(), "Scale")
})

test_that("fill scales fill bars with the palette colours", {
  # The bar order in the layer data can differ from the data order, so compare
  # the sets of colours
  dat_efg <- data.frame(efg_code = c("T1.1", "T1.2", "M1.1"), n = c(3, 5, 2))
  p <- ggplot2::ggplot(dat_efg, ggplot2::aes(efg_code, n, fill = efg_code)) +
    ggplot2::geom_col() +
    scale_fill_efg(naming_column = "efg_code")
  expect_setequal(
    ggplot2::layer_data(p)$fill,
    unname(geco_efg("efg_code")[dat_efg$efg_code])
  )

  dat_biome <- data.frame(biome_code = c("T1", "T4", "M1"), n = c(3, 5, 2))
  p <- ggplot2::ggplot(dat_biome, ggplot2::aes(biome_code, n, fill = biome_code)) +
    ggplot2::geom_col() +
    scale_fill_biome(naming_column = "biome_code")
  expect_setequal(
    ggplot2::layer_data(p)$fill,
    unname(geco_biome("biome_code")[dat_biome$biome_code])
  )

  dat_realm <- data.frame(realm_code = c("T", "F", "M"), n = c(3, 5, 2))
  p <- ggplot2::ggplot(dat_realm, ggplot2::aes(realm_code, n, fill = realm_code)) +
    ggplot2::geom_col() +
    scale_fill_realm(naming_column = "realm_code")
  expect_setequal(
    ggplot2::layer_data(p)$fill,
    unname(geco_realm("realm_code")[dat_realm$realm_code])
  )
})

test_that("fill scales check naming_column", {
  expect_error(scale_fill_efg(naming_column = "EFG"), class = "rlang_error")
  expect_error(scale_fill_realm(naming_column = "biome"), class = "rlang_error")
})


# US spelling ------------------------------------------------------------

test_that("scale_color_*() are the same as scale_colour_*()", {
  expect_identical(scale_color_efg, scale_colour_efg)
  expect_identical(scale_color_biome, scale_colour_biome)
  expect_identical(scale_color_realm, scale_colour_realm)
})


# US spelling aliases ----------------------------------------------------

test_that("the color spelling is an alias of the colour scales", {
  expect_identical(scale_color_efg, scale_colour_efg)
  expect_identical(scale_color_biome, scale_colour_biome)
  expect_identical(scale_color_realm, scale_colour_realm)
})
