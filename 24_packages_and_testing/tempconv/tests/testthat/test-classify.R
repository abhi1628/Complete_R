test_that("classify_temp returns ordered categories", {
  out <- classify_temp(c(-5, 0, 14.9, 15, 30))
  expect_s3_class(out, "factor")
  expect_equal(as.character(out), c("freezing", "cold", "cold", "mild", "hot"))
  expect_equal(levels(out), c("freezing", "cold", "mild", "hot"))
})

test_that("temperature objects print with their unit", {
  t <- temperature(21.5)
  expect_s3_class(t, "temperature")
  expect_output(print(t), "21.5")
  expect_identical(unclass(t), list(value = 21.5, unit = "C"))
})
