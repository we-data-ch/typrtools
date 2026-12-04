probe <- load_probe()
valid_user <- list(id = 42L, role = "admin", age = 3L, nick = NA_character_)

test_that("validate() returns the value when valid", {
  expect_identical(validate("admin", "Role", package = probe), "admin")
  expect_identical(validate(valid_user, "User", package = probe), valid_user)
})

test_that("validate() raises structured errors from the generated validator", {
  e <- expect_error(
    validate(list(id = "42", role = "admin", age = 3L, nick = NA_character_), "User", package = probe),
    class = "typr_validation_error"
  )
  expect_equal(e$type, "User")
  expect_equal(e$path, "id")
  expect_equal(e$kind, "wrong_class")
  expect_equal(e$expected, "integer")
  expect_equal(e$actual, "character")
  expect_match(conditionMessage(e), "field 'id' must be of class integer")
})

test_that("validate() works on scalar aliases and does not coerce", {
  expect_error(validate("guest", "Role", package = probe), class = "typr_not_in_set_error")
  expect_error(validate(-1L, "Age", package = probe), class = "typr_refinement_error")
  expect_error(validate(3, "Age", package = probe), class = "typr_validation_error")
})

test_that("construct() calls the generated constructor", {
  u <- construct("User", list(id = 1L, role = "user", age = 5L, nick = "a"), package = probe)
  expect_s3_class(u, "User")
  expect_error(construct("User", list(id = "1", role = "user", age = 5L, nick = "a"), package = probe),
               class = "typr_validation_error")
})

test_that("coerce() converts strings and reports what cannot be converted", {
  u <- coerce(list(id = "42", role = "admin", age = 3L, nick = "n"), "User", package = probe)
  expect_identical(u$id, 42L)
  expect_error(coerce(list(id = "4x2", role = "admin", age = 3L, nick = "n"), "User", package = probe),
               class = "typr_coercion_error")
})

test_that("coerce() fails clearly on a type without coercer", {
  expect_error(coerce("admin", "Role", package = probe), class = "typrtools_no_coercer")
})

test_that("unknown types and missing registries are classed errors", {
  expect_error(validate(1, "Nope", package = probe), class = "typrtools_unknown_type")
  expect_error(validate(1, "X", package = new.env()), class = "typrtools_no_registry")
  expect_error(validate(1, "X", package = "notapackage_xyz"), class = "typrtools_unknown_package")
  expect_error(validate(1, c("a", "b"), package = probe), class = "typrtools_bad_argument")
})

test_that("types() and type_info() read the registry", {
  tt <- types(probe)
  expect_setequal(tt$name, c("Role", "Age", "User", "Batch"))
  expect_equal(tt$coercer[tt$name == "User"], "coerce_User")
  info <- type_info("User", package = probe)
  expect_s3_class(info, "typrtools_type_info")
  expect_equal(info$validator, "validate_User")
  expect_output(print(info), "User \\(record\\)")
})

test_that("a registry with an unknown schema version warns", {
  old <- new.env(parent = globalenv())
  old$.typr_registry <- structure(list(), generator = list(schema_version = 1L))
  expect_warning(try(validate(1, "X", package = old), silent = TRUE), "schema version")
})

test_that("an unknown type without `package` is a classed error", {
  expect_error(validate(1, "Nope"), class = "typrtools_unknown_type")
})

test_that("coerce() converts through a refined alias (compiler RFC follow-ups)", {
  u <- coerce(list(id = "42", role = "admin", age = 3, nick = NA), "User", package = probe)
  expect_identical(u$age, 3L)
  e <- expect_error(
    coerce(list(id = 1L, role = "admin", age = 3.5, nick = "a"), "User", package = probe),
    class = "typr_cannot_convert_error"
  )
  expect_equal(e$path, "age")
  expect_equal(e$expected, "integer")
})

test_that("coercion errors in arrays carry the element index", {
  e <- expect_error(coerce(list(ages = c("1", "x"), note = "n"), "Batch", package = probe),
                    class = "typr_coercion_error")
  expect_equal(e$path, "ages[2]")
})

test_that("coerce() converts every element of an array", {
  skip("typr 0.7.1: typr_coerce_each assigns into the original character vector, so elements stay strings")
  b <- coerce(list(ages = c("1", "2"), note = "n"), "Batch", package = probe)
  expect_identical(b$ages, 1:2)
})

test_that("refinement errors report the constraint", {
  e <- expect_error(validate(-1L, "Age", package = probe), class = "typr_refinement_error")
  expect_equal(e$expected, ">= 0")
  expect_equal(e$path, "")
  testthat::expect_false(grepl("field ''", conditionMessage(e), fixed = TRUE))
})

test_that("type_info() exposes fields, enums and refinements", {
  info <- type_info("User", package = probe)
  expect_named(info$fields, c("id", "role", "age", "nick"))
  expect_true(info$fields$nick$optional)
  expect_equal(info$fields$role$enum, c("admin", "user"))
  expect_equal(info$fields$age$base, "int")
  expect_equal(type_info("Age", package = probe)$refine$lo, 0)
  expect_output(print(info), "age: Age = int \\(>= 0\\)")
  expect_output(print(info), "role: Role = char \\(\"admin\" \\| \"user\"\\)")
  expect_output(print(type_info("Role", package = probe)), "char \\(\"admin\" \\| \"user\"\\)")
})

test_that("the registry records the compiler and a source hash", {
  gen <- attr(probe$.typr_registry, "generator")
  expect_match(gen$sources, "^sha256:[0-9a-f]{64}$")
  expect_equal(gen$schema_version, 2L)
})
