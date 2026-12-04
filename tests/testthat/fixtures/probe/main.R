#' @include std.R
#' @include generic_functions.R
#' @include types.R

validate_Role <- function(x) {
  if (!inherits(x, "character")) {
    typr_fail(
      "Role",
      "",
      "wrong_class",
      "character",
      class(x)[1],
      "Validation failed for type Role: value must be of class character"
    )
  }
  if (anyNA(x)) {
    typr_fail(
      "Role",
      "",
      "na",
      "character",
      "NA",
      "Validation failed for type Role: value must not contain NA"
    )
  }
  typr_check_enum(
    "Role",
    "",
    x,
    c("admin", "user"),
    "Validation failed for type Role: value"
  )
  x
}

validate_Age <- function(x) {
  if (!inherits(x, "integer")) {
    typr_fail(
      "Age",
      "",
      "wrong_class",
      "integer",
      class(x)[1],
      "Validation failed for type Age: value must be of class integer"
    )
  }
  if (anyNA(x)) {
    typr_fail(
      "Age",
      "",
      "na",
      "integer",
      "NA",
      "Validation failed for type Age: value must not contain NA"
    )
  }
  typr_check_refinement(
    "Age",
    "",
    ">= 0",
    "Validation failed for type Age: value",
    typr_refine_value(x, 0, FALSE, Inf, FALSE, "validate_Age"),
    x
  )
  x
}

#! coerce
User <- function(age, id, nick, role, .spread = NULL) {
  explicit <- list()
  if (!missing(age)) {
    explicit[["age"]] <- age
  }
  if (!missing(id)) {
    explicit[["id"]] <- id
  }
  if (!missing(nick)) {
    explicit[["nick"]] <- nick
  }
  if (!missing(role)) {
    explicit[["role"]] <- role
  }
  x <- typr_spread_record(explicit, .spread)
  as.User(x)
}
as.User <- function(x) {
  if (!inherits(x, "User")) {
    class(x) <- c("User", "list")
  }
  x <- validate_User(x)
  x <- validate(x)
  x
}
validate_User <- function(x) {
  required_fields <- c("age", "id", "nick", "role")
  missing_fields <- setdiff(required_fields, names(x))
  if (length(missing_fields) > 0) {
    missing <- missing_fields[[1]]
    message <- paste0(
      "Validation failed for type User: missing fields: ",
      paste(missing_fields, collapse = ", ")
    )
    typr_fail("User", missing, "missing_field", missing, "missing", message)
  }
  if (!inherits(x[["age"]], "integer")) {
    typr_fail(
      "User",
      "age",
      "wrong_class",
      "integer",
      class(x[["age"]])[1],
      "Validation failed for type User: field 'age' must be of class integer"
    )
  }
  if (anyNA(x[["age"]])) {
    typr_fail(
      "User",
      "age",
      "na",
      "integer",
      "NA",
      "Validation failed for type User: field 'age' must not contain NA"
    )
  }
  typr_check_refinement(
    "User",
    "age",
    ">= 0",
    "Validation failed for type User: field 'age'",
    typr_refine_value(x[["age"]], 0, FALSE, Inf, FALSE, "validate_User"),
    x[["age"]]
  )
  if (!inherits(x[["id"]], "integer")) {
    typr_fail(
      "User",
      "id",
      "wrong_class",
      "integer",
      class(x[["id"]])[1],
      "Validation failed for type User: field 'id' must be of class integer"
    )
  }
  if (anyNA(x[["id"]])) {
    typr_fail(
      "User",
      "id",
      "na",
      "integer",
      "NA",
      "Validation failed for type User: field 'id' must not contain NA"
    )
  }
  v1 <- typr_present(x[["nick"]])
  if (!is.null(v1)) {
    if (!inherits(v1, "character")) {
      typr_fail(
        "User",
        "nick",
        "wrong_class",
        "character",
        class(v1)[1],
        "Validation failed for type User: field 'nick' must be of class character"
      )
    }
  }
  if (!inherits(x[["role"]], "character")) {
    typr_fail(
      "User",
      "role",
      "wrong_class",
      "character",
      class(x[["role"]])[1],
      "Validation failed for type User: field 'role' must be of class character"
    )
  }
  if (anyNA(x[["role"]])) {
    typr_fail(
      "User",
      "role",
      "na",
      "character",
      "NA",
      "Validation failed for type User: field 'role' must not contain NA"
    )
  }
  typr_check_enum(
    "User",
    "role",
    x[["role"]],
    c("admin", "user"),
    "Validation failed for type User: field 'role'"
  )
  x
}
coerce_User <- function(x) {
  if (!is.null(x[["age"]]) && !is.na(x[["age"]][1])) {
    x[["age"]] <- typr_coerce_int(x[["age"]], "User", "age")
  }
  if (!is.null(x[["id"]]) && !is.na(x[["id"]][1])) {
    x[["id"]] <- typr_coerce_int(x[["id"]], "User", "id")
  }
  as.User(x)
}

#! coerce
Batch <- function(ages, note, .spread = NULL) {
  explicit <- list()
  if (!missing(ages)) {
    explicit[["ages"]] <- ages
  }
  if (!missing(note)) {
    explicit[["note"]] <- note
  }
  x <- typr_spread_record(explicit, .spread)
  as.Batch(x)
}
as.Batch <- function(x) {
  if (!inherits(x, "Batch")) {
    class(x) <- c("Batch", "list")
  }
  x <- validate_Batch(x)
  x <- validate(x)
  x
}
validate_Batch <- function(x) {
  required_fields <- c("ages", "note")
  missing_fields <- setdiff(required_fields, names(x))
  if (length(missing_fields) > 0) {
    missing <- missing_fields[[1]]
    message <- paste0(
      "Validation failed for type Batch: missing fields: ",
      paste(missing_fields, collapse = ", ")
    )
    typr_fail("Batch", missing, "missing_field", missing, "missing", message)
  }
  v1 <- typr_atomic(x[["ages"]])
  if (length(v1) > 0) {
    if (
      !(is.integer(v1) ||
        (is.numeric(v1) && all(v1 == trunc(v1), na.rm = TRUE)))
    ) {
      typr_fail(
        "Batch",
        "ages",
        "wrong_class",
        "integer",
        class(v1)[1],
        "Validation failed for type Batch: field 'ages' must be of class integer"
      )
    }
    if (anyNA(v1)) {
      typr_fail(
        "Batch",
        "ages",
        "na",
        "integer",
        "NA",
        "Validation failed for type Batch: field 'ages' must not contain NA"
      )
    }
    typr_check_refinement(
      "Batch",
      "ages",
      ">= 0",
      "Validation failed for type Batch: field 'ages'",
      typr_refine_value(v1, 0, FALSE, Inf, FALSE, "validate_Batch"),
      v1
    )
  }
  v2 <- typr_present(x[["note"]])
  if (!is.null(v2)) {
    if (!inherits(v2, "character")) {
      typr_fail(
        "Batch",
        "note",
        "wrong_class",
        "character",
        class(v2)[1],
        "Validation failed for type Batch: field 'note' must be of class character"
      )
    }
  }
  x
}
coerce_Batch <- function(x) {
  if (!is.null(x[["ages"]]) && !is.na(x[["ages"]][1])) {
    x[["ages"]] <- typr_coerce_each(
      x[["ages"]],
      typr_coerce_int,
      "Batch",
      "ages"
    )
  }
  as.Batch(x)
}
