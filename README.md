# typrtools

`typrtools` makes **TypR type contracts** usable from an ordinary R project. It is not the compiler: `typr` is the binary that compiles type declarations, while `typrtools` is the R package that consumes what the compiler generates.

> **Principle:** TypR defines the contracts, its compiler generates the R tools, and R executes them.

In practice, you declare your types once in `.ty` files, compile them, and call the generated constructors, validators and coercion functions from R — without writing a second validation system and without depending on the binary at runtime.

## What the package does

- **Validate** a value or structure against a named type, with no implicit coercion.
- **Construct** an object that conforms to a type, using the generated constructor.
- **Coerce** a value to a type via the generated coercer, with explicit errors when a conversion is impossible.
- **Inspect** available types: fields, field types, optionality, enums, refinements and associated functions.
- **List** the types exposed by loaded R packages.
- **Compile** TypR declarations in a project (`compile_types()`) and **check** that generated files are up to date (`check_generated()`).
- **Use structured errors** (`type`, `path`, `kind`, `expected`, `actual`) with `tryCatch()` or `testthat`.

Objects remain native R objects (lists with an S3 class for records): `typrtools` imposes no new data format and no external runtime. It does not replace R and does not interpret TypR at execution time.

## Installation

From GitHub:

```r
# install.packages("pak")
pak::pak("we-data-ch/typrtools")

# or with remotes
# install.packages("remotes")
remotes::install_github("we-data-ch/typrtools")

library(typrtools)
```

From a local clone of the repository:

```r
# install.packages("devtools")
devtools::install(".")

library(typrtools)
```

No binary is needed to install or load the package: the generated files are part of the source. The `typr` compiler is only required when you call `compile_types()` or `check_generated()` on a project that declares types — install it from <https://github.com/we-data-ch/typr> and make sure it is on `PATH`, or point `options(typrtools.typr = ...)` at it.

## Usage

### 1. Declare and compile types

In an R package, declarations live in `TypR/`:

```text
@pub
type Role <- "admin" | "user";

@pub
type Age <- int & (>= 0);

#! coerce
@pub
type User <- list {
  id: int,
  role: Role,
  age: Age,
  nick: char | na
};
```

Then generate the R code:

```r
typrtools::compile_types("path/to/my-package")
```

`typr build` writes to `R/` the constructors (`User`), the validators (`validate_User`, but also `validate_Role` and `validate_Age`), the requested coercers (`coerce_User`) and the `.typr_registry` registry. The `#! coerce` directive is required for a coercer to be generated.

### 2. Call the contracts from R

```r
library(mypackage)  # registers the types in the package namespace

# Construct: fields are passed as a list
user <- typrtools::construct(
  "User",
  list(id = 1L, role = "admin", age = 3L, nick = NA_character_),
  package = "mypackage"
)

# Validate: returns the object unchanged when it is valid
typrtools::validate(user, "User", package = "mypackage")

# Coerce: "42" becomes 42L, and 3 becomes 3L through the Age alias
typrtools::coerce(
  list(id = "42", role = "admin", age = 3, nick = NA_character_),
  "User",
  package = "mypackage"
)

# List and inspect
typrtools::types("mypackage")
info <- typrtools::type_info("User", package = "mypackage")
info$fields$id$type       # "int"
info$fields$nick$optional # TRUE
info$fields$role$enum     # c("admin", "user")
print(info)
```

The `package` argument accepts a package name or an environment. It can be omitted when the call comes from the package that declares the type, or when only one loaded package exposes that type name. Otherwise `typrtools` reports an ambiguity (`typrtools_ambiguous_type`).

`validate()` never changes the value: `validate(list(id = "42", ...), "User")` fails. Conversion is only the job of `coerce()`.

### 3. Handling errors

Generated validators produce typed conditions that can be handled without parsing their messages:

```r
tryCatch(
  typrtools::validate(
    list(id = "42", role = "admin", age = 3L, nick = NA_character_),
    "User",
    package = "mypackage"
  ),
  typr_validation_error = function(e) {
    e$type      # "User"
    e$path      # "id"
    e$kind      # "wrong_class"
    e$expected  # "integer"
    e$actual    # "character"
  }
)
```

Available classes include `typr_validation_error`, `typr_not_in_set_error`, `typr_refinement_error`, `typr_coercion_error` and `typr_cannot_convert_error` for generated types, plus `typrtools_unknown_type`, `typrtools_no_registry`, `typrtools_no_coercer`, `typrtools_ambiguous_type`, `typrtools_no_binary` and `typrtools_compile_error` for the package itself. They can be used directly with `testthat::expect_error(..., class = "...")`.

## Public API

| Function | Purpose |
|---|---|
| `validate(x, type, package = NULL)` | Validate `x` against `type`; returns `x` on success |
| `coerce(x, type, package = NULL)` | Convert `x` using the generated coercer for the type |
| `construct(type, fields = list(), package = NULL)` | Call the generated constructor with the `fields` list |
| `types(package = NULL)` | Data frame of available types (`name`, `kind`, `package`, `validator`, `coercer`) |
| `type_info(type, package = NULL)` | Metadata for a type, with a `print()` method |
| `compile_types(path = ".", typr = NULL)` | Run `typr build` in `path` |
| `check_generated(path = ".", typr = NULL)` | Run `typr build --check`; `TRUE` when up to date, `FALSE` when sources have changed |

`find_typr()` resolves the binary in this order: the explicit `typr` argument, `getOption("typrtools.typr")`, then `PATH`. Arguments are passed as a vector to `system2()`, with no shell command construction.

```r
options(typrtools.typr = "/path/to/typr")
typrtools::check_generated(".")  # FALSE: recompile with compile_types()
```

## How it works

1. TypR declarations (`record`s, aliases, literal unions, refinements, arrays and `| na` fields) are analysed by the compiler.
2. The compiler generates the corresponding R code and a versioned `.typr_registry` (schema v2) that maps each type to its constructor, validator and optional coercer.
3. On a call, `typrtools` reads this registry, resolves the type name and delegates to the generated function. No external process is started at this point.
4. Generated files are part of the package source: installing `typrtools` (from GitHub or a local clone) uses standard `R CMD INSTALL`, with no TypR compilation and no binary.

## Known limitations

Documented in the Phase 1 inventory (`rfcs/0000-phase1-inventory.md`):

- with `typr` 0.7.1, coercion of array elements is not correct yet: `coerce_Batch(list(ages = c("1", "2")))` keeps strings. The corresponding test is skipped in the test suite;
- the registry entry for an array field does not expose its element type (`of`) yet, unlike the JSON schema produced by `typr schema`;
- a registry using the older v1 schema emits a warning: recompile with a newer compiler.

## Developing typrtools

This repository is written **in plain R**: `R/` and `NAMESPACE` are maintained by hand and `typr build` is not run here. `TypR/main.ty` is leftover scaffolding and is unused. The binary is only called by `compile_types()` and `check_generated()`, on projects that declare types (see decision `decisions/0002-typrtools-is-plain-r-never-compiled-with-typr-build.md`).

```bash
# Run the package tests
Rscript -e 'devtools::test()'

# Regenerate the test fixture when TypR generation changes:
#   in a temporary project containing tests/testthat/fixtures/probe/main.ty
#   run typr build, then copy R/*.R into tests/testthat/fixtures/probe/
```

References: [initial RFC](rfcs/0000-project-idea.md), [Phase 1 inventory](rfcs/0000-phase1-inventory.md) and [decision log](decisions/README.md).
