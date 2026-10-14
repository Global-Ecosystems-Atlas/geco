#' Check that an argument is a single non-empty string
#' @noRd
check_string <- function(x, arg = rlang::caller_arg(x), call = rlang::caller_env()) {
  if (!rlang::is_string(x) || !nzchar(x)) {
    cli::cli_abort(
      c(
        "{.arg {arg}} must be a single non-empty string.",
        "x" = "You supplied a {.cls {class(x)}} of length {length(x)}."
      ),
      call = call
    )
  }
  invisible(x)
}

#' Check that an argument is TRUE or FALSE
#' @noRd
check_bool <- function(x, arg = rlang::caller_arg(x), call = rlang::caller_env()) {
  if (!rlang::is_bool(x)) {
    cli::cli_abort(
      c(
        "{.arg {arg}} must be {.code TRUE} or {.code FALSE}.",
        "x" = "You supplied a {.cls {class(x)}} of length {length(x)}."
      ),
      call = call
    )
  }
  invisible(x)
}