test_that("ramps start and end on the stated hex colours", {
  expect_identical(geco_blue(2), c("#1B7693", "#DBF7FF"))
  expect_identical(geco_purple(2), c("#5653A6", "#F1EBFF"))
  expect_identical(geco_green(2), c("#2D7763", "#C4FFBE"))
  expect_identical(geco_orange(2), c("#FF6B00", "#FFD21C"))

  # Longer ramps keep the same ends
  for (fn in list(geco_blue, geco_purple, geco_green, geco_orange)) {
    ramp <- fn(9)
    expect_identical(ramp[c(1, 9)], fn(2))
  }
})

test_that("ramps return n hex colours", {
  for (n in c(1, 2, 5, 20)) {
    ramp <- geco_green(n)
    expect_type(ramp, "character")
    expect_length(ramp, n)
    expect_true(all(grepl("^#[0-9A-F]{6}$", ramp)))
  }
  expect_identical(geco_blue(1), "#1B7693")
})

test_that("reverse flips the ramp", {
  expect_identical(geco_purple(6, reverse = TRUE), rev(geco_purple(6)))
  expect_identical(geco_orange(2, reverse = TRUE), c("#FFD21C", "#FF6B00"))
})

test_that("geco_ramp() agrees with the named functions", {
  expect_identical(geco_ramp("blue", 4), geco_blue(4))
  expect_identical(geco_ramp("orange", 4, reverse = TRUE), geco_orange(4, reverse = TRUE))
})

test_that("the ramp ends are the colours of the EFGs", {
  efg <- geco_efg("efg_code")
  expect_identical(geco_blue(2), unname(efg[c("M3.1", "M3.7")]))
  expect_identical(geco_purple(2), unname(efg[c("M1.9", "M1.1")]))
  expect_identical(geco_green(2), unname(efg[c("F1.7", "F1.1")]))
  expect_identical(geco_orange(2), unname(efg[c("T4.4", "T4.1")]))
})

test_that("ramps use the pinned version", {
  newest <- utils::tail(geco_versions(), 1)
  expect_identical(geco_blue(5, version = newest), geco_blue(5))
})

test_that("ramp arguments are checked", {
  expect_error(geco_blue(0), class = "geco_error_ramp_n")
  expect_error(geco_blue(2.5), class = "geco_error_ramp_n")
  expect_error(geco_blue(NA), class = "geco_error_ramp_n")
  expect_error(geco_blue(c(2, 3)), class = "geco_error_ramp_n")
  expect_error(geco_blue("a"), class = "geco_error_ramp_n")
  expect_error(geco_blue(), "n")
  expect_error(geco_blue(3, reverse = NA), "TRUE")
  expect_error(geco_ramp("red", 3), class = "rlang_error")
})

test_that("scale_*_geco() return continuous ggplot2 scales", {
  expect_s3_class(scale_colour_geco_c("blue"), "ScaleContinuous")
  expect_s3_class(scale_fill_geco_c("purple", reverse = TRUE), "ScaleContinuous")
  expect_identical(scale_color_geco_c, scale_colour_geco_c)
})

test_that("continuous scales run between the ramp ends", {
  dat <- data.frame(x = c(0, 1), y = c(0, 1), z = c(0, 1))

  p <- ggplot2::ggplot(dat, ggplot2::aes(x, y, colour = z)) +
    ggplot2::geom_point() +
    scale_colour_geco_c("blue")
  expect_lte(max(abs(grDevices::col2rgb(ggplot2::layer_data(p)$colour) - grDevices::col2rgb(geco_blue(2)))), 1)

  p <- ggplot2::ggplot(dat, ggplot2::aes(x, y, fill = z)) +
    ggplot2::geom_point(shape = 21) +
    scale_fill_geco_c("orange", reverse = TRUE)
  expect_lte(max(abs(grDevices::col2rgb(ggplot2::layer_data(p)$fill) - grDevices::col2rgb(geco_orange(2, reverse = TRUE)))), 1)
})

test_that("scale arguments are checked", {
  expect_error(scale_colour_geco_c("red"), class = "rlang_error")
  expect_error(scale_fill_geco_c("blue", reverse = "yes"), "TRUE")
})
