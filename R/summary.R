#' Summary method for anemia prediction results
#'
#' @param object An object of class \code{anemia_prediction}
#' @param ... Not used
#'
#' @return A list containing summary statistics
#' @export
summary.anemia_prediction <- function(object, ...) {

  if (!inherits(object, "anemia_prediction")) {
    stop("object must be of class 'anemia_prediction'")
  }

  prob <- object$probability

  out <- list(
    pair  = attr(object, "pair"),
    model = attr(object, "model"),
    n     = length(prob),
    mean_probability = mean(prob, na.rm = TRUE),
    median_probability = stats::median(prob, na.rm = TRUE),
    min_probability = min(prob, na.rm = TRUE),
    max_probability = max(prob, na.rm = TRUE)
  )

  class(out) <- "summary_anemia_prediction"
  out
}

#' @export
print.summary_anemia_prediction <- function(x, ...) {

  cat("Anemia prediction summary\n")
  cat("--------------------------\n")
  cat("Comparison :", x$pair, "\n")
  cat("Model      :", x$model, "\n")
  cat("Samples    :", x$n, "\n\n")

  cat("Predicted probability:\n")
  cat("  Mean   :", round(x$mean_probability, 3), "\n")
  cat("  Median :", round(x$median_probability, 3), "\n")
  cat("  Min    :", round(x$min_probability, 3), "\n")
  cat("  Max    :", round(x$max_probability, 3), "\n")

  invisible(x)
}
