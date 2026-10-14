test_that("geco_coltab() returns a table of values and colour levels", {
  for (level in c("efg", "biome", "realm")) {
    tab <- geco_coltab(level)

    expect_s3_class(tab, "data.frame")
    expect_named(tab, c("value", "red", "green", "blue", "alpha"))
    expect_identical(nrow(tab), nrow(get(paste0("geco_", level, "_data"))()))

    for (column in names(tab)) {
      expect_type(tab[[column]], "integer")
    }
    expect_false(anyNA(tab), info = level)
    expect_false(anyDuplicated(tab$value) > 0, info = level)
    expect_false(is.unsorted(tab$value), info = level)
    expect_true(all(unlist(tab[c("red", "green", "blue", "alpha")]) %in% 0:255), info = level)
  }
})

test_that("geco_coltab() has the colours of the palette", {
  tab <- geco_coltab("efg")

  # NODATA is white and opaque
  expect_identical(
    unlist(tab[tab$value == 0, ], use.names = FALSE),
    c(0L, 255L, 255L, 255L, 255L)
  )

  # T1.1 has pixel value 1 and the colour #32A06B
  expect_identical(
    unlist(tab[tab$value == 1, c("red", "green", "blue")], use.names = FALSE),
    c(50L, 160L, 107L)
  )
})

test_that("geco_coltab() agrees with the rgb codes in the data", {
  for (level in c("efg", "biome", "realm")) {
    tab <- geco_coltab(level)
    dat <- get(paste0("geco_", level, "_data"))()

    rgb <- do.call(rbind, lapply(strsplit(dat[[paste0(level, "_rgb_code")]], ",", fixed = TRUE), as.integer))

    expect_identical(tab$value, dat[[paste0(level, "_pixel_value")]])
    expect_equal(unname(as.matrix(tab[c("red", "green", "blue")])), unname(rgb), info = level)
  }
})

test_that("geco_coltab() can drop the special classes", {
  tab <- geco_coltab("efg", include_special = FALSE)

  expect_identical(nrow(tab), 110L)
  expect_false(any(c(0L, 255L) %in% tab$value))

  expect_identical(nrow(geco_coltab("biome", include_special = FALSE)), 25L)
  expect_identical(nrow(geco_coltab("realm", include_special = FALSE)), 10L)
})

test_that("geco_coltab() checks its arguments", {
  expect_error(geco_coltab("class"), class = "rlang_error")
  expect_error(geco_coltab("efg", include_special = NA), "TRUE")
})

test_that("geco_coltab() uses the pinned version", {
  newest <- utils::tail(geco_versions(), 1)

  expect_identical(geco_coltab("efg", version = newest), geco_coltab("efg"))
})
