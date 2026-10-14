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
