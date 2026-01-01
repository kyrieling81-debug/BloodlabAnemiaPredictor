#' Predict anemia diagnosis probability
#'
#' @description
#' Predict anemia diagnosis probability using pre-trained
#' LASSO or XGBoost models stored in the package.
#'
#' @param newdata A data.frame with required clinical variables (one or more rows)
#' @param pair Comparison pair, e.g. "IDA vs TH"
#' @param model Model type: "lasso" or "xgboost"
#'
#' @return A data.frame with probability, diagnosis, cutoff, pair and model
#' @export
#'
#' @examples
#' \dontrun{
#' predict_diagnosis(dat3[600, ], pair = "IDA vs TH", model = "lasso")
#' predict_diagnosis(dat3[600, ], pair = "IDA vs TH", model = "xgboost")
#' }
predict_diagnosis <- function(newdata,
                              pair,
                              model = c("lasso", "xgboost")) {

  model <- match.arg(model)

  if (!is.data.frame(newdata)) {
    stop("newdata must be a data.frame")
  }

  ## ======================
  ## load meta
  ## ======================
  meta <- readRDS(
    system.file("extdata", "model_meta.rds",
                package = "BloodlabAnemiaPredictor")
  )

  if (!pair %in% names(meta[[model]])) {
    stop("Invalid pair name")
  }

  ## pair labels
  labels <- trimws(unlist(strsplit(pair, "vs")))
  neg_label <- labels[1]
  pos_label <- labels[2]

  ## ======================
  ## LASSO
  ## ======================
  if (model == "lasso") {

    coef_mat <- meta$lasso[[pair]]     # dgCMatrix
    coef_vec <- as.numeric(coef_mat)
    names(coef_vec) <- rownames(coef_mat)

    vars <- setdiff(names(coef_vec)[coef_vec != 0], "(Intercept)")

    df <- newdata[, vars, drop = FALSE]
    df <- dplyr::mutate(df, dplyr::across(everything(), as.numeric))

    logit <- coef_vec["(Intercept)"]
    for (v in vars) {
      logit <- logit + coef_vec[v] * df[[v]]
    }

    prob <- as.numeric(1 / (1 + exp(-logit)))

    cutoff <- meta$lasso_cutoff[[pair]]

    diagnosis <- ifelse(prob >= cutoff, pos_label, neg_label)

    return(data.frame(
      probability = prob,
      diagnosis   = diagnosis,
      cutoff      = cutoff,
      pair        = pair,
      model       = "lasso",
      row.names   = NULL
    ))
  }

  ## ======================
  ## XGBoost
  ## ======================
  if (model == "xgboost") {

    info <- meta$xgboost[[pair]]

    df <- newdata[, info$features, drop = FALSE]

    ## consistent preprocessing
    if ("Sex" %in% colnames(df)) {
      df$Sex <- ifelse(df$Sex == "female", 0, 1)
    }

    df <- dplyr::mutate(
      df,
      dplyr::across(everything(), ~ as.numeric(as.character(.)))
    )

    df <- na.omit(df)

    if (nrow(df) == 0) {
      stop("No valid rows after NA removal")
    }

    x_mat <- as.matrix(df)
    storage.mode(x_mat) <- "double"

    dmat <- xgboost::xgb.DMatrix(x_mat)

    ## load UBJ model
    bst <- xgboost::xgb.load(
      system.file(
        "extdata",
        paste0(pair, "_xgb.ubj"),
        package = "BloodlabAnemiaPredictor"
      )
    )

    prob <- as.numeric(predict(bst, dmat))
    cutoff <- info$cutoff

    diagnosis <- ifelse(prob >= cutoff, pos_label, neg_label)

    return(data.frame(
      probability = prob,
      diagnosis   = diagnosis,
      cutoff      = cutoff,
      pair        = pair,
      model       = "xgboost",
      row.names   = NULL
    ))
  }
}
