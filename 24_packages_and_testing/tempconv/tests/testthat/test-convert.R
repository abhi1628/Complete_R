test_that("known conversions are correct", {
  expect_equal(c_to_f(0), 32)
  expect_equal(c_to_f(100), 212)
  expect_equal(f_to_c(-40), -40)
  expect_equal(to_kelvin(0), 273.15)
  expect_equal(to_kelvin(32, unit = "F"), 273.15)
})

test_that("conversions are vectorised and invert each other", {
  x <- c(-10, 0, 37.5, 100)
  expect_length(c_to_f(x), 4)
  expect_equal(f_to_c(c_to_f(x)), x)
})

test_that("bad input gives clear errors", {
  expect_error(c_to_f("hot"), "must be numeric")
  expect_error(to_kelvin(-300), "absolute zero")
  expect_error(to_kelvin(1, unit = "K"), "should be one of")
})

test_that("missing values pass through", {
  expect_true(is.na(c_to_f(NA_real_)))
})
