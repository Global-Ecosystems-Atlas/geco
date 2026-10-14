test_that("geco_versions() lists the bundled versions", {
  versions <- geco_versions()

  expect_type(versions, "character")
  expect_gte(length(versions), 1)
  expect_false(anyDuplicated(versions) > 0)
})

test_that("the default is the newest bundled version", {
  newest <- utils::tail(geco_versions(), 1)

  expect_identical(geco_efg_data(), geco_efg_data(version = newest))
  expect_identical(geco_biome_data(), geco_biome_data(version = newest))
  expect_identical(geco_realm_data(), geco_realm_data(version = newest))
  expect_identical(geco_lookup(), geco_lookup(version = newest))
})

test_that("bundled tables have the expected structure", {
  for (version in geco_versions()) {
    for (level in c("efg", "biome", "realm")) {
      dat <- get(paste0("geco_", level, "_data"))(version = version)

      expect_s3_class(dat, "data.frame")
      expected_cols <- c(level, paste0(level, c("_code", "_name", "_hex_code", "_rgb_code", "_pixel_value")))
      expect_true(all(expected_cols %in% names(dat)), info = paste(version, level))

      codes <- dat[[paste0(level, "_code")]]
      expect_false(anyDuplicated(codes) > 0, info = paste(version, level))
      expect_true(all(c("NODATA", "NOTREF") %in% codes), info = paste(version, level))
      expect_true(
        all(grepl("^#[0-9A-Fa-f]{6}$", dat[[paste0(level, "_hex_code")]])),
        info = paste(version, level)
      )
      expect_type(dat[[paste0(level, "_pixel_value")]], "integer")
    }
  }
})

test_that("the palette functions work offline from the bundled data", {
  pal <- geco_biome()

  expect_type(pal, "character")
  expect_named(pal)
  expect_identical(names(geco_biome("biome_code")), geco_biome_data()$biome_code)
})

test_that("version and base_url are validated", {
  expect_error(geco_efg_data(version = 1), "single non-empty string")
  expect_error(geco_efg_data(version = ""), "single non-empty string")
  expect_error(geco_efg_data(base_url = 1), "single non-empty string")
})

test_that("join_geco_tables() adds the pixel values and checks the key", {
  palette <- data.frame(x_code = c("a", "b"), x_hex_code = c("#000000", "#FFFFFF"))
  pixel_values <- data.frame(x_code = c("b", "a"), x_pixel_value = c(2L, 1L))

  out <- join_geco_tables(palette, pixel_values, key = "x_code")
  expect_identical(out$x_pixel_value, c(1L, 2L))
  expect_identical(out$x_code, c("a", "b"))

  expect_error(
    join_geco_tables(palette, pixel_values[1, ], key = "x_code"),
    "Can't match"
  )
})

test_that("bundled snapshots match the files on GitHub", {
  skip_on_cran()
  skip_if_offline()

  for (version in geco_versions()) {
    for (level in c("efg", "biome", "realm")) {
      expect_equal(
        get(paste0("geco_", level, "_data"))(version = version),
        download_geco_level(level, version, geco_default_base_url),
        info = paste(version, level)
      )
    }
    expect_equal(
      geco_lookup(version = version),
      download_geco_lookup(version, geco_default_base_url),
      info = version
    )
  }
})

test_that("a version that does not exist gives a clear error", {
  skip_on_cran()
  skip_if_offline()

  suppressWarnings(
    expect_error(geco_efg_data(version = "not_a_version"), "Could not read")
  )
})
