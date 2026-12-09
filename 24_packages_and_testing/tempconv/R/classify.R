#' Classify temperatures
#'
#' @param c Numeric vector in degrees Celsius.
#' @return A factor with levels "freezing", "cold", "mild", "hot".
#' @examples
#' classify_temp(c(-5, 8, 22, 35))
#' @export
classify_temp <- function(c) {
  cut(c, breaks = c(-Inf, 0, 15, 28, Inf), labels = c("freezing", "cold", "mild", "hot"), right = FALSE)
}

#' Create a temperature object
#'
#' A small S3 class that remembers its unit.
#'
#' @param value Numeric vector.
#' @param unit `"C"` or `"F"`.
#' @return An object of class `temperature`.
#' @examples
#' temperature(21.5)
#' @export
temperature <- function(value, unit = c("C", "F")) {
  unit <- match.arg(unit)
  structure(list(value = value, unit = unit), class = "temperature")
}

#' @export
print.temperature <- function(x, ...) {
  cat(paste0(format(x$value), "°", x$unit), sep = "\n")
  invisible(x)
}
