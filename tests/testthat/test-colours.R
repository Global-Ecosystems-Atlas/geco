
test_that("geco_ecosystem returns a named vector", {
  result <- geco_ecosystem()
  expect_true(is.vector(result))
  expect_true(!is.null(names(result)))
})

test_that("geco_ecosystem_data returns a dataframe",
          {
  result <- geco_ecosystem_data()
  expect_true(is.data.frame(result))
          })

test_that("Example from make_palette_vector works", {
  result <- make_palette_vector(dat = data.frame(class = c("A", "B", "C"),
  colour = c("#FF0000", "#00FF00", "#0000FF")),
  class_column = "class",
  colour_column = "colour")
  expect_equal(result, c("A" = "#FF0000", "B" = "#00FF00", "C" = "#0000FF"))
})
