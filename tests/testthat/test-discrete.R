test_that("geco_discrete() returns n named hex colours", {
  for (n in 1:10) {
    pal <- geco_discrete(n)
    expect_type(pal, "character")
    expect_length(pal, n)
    expect_false(anyNA(names(pal)))
    expect_true(all(grepl("^#[0-9A-F]{6}$", pal)))
  }
})

test_that("smaller palettes are nested in larger ones", {
  full <- geco_discrete(10)
  for (n in 1:9) {
    expect_identical(geco_discrete(n), full[seq_len(n)])
  }
})

test_that("colours are unique and are EFG colours", {
  pal <- geco_discrete(10, naming_column = "efg_code")
  expect_false(anyDuplicated(pal) > 0)
  expect_identical(pal, geco_efg("efg_code")[names(pal)])
  expect_false(any(c("NODATA", "NOTREF") %in% names(pal)))
})

test_that("the distinct palette has the expected colours in version 1.0.0", {
  expect_identical(
    unname(geco_discrete(10, version = "v1_0_0")),
    c("#5E4300", "#C0B5FF", "#F2D918", "#008767", "#704F99",
      "#D36E00", "#93D699", "#8782D2", "#886716", "#AA005F")
  )
})

test_that("naming_column sets the names", {
  expect_identical(
    names(geco_discrete(3, naming_column = "efg_code")),
    c("T5.5", "M1.4", "S1.2")
  )
  expect_identical(
    unname(names(geco_discrete(2, naming_column = "efg_pixel_value"))),
    as.character(geco_translate(c("T5.5", "M1.4"), "efg_code", "efg_pixel_value"))
  )
})

test_that("geco_discrete() uses the pinned version", {
  newest <- utils::tail(geco_versions(), 1)
  expect_identical(geco_discrete(5, version = newest), geco_discrete(5))
})

test_that("view draws a plot and returns the vector", {
  grDevices::pdf(NULL)
  on.exit(grDevices::dev.off())

  expect_no_error(res <- geco_discrete(5, view = TRUE))
  expect_identical(res, geco_discrete(5))
})

test_that("geco_discrete() checks its arguments", {
  expect_error(geco_discrete(0), class = "geco_error_discrete_n")
  expect_error(geco_discrete(11), class = "geco_error_discrete_n")
  expect_error(geco_discrete(2.5), class = "geco_error_discrete_n")
  expect_error(geco_discrete(NA), class = "geco_error_discrete_n")
  expect_error(geco_discrete(c(2, 3)), class = "geco_error_discrete_n")
  expect_error(geco_discrete("a"), class = "geco_error_discrete_n")
  expect_error(geco_discrete(3, palette = "other"), class = "rlang_error")
  expect_error(geco_discrete(3, naming_column = "biome"), class = "rlang_error")
  expect_error(geco_discrete(3, view = NA), "TRUE")
})

test_that("discrete scales give a variable with k levels the first k colours", {
  dat <- data.frame(g = c("a", "b", "c"), x = 1:3, y = 1:3)

  p <- ggplot2::ggplot(dat, ggplot2::aes(x, y, colour = g)) +
    ggplot2::geom_point() +
    scale_colour_geco_d()
  expect_identical(ggplot2::layer_data(p)$colour, unname(geco_discrete(3)))

  p <- ggplot2::ggplot(dat, ggplot2::aes(x, y, colour = g)) +
    ggplot2::geom_point() +
    scale_color_geco_d()
  expect_identical(ggplot2::layer_data(p)$colour, unname(geco_discrete(3)))

  p <- ggplot2::ggplot(dat, ggplot2::aes(g, y, fill = g)) +
    ggplot2::geom_col() +
    scale_fill_geco_d()
  expect_setequal(ggplot2::layer_data(p)$fill, unname(geco_discrete(3)))
})

test_that("discrete scale functions return ggplot2 scales and check palette", {
  expect_s3_class(scale_colour_geco_d(), "Scale")
  expect_s3_class(scale_fill_geco_d(), "Scale")
  expect_identical(scale_color_geco_d, scale_colour_geco_d)
  expect_error(scale_colour_geco_d("other"), class = "rlang_error")
  expect_error(scale_fill_geco_d("other"), class = "rlang_error")
})
