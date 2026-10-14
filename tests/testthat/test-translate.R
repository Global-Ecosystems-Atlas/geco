test_that("geco_translate() translates a vector and keeps its length and order", {
  expect_identical(
    geco_translate(c(1, 2, 3), "efg_pixel_value", "efg_code"),
    c("T1.1", "T1.2", "T1.3")
  )

  # Order and repeats are kept
  expect_identical(
    geco_translate(c(3, 1, 1), "efg_pixel_value", "efg_code"),
    c("T1.3", "T1.1", "T1.1")
  )
})

test_that("geco_translate() translates between the forms of one level", {
  expect_identical(geco_translate("T1.1", "efg_code", "efg_pixel_value"), 1L)
  expect_identical(geco_translate("T1.1", "efg_code", "efg_name"), "Tropical/Subtropical lowland rainforests")
  expect_identical(
    geco_translate("T1.1 Tropical/Subtropical lowland rainforests", "efg", "efg_code"),
    "T1.1"
  )
  expect_identical(geco_translate("T1", "biome_code", "biome_pixel_value"), 1L)
  expect_identical(geco_translate("M", "realm_code", "realm_pixel_value"), 8L)
})

test_that("geco_translate() goes from finer to coarser levels", {
  expect_identical(geco_translate(c("T1.1", "M1.1"), "efg_code", "biome_code"), c("T1", "M1"))
  expect_identical(geco_translate(c("T1.1", "M1.1"), "efg_code", "realm_code"), c("T", "M"))
  expect_identical(geco_translate(c(1, 120), "efg_pixel_value", "biome_pixel_value"), c(1L, 18L))
  expect_identical(geco_translate(c(1, 120), "efg_pixel_value", "realm_pixel_value"), c(1L, 8L))
  expect_identical(geco_translate(c("T1", "M1"), "biome_code", "realm_code"), c("T", "M"))
})

test_that("geco_translate() returns hex colours", {
  expect_identical(geco_translate(1, "efg_pixel_value", "efg_hex_code"), "#32A06B")
  expect_identical(geco_translate("M1.1", "efg_code", "efg_hex_code"), "#F1EBFF")
  expect_identical(geco_translate("T1", "biome_code", "biome_hex_code"), "#008452")

  # Same colours as the palette functions
  codes <- c("T1.1", "M1.1")
  expect_identical(
    geco_translate(codes, "efg_code", "efg_hex_code"),
    unname(geco_efg("efg_code")[codes])
  )
})

test_that("geco_translate() translates the special classes", {
  expect_identical(
    geco_translate(c(0, 255), "efg_pixel_value", "efg_code"),
    c("NODATA", "NOTREF")
  )
  expect_identical(geco_translate(0, "efg_pixel_value", "biome_code"), "NODATA")
})

test_that("geco_translate() accepts factors and character pixel values", {
  expect_identical(geco_translate(factor("T1.1"), "efg_code", "efg_pixel_value"), 1L)
  expect_identical(geco_translate("1", "efg_pixel_value", "efg_code"), "T1.1")
})

test_that("geco_translate() handles NA and zero-length input", {
  expect_no_warning(res <- geco_translate(c(1, NA), "efg_pixel_value", "efg_code"))
  expect_identical(res, c("T1.1", NA_character_))

  expect_identical(geco_translate(character(0), "efg_code", "efg_pixel_value"), integer(0))
})

test_that("geco_translate() with from = to returns the matched values", {
  expect_identical(geco_translate("T1.1", "efg_code", "efg_code"), "T1.1")
})

test_that("unmatched values warn, return NA or stop as requested", {
  expect_warning(
    res <- geco_translate(c(1, 999), "efg_pixel_value", "efg_code"),
    "not in"
  )
  expect_identical(res, c("T1.1", NA_character_))

  expect_no_warning(
    res <- geco_translate(c(1, 999), "efg_pixel_value", "efg_code", unmatched = "na")
  )
  expect_identical(res, c("T1.1", NA_character_))

  expect_error(
    geco_translate(c(1, 999), "efg_pixel_value", "efg_code", unmatched = "error"),
    "not in"
  )
})

test_that("geco_translate() uses the pinned version", {
  newest <- utils::tail(geco_versions(), 1)

  expect_identical(
    geco_translate(c(1, 2), "efg_pixel_value", "efg_code", version = newest),
    geco_translate(c(1, 2), "efg_pixel_value", "efg_code")
  )
})

test_that("geco_translate() checks its arguments", {
  # Coarser to finer is not unique
  expect_error(geco_translate("T", "realm_code", "biome_code"), "coarser")
  expect_error(geco_translate("T1", "biome_code", "efg_code"), "coarser")

  # Hex codes cannot be translated from
  expect_error(geco_translate("#32A06B", "efg_hex_code", "efg_code"), class = "rlang_error")

  # Unknown columns and options
  expect_error(geco_translate(1, "pixel", "efg_code"), class = "rlang_error")
  expect_error(geco_translate(1, "efg_pixel_value", "efg_rgb_code"), class = "rlang_error")
  expect_error(
    geco_translate(1, "efg_pixel_value", "efg_code", unmatched = "ignore"),
    class = "rlang_error"
  )

  # x
  expect_error(geco_translate(NULL, "efg_code", "efg_pixel_value"), "atomic vector")
  expect_error(geco_translate(list(1), "efg_code", "efg_pixel_value"), "atomic vector")
})
