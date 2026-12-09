#' Convert Celsius to Fahrenheit
#'
#' @param c Numeric vector of temperatures in degrees Celsius.
#' @return Numeric vector in degrees Fahrenheit.
#' @examples
#' c_to_f(c(0, 100))
#' @export
c_to_f <- function(c) {
  check_numeric(c)
  c * 9 / 5 + 32
}

#' Convert Fahrenheit to Celsius
#'
#' @param f Numeric vector of temperatures in degrees Fahrenheit.
#' @return Numeric vector in degrees Celsius.
#' @examples
#' f_to_c(212)
#' @export
f_to_c <- function(f) {
  check_numeric(f)
  (f - 32) * 5 / 9
}

#' Convert to Kelvin
#'
#' @param x Numeric vector of temperatures.
#' @param unit Unit of `x`: `"C"` or `"F"`.
#' @return Numeric vector in kelvin. Values below absolute zero are an error.
#' @examples
#' to_kelvin(25)
#' to_kelvin(77, unit = "F")
#' @export
to_kelvin <- function(x, unit = c("C", "F")) {
  unit <- match.arg(unit)
  celsius <- if (unit == "C") x else f_to_c(x)
  k <- celsius + 273.15
  if (any(k < 0, na.rm = TRUE)) stop("temperature below absolute zero")
  k
}

# Internal helper, not exported
check_numeric <- function(x) {
  if (!is.numeric(x)) stop("`", deparse(substitute(x)), "` must be numeric", call. = FALSE)
  invisible(x)
}
