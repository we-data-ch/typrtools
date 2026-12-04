#' @include std.R
#' @include generic_functions.R
#' @include types.R

# typrtools, written in pure TypR (no `R { }` block).
# Every R function used is declared with `@name: signature;` at the loosest
# type that the compiler accepts. Definitions come before their first use:
# TypR does not hoist.
# ---- base R, declared ----

# ---- conditions.R ----
#' @export
#' @method abort_typrtools character
`abort_typrtools.character` <- (function(msg, cls, type) {
  {
    stop(structure(
      list(message = msg, call = NULL, type = type) |> as.Generic(),
      class = append(
        cls,
        c(
          "typrtools_error" |> as.Character(),
          "error" |> as.Character(),
          "condition" |> as.Character()
        )
      )
    ))
  } |>
    as.Empty0()
}) |>
  as.Generic()

#' @param a \code{T}
#' @param b \code{any}
#' @return \code{any}
#' @export
#' @method or_else default
`or_else.default` <- (function(a, b) {
  {
    if (`is.null`(a)) {
      b
    } else {
      a
    }
  } |>
    as.State()
}) |>
  as.Generic()

# ---- registry.R ----
`supported_schema` <- 2L |> as.Integer()

#' @param env \code{T}
#' @return \code{char}
#' @export
#' @method format_env default
`format_env.default` <- (function(env) {
  {
    if (isNamespace(env)) {
      paste0(
        "package '" |> as.Character(),
        getNamespaceName(env),
        "'" |> as.Character()
      )
    } else {
      "the given environment" |> as.Character()
    }
  } |>
    as.Character()
}) |>
  as.Generic()

#' @export
#' @method schema_ok default
`schema_ok.default` <- (function(gen) {
  {
    if (`is.null`(gen)) {
      FALSE |> as.Boolean()
    } else {
      `as.integer`(gen[["schema_version" |> as.Character()]]) ==
        supported_schema
    }
  } |>
    as.Boolean()
}) |>
  as.Generic()

#' @export
#' @method warn_schema default
`warn_schema.default` <- (function(env) {
  {
    warning(
      paste0(
        "the TypR registry of " |> as.Character(),
        format_env(env),
        " was generated with another schema version; typrtools supports version " |>
          as.Character(),
        supported_schema,
        ". Regenerate it with typrtools::compile_types()." |> as.Character()
      ),
      `call.` = FALSE |> as.Boolean()
    )
  } |>
    as.Empty0()
}) |>
  as.Generic()

#' @export
#' @method check_schema default
`check_schema.default` <- (function(env, reg) {
  {
    if (schema_ok(attr(reg, "generator" |> as.Character()))) {
      NULL
    } else {
      warn_schema(env)
    }
    reg
  } |>
    as.State()
}) |>
  as.Generic()

#' @param env \code{T}
#' @return \code{any}
#' @export
#' @method registry_of default
`registry_of.default` <- (function(env) {
  {
    `reg` <- get0(
      ".typr_registry" |> as.Character(),
      envir = env,
      mode = "any" |> as.Character(),
      inherits = FALSE |> as.Boolean()
    )

    if (`is.null`(reg)) {
      NULL
    } else {
      check_schema(env, reg)
    }
  } |>
    as.State()
}) |>
  as.Generic()

#' @export
#' @method namespace_of default
`namespace_of.default` <- (function(package) {
  {
    if (requireNamespace(package, quietly = TRUE |> as.Boolean())) {
      asNamespace(package)
    } else {
      abort_typrtools(
        paste0(
          "package '" |> as.Character(),
          package,
          "' is not installed" |> as.Character()
        ),
        "typrtools_unknown_package" |> as.Character(),
        NULL
      )
    }
  } |>
    as.State()
}) |>
  as.Generic()

#' @export
#' @method package_env_name default
`package_env_name.default` <- (function(package) {
  {
    if (`is.character`(package)) {
      namespace_of(package)
    } else {
      abort_typrtools(
        "`package` must be a package name, an environment, or NULL" |>
          as.Character(),
        "typrtools_bad_argument" |> as.Character(),
        NULL
      )
    }
  } |>
    as.State()
}) |>
  as.Generic()

#' @export
#' @method package_env_some default
`package_env_some.default` <- (function(package) {
  {
    if (`is.environment`(package)) {
      package
    } else {
      package_env_name(package)
    }
  } |>
    as.State()
}) |>
  as.Generic()

#' @param package \code{T}
#' @return \code{any}
#' @export
#' @method package_env default
`package_env.default` <- (function(package) {
  {
    if (`is.null`(package)) {
      NULL
    } else {
      package_env_some(package)
    }
  } |>
    as.State()
}) |>
  as.Generic()

#' @export
#' @method has_registry default
`has_registry.default` <- (function(env) {
  {
    !`is.null`(get0(
      ".typr_registry" |> as.Character(),
      envir = env,
      mode = "any" |> as.Character(),
      inherits = FALSE |> as.Boolean()
    ))
  } |>
    as.Boolean()
}) |>
  as.Generic()

#' @export
#' @method entry_with_env default
`entry_with_env.default` <- (function(entry, env) {
  {
    `[[<-`(entry, "env" |> as.Character(), env)
  } |>
    as.State()
}) |>
  as.Generic()

#' @export
#' @method lookup_type default
`lookup_type.default` <- (function(reg, env, type) {
  {
    if (`is.null`(reg[[type]])) {
      abort_typrtools(
        paste0(
          "unknown TypR type '" |> as.Character(),
          type,
          "' in " |> as.Character(),
          format_env(env)
        ),
        "typrtools_unknown_type" |> as.Character(),
        type
      )
    } else {
      entry_with_env(reg[[type]], env)
    }
  } |>
    as.State()
}) |>
  as.Generic()

#' @export
#' @method lookup_in default
`lookup_in.default` <- (function(env, type) {
  {
    `reg` <- registry_of(env)

    if (`is.null`(reg)) {
      abort_typrtools(
        paste0(
          format_env(env),
          " has no TypR registry (.typr_registry)" |> as.Character()
        ),
        "typrtools_no_registry" |> as.Character(),
        NULL
      )
    } else {
      lookup_type(reg, env, type)
    }
  } |>
    as.State()
}) |>
  as.Generic()

#' @export
#' @method check_type_arg default
`check_type_arg.default` <- (function(type) {
  {
    if (
      `is.character`(type) &&
        {
          length(type) == 1L |> as.Integer()
        } &&
        !anyNA(type) &&
        nzchar(type)
    ) {
      NULL
    } else {
      abort_typrtools(
        "`type` must be a single type name" |> as.Character(),
        "typrtools_bad_argument" |> as.Character(),
        NULL
      )
    }
  } |>
    as.State()
}) |>
  as.Generic()

#' @export
#' @method entry_of default
`entry_of.default` <- (function(reg, env, type) {
  {
    if (`is.null`(reg[[type]])) {
      NULL
    } else {
      entry_with_env(reg[[type]], env)
    }
  } |>
    as.State()
}) |>
  as.Generic()

#' @export
#' @method add_entry default
`add_entry.default` <- (function(hits, ns, entry) {
  {
    if (`is.null`(entry)) {
      hits
    } else {
      `[[<-`(hits, ns, entry)
    }
  } |>
    as.State()
}) |>
  as.Generic()

# the entry of `type` in the registry of the calling package, or NULL
#' @export
#' @method caller_entry default
`caller_entry.default` <- (function(type, caller) {
  {
    `top` <- topenv(caller)

    `usable` <- !identical(top, base::globalenv()) && has_registry(top)

    if (usable) {
      entry_of(registry_of(top), top, type)
    } else {
      NULL
    }
  } |>
    as.State()
}) |>
  as.Generic()

#' @export
#' @method add_hit default
`add_hit.default` <- (function(hits, ns, type) {
  {
    `nsenv` <- asNamespace(ns)

    if (has_registry(nsenv)) {
      add_entry(hits, ns, entry_of(registry_of(nsenv), nsenv, type))
    } else {
      hits
    }
  } |>
    as.State()
}) |>
  as.Generic()

#' @export
#' @method find_hits default
`find_hits.default` <- (function(type) {
  {
    `hits` <- list() |> as.Generic() |> as.State()

    for (ns in base::loadedNamespaces()) {
      {
        hits <- add_hit(hits, ns, type)
      }
    }
    hits
  } |>
    as.State()
}) |>
  as.Generic()

#' @export
#' @method one_hit default
`one_hit.default` <- (function(hits, type) {
  {
    if (length(hits) == 1L |> as.Integer()) {
      hits[[1L |> as.Integer()]]
    } else {
      abort_typrtools(
        paste0(
          "type '" |> as.Character(),
          type,
          "' is declared by several packages (" |> as.Character(),
          paste(names(hits), collapse = ", " |> as.Character()),
          "); pass `package =`" |> as.Character()
        ),
        "typrtools_ambiguous_type" |> as.Character(),
        type
      )
    }
  } |>
    as.State()
}) |>
  as.Generic()

#' @export
#' @method resolve_loaded default
`resolve_loaded.default` <- (function(type) {
  {
    `hits` <- find_hits(type)

    if (length(hits) == 0L |> as.Integer()) {
      abort_typrtools(
        paste0(
          "unknown TypR type '" |> as.Character(),
          type,
          "': no loaded package declares it" |> as.Character()
        ),
        "typrtools_unknown_type" |> as.Character(),
        type
      )
    } else {
      one_hit(hits, type)
    }
  } |>
    as.State()
}) |>
  as.Generic()

#' @export
#' @method resolve_global default
`resolve_global.default` <- (function(type, caller) {
  {
    `own` <- caller_entry(type, caller)

    if (`is.null`(own)) {
      resolve_loaded(type)
    } else {
      own
    }
  } |>
    as.State()
}) |>
  as.Generic()

#' @export
#' @method resolve_in default
`resolve_in.default` <- (function(type, env, caller) {
  {
    if (`is.null`(env)) {
      resolve_global(type, caller)
    } else {
      lookup_in(env, type)
    }
  } |>
    as.State()
}) |>
  as.Generic()

#' @param type \code{T}
#' @param package \code{any}
#' @param caller \code{any}
#' @return \code{any}
#' @export
#' @method resolve_type default
`resolve_type.default` <- (function(type, package, caller) {
  {
    check_type_arg(type)
    resolve_in(type, package_env(package), caller)
  } |>
    as.State()
}) |>
  as.Generic()

# the generated function named in a registry entry, or a classed error
#' @export
#' @method role_hint character
`role_hint.character` <- (function(role) {
  {
    if (role == "coercer" |> as.Character()) {
      " (declare it with `#! coerce` in the .ty source)" |> as.Character()
    } else {
      "" |> as.Character()
    }
  } |>
    as.Character()
}) |>
  as.Function31()

#' @export
#' @method missing_role default
`missing_role.default` <- (function(entry, role) {
  {
    abort_typrtools(
      paste0(
        "type '" |> as.Character(),
        entry[["name" |> as.Character()]],
        "' has no generated " |> as.Character(),
        role,
        role_hint(role)
      ),
      paste0("typrtools_no_" |> as.Character(), role),
      entry[["name" |> as.Character()]]
    )
  } |>
    as.Empty0()
}) |>
  as.Generic()

#' @export
#' @method fetch_fn default
`fetch_fn.default` <- (function(entry, role) {
  {
    get0(
      entry[[role]],
      envir = entry[["env" |> as.Character()]],
      mode = "function" |> as.Character(),
      inherits = TRUE |> as.Boolean()
    )
  } |>
    as.State()
}) |>
  as.Generic()

#' @param entry \code{T}
#' @param role \code{char}
#' @return \code{any}
#' @export
#' @method generated_fn default
`generated_fn.default` <- (function(entry, role) {
  {
    if (`is.null`(entry[[role]])) {
      missing_role(entry, role)
    } else {
      fetch_fn(entry, role)
    }
  } |>
    as.State()
}) |>
  as.Generic()

# ---- api.R ----
#' @param x \code{T}
#' @param type \code{any}
#' @param package \code{any}
#' @return \code{T}
#' @export
#' @method validate default
`validate.default` <- (function(x, type, package = NULL) {
  {
    `entry` <- resolve_type(type, package, `parent.frame`())

    `do.call`(
      generated_fn(entry, "validator" |> as.Character()),
      struct(list(x), 'Tuple') |> as.Generic()
    )
    x
  } |>
    as.Generic()
}) |>
  as.Generic()

#' @param x \code{T}
#' @param type \code{any}
#' @param package \code{any}
#' @return \code{any}
#' @export
#' @method coerce default
`coerce.default` <- (function(x, type, package = NULL) {
  {
    `entry` <- resolve_type(type, package, `parent.frame`())

    `do.call`(
      generated_fn(entry, "coercer" |> as.Character()),
      struct(list(x), 'Tuple') |> as.Generic()
    )
  } |>
    as.State()
}) |>
  as.Generic()

# `fields` is the list of arguments of the generated constructor: TypR has no
# `...` parameter, so `construct("User", id = 1L)` became `construct("User", list(id = 1L))`.
#' @param type \code{T}
#' @param fields \code{any}
#' @param package \code{any}
#' @return \code{any}
#' @export
#' @method construct default
`construct.default` <- (function(
  type,
  fields = list() |> as.Generic(),
  package = NULL
) {
  {
    `entry` <- resolve_type(type, package, `parent.frame`())

    `do.call`(generated_fn(entry, "constructor" |> as.Character()), fields)
  } |>
    as.State()
}) |>
  as.Generic()

# ---- types() ----
#' @export
`as_na_char` <- (function() {
  {
    `as.character`(NA)
  } |>
    as.State()
}) |>
  as.Function50()

#' @export
#' @method entry_row default
`entry_row.default` <- (function(e) {
  {
    `data.frame`(
      name = e[["name" |> as.Character()]],
      kind = e[["kind" |> as.Character()]],
      package = or_else(e[["package" |> as.Character()]], as_na_char()),
      validator = or_else(e[["validator" |> as.Character()]], as_na_char()),
      coercer = or_else(e[["coercer" |> as.Character()]], as_na_char()),
      stringsAsFactors = FALSE |> as.Boolean()
    )
  } |>
    as.State()
}) |>
  as.Generic()

#' @export
#' @method no_registry default
`no_registry.default` <- (function(env) {
  {
    abort_typrtools(
      paste0(
        format_env(env),
        " has no TypR registry (.typr_registry)" |> as.Character()
      ),
      "typrtools_no_registry" |> as.Character(),
      NULL
    )
  } |>
    as.Empty0()
}) |>
  as.Generic()

#' @export
#' @method env_rows default
`env_rows.default` <- (function(env) {
  {
    `reg` <- registry_of(env)

    if (`is.null`(reg)) {
      no_registry(env)
    } else {
      unname(lapply(reg, entry_row))
    }
  } |>
    as.State()
}) |>
  as.Generic()

#' @export
#' @method add_registry_env default
`add_registry_env.default` <- (function(envs, env) {
  {
    if (has_registry(env)) {
      append(envs, struct(list(env), 'Tuple') |> as.Generic())
    } else {
      envs
    }
  } |>
    as.State()
}) |>
  as.Generic()

#' @export
`loaded_with_registry` <- (function() {
  {
    `envs` <- list() |> as.Generic() |> as.State()

    for (ns in base::loadedNamespaces()) {
      {
        envs <- add_registry_env(envs, asNamespace(ns))
      }
    }
    envs
  } |>
    as.State()
}) |>
  as.Function50()

#' @export
#' @method selected_envs default
`selected_envs.default` <- (function(package) {
  {
    if (`is.null`(package)) {
      loaded_with_registry()
    } else {
      struct(list(package_env(package)), 'Tuple') |> as.Generic()
    }
  } |>
    as.State()
}) |>
  as.Generic()

#' @export
#' @method all_rows default
`all_rows.default` <- (function(envs) {
  {
    `do.call`(c, lapply(envs, env_rows))
  } |>
    as.State()
}) |>
  as.Generic()

#' @export
`empty_types` <- (function() {
  {
    `data.frame`(
      name = character(),
      kind = character(),
      package = character(),
      validator = character(),
      coercer = character(),
      stringsAsFactors = FALSE |> as.Boolean()
    )
  } |>
    as.State()
}) |>
  as.Function50()

#' @export
#' @method sorted_types default
`sorted_types.default` <- (function(rows) {
  {
    `out` <- `do.call`(rbind, rows)

    `[`(
      out,
      order(
        out[["package" |> as.Character()]],
        out[["name" |> as.Character()]]
      ),
      TRUE |> as.Boolean(),
      drop = FALSE |> as.Boolean()
    )
  } |>
    as.State()
}) |>
  as.Generic()

#' @param package \code{T}
#' @return \code{any}
#' @export
#' @method types default
`types.default` <- (function(package = NULL) {
  {
    `rows` <- all_rows(selected_envs(package))

    if (length(rows) == 0L |> as.Integer()) {
      empty_types()
    } else {
      sorted_types(rows)
    }
  } |>
    as.State()
}) |>
  as.Generic()

# ---- type_info() and its print method ----
TypeInfo <- function(name, .spread = NULL) {
  explicit <- list()
  if (!missing(name)) {
    explicit[["name"]] <- name
  }
  x <- typr_spread_record(explicit, .spread)
  as.TypeInfo(x)
}
as.TypeInfo <- function(x) {
  if (!inherits(x, "TypeInfo")) {
    class(x) <- c("TypeInfo", "list")
  }
  x <- validate_TypeInfo(x)
  x <- validate(x)
  x
}
validate_TypeInfo <- function(x) {
  required_fields <- c("name")
  missing_fields <- setdiff(required_fields, names(x))
  if (length(missing_fields) > 0) {
    missing <- missing_fields[[1]]
    message <- paste0(
      "Validation failed for type TypeInfo: missing fields: ",
      paste(missing_fields, collapse = ", ")
    )
    typr_fail("TypeInfo", missing, "missing_field", missing, "missing", message)
  }
  if (!inherits(x[["name"]], "character")) {
    typr_fail(
      "TypeInfo",
      "name",
      "wrong_class",
      "character",
      class(x[["name"]])[1],
      "Validation failed for type TypeInfo: field 'name' must be of class character"
    )
  }
  if (anyNA(x[["name"]])) {
    typr_fail(
      "TypeInfo",
      "name",
      "na",
      "character",
      "NA",
      "Validation failed for type TypeInfo: field 'name' must not contain NA"
    )
  }
  x
}

#' @param type \code{T}
#' @param package \code{any}
#' @return \code{any}
#' @export
#' @method type_info default
`type_info.default` <- (function(type, package = NULL) {
  {
    `entry` <- resolve_type(type, package, `parent.frame`())

    structure(
      `[[<-`(entry, "env" |> as.Character(), NULL),
      class = c(
        "TypeInfo" |> as.Character(),
        "typrtools_type_info" |> as.Character()
      )
    )
  } |>
    as.State()
}) |>
  as.Generic()

#' @export
#' @method if_open default
`if_open.default` <- (function(open, strict, loose) {
  {
    if (isTRUE(open)) {
      strict
    } else {
      loose
    }
  } |>
    as.State()
}) |>
  as.Generic()

#' @export
#' @method bound_text default
`bound_text.default` <- (function(v, open, strict, loose) {
  {
    if (`is.null`(v) || `is.infinite`(v)) {
      NULL
    } else {
      paste0(if_open(open, strict, loose), v)
    }
  } |>
    as.State()
}) |>
  as.Generic()

#' @param r \code{T}
#' @return \code{char}
#' @export
#' @method format_refinement default
`format_refinement.default` <- (function(r) {
  {
    `lo` <- bound_text(
      r[["lo" |> as.Character()]],
      r[["lo_open" |> as.Character()]],
      "> " |> as.Character(),
      ">= " |> as.Character()
    )

    `hi` <- bound_text(
      r[["hi" |> as.Character()]],
      r[["hi_open" |> as.Character()]],
      "< " |> as.Character(),
      "<= " |> as.Character()
    )

    paste(append(lo, hi), collapse = " & " |> as.Character())
  } |>
    as.Character()
}) |>
  as.Generic()

#' @export
#' @method with_base default
`with_base.default` <- (function(shown, f) {
  {
    if (
      !`is.null`(f[["base" |> as.Character()]]) &&
        !identical(f[["base" |> as.Character()]], shown)
    ) {
      paste0(shown, " = " |> as.Character(), f[["base" |> as.Character()]])
    } else {
      shown
    }
  } |>
    as.State()
}) |>
  as.Generic()

#' @export
#' @method with_enum default
`with_enum.default` <- (function(shown, f) {
  {
    if (`is.null`(f[["enum" |> as.Character()]])) {
      shown
    } else {
      paste0(
        shown,
        " (" |> as.Character(),
        paste0(
          "\"" |> as.Character(),
          f[["enum" |> as.Character()]],
          "\"" |> as.Character(),
          collapse = " | " |> as.Character()
        ),
        ")" |> as.Character()
      )
    }
  } |>
    as.State()
}) |>
  as.Generic()

#' @export
#' @method with_refine default
`with_refine.default` <- (function(shown, f) {
  {
    if (`is.null`(f[["refine" |> as.Character()]])) {
      shown
    } else {
      paste0(
        shown,
        " (" |> as.Character(),
        format_refinement(f[["refine" |> as.Character()]]),
        ")" |> as.Character()
      )
    }
  } |>
    as.State()
}) |>
  as.Generic()

#' @export
#' @method with_optional default
`with_optional.default` <- (function(shown, f) {
  {
    if (isTRUE(f[["optional" |> as.Character()]])) {
      paste0(shown, " | na" |> as.Character())
    } else {
      shown
    }
  } |>
    as.State()
}) |>
  as.Generic()

#' @export
#' @method as_char default
`as_char.default` <- (function(x) {
  {
    paste0(x)
  } |>
    as.State()
}) |>
  as.Generic()

#' @export
#' @method describe_type default
`describe_type.default` <- (function(f) {
  {
    `shown` <- as_char(or_else(
      f[["type" |> as.Character()]],
      "?" |> as.Character()
    ))

    with_optional(with_refine(with_enum(with_base(shown, f), f), f), f)
  } |>
    as.State()
}) |>
  as.Generic()

#' @export
#' @method print_role default
`print_role.default` <- (function(x, role) {
  {
    cat(sprintf(
      "  %-12s %s\n" |> as.Character(),
      paste0(role, ":" |> as.Character()),
      or_else(x[[role]], "-" |> as.Character())
    ))
  } |>
    as.Empty0()
}) |>
  as.Generic()

#' @export
#' @method field_of default
`field_of.default` <- (function(x, nm) {
  {
    `[[`(x[["fields" |> as.Character()]], nm)
  } |>
    as.State()
}) |>
  as.Generic()

#' @export
#' @method print_field default
`print_field.default` <- (function(x, nm) {
  {
    cat(
      "    " |> as.Character(),
      nm,
      ": " |> as.Character(),
      describe_type(field_of(x, nm)),
      "\n" |> as.Character(),
      sep = "" |> as.Character()
    )
  } |>
    as.Empty0()
}) |>
  as.Generic()

#' @export
#' @method print_fields default
`print_fields.default` <- (function(x) {
  {
    cat("  fields:\n" |> as.Character())
    for (nm in names(x[["fields" |> as.Character()]])) {
      {
        print_field(x, nm)
      }
    }
  } |>
    as.Empty0()
}) |>
  as.Generic()

#' @export
#' @method print_base default
`print_base.default` <- (function(x) {
  {
    if (!`is.null`(x[["base" |> as.Character()]])) {
      cat(
        "  " |> as.Character(),
        describe_type(x),
        "\n" |> as.Character(),
        sep = "" |> as.Character()
      )
    } else {
      cat("" |> as.Character())
    }
  } |>
    as.Empty0()
}) |>
  as.Generic()

#' @export
#' @method print_body default
`print_body.default` <- (function(x) {
  {
    if (length(x[["fields" |> as.Character()]]) > 0L |> as.Integer()) {
      print_fields(x)
    } else {
      print_base(x)
    }
  } |>
    as.Empty0()
}) |>
  as.Generic()

#' @export
#' @method as_any default
`as_any.default` <- (function(x) {
  {
    x
  } |>
    as.State()
}) |>
  as.Generic()

#' @param x \code{TypeInfo}
#' @return \code{any}
#' @export
#' @method print TypeInfo
`print.TypeInfo` <- (function(x) {
  {
    `i` <- as_any(x)

    cat(
      "<TypR type> " |> as.Character(),
      i[["name" |> as.Character()]],
      " (" |> as.Character(),
      i[["kind" |> as.Character()]],
      ")\n" |> as.Character(),
      sep = "" |> as.Character()
    )
    cat(
      "  package:     " |> as.Character(),
      or_else(i[["package" |> as.Character()]], "<unknown>" |> as.Character()),
      "\n" |> as.Character(),
      sep = "" |> as.Character()
    )
    for (role in c(
      "constructor" |> as.Character(),
      "validator" |> as.Character(),
      "coercer" |> as.Character()
    )) {
      {
        print_role(i, role)
      }
    }
    print_body(i)
    invisible(i)
  } |>
    as.State()
}) |>
  as.Generic()

# ---- compile.R ----
#' @export
`no_binary` <- (function() {
  {
    abort_typrtools(
      "the `typr` binary was not found. Install it, or set options(typrtools.typr = \"/path/to/typr\")." |>
        as.Character(),
      "typrtools_no_binary" |> as.Character(),
      NULL
    )
  } |>
    as.Empty0()
}) |>
  as.Function51()

#' @export
#' @method binary_or_abort default
`binary_or_abort.default` <- (function(typr) {
  {
    if (nzchar(typr)) {
      typr
    } else {
      no_binary()
    }
  } |>
    as.State()
}) |>
  as.Generic()

# the explicit `typr`, then options(typrtools.typr), then the PATH
#' @param typr \code{T}
#' @return \code{any}
#' @export
#' @method find_typr default
`find_typr.default` <- (function(typr = NULL) {
  {
    binary_or_abort(or_else(
      typr,
      or_else(
        base::getOption(to_native("typrtools.typr" |> as.Character())),
        `Sys.which`("typr" |> as.Character())
      )
    ))
  } |>
    as.State()
}) |>
  as.Generic()

#' @export
#' @method bad_path default
`bad_path.default` <- (function(path) {
  {
    abort_typrtools(
      paste0("`path` is not a directory: " |> as.Character(), path),
      "typrtools_bad_argument" |> as.Character(),
      NULL
    )
  } |>
    as.Empty0()
}) |>
  as.Generic()

#' @export
#' @method run_in default
`run_in.default` <- (function(args, path, typr) {
  {
    `old` <- from_char(base::setwd(to_native(path)))

    `out` <- `suppressWarnings`(system2(
      typr,
      args,
      TRUE |> as.Boolean(),
      TRUE |> as.Boolean(),
      "" |> as.Character()
    ))

    from_char(base::setwd(to_native(old)))
    list(
      status = or_else(
        attr(out, "status" |> as.Character()),
        0L |> as.Integer()
      ),
      output = `as.character`(out)
    ) |>
      as.Generic()
  } |>
    as.State()
}) |>
  as.Generic()

# Run `typr <args>` in `path`. Arguments are passed as a vector to the process.
#' @param args \code{T}
#' @param path \code{any}
#' @param typr \code{any}
#' @return \code{any}
#' @export
#' @method run_typr default
`run_typr.default` <- (function(args, path, typr) {
  {
    if (`dir.exists`(path)) {
      run_in(args, path, typr)
    } else {
      bad_path(path)
    }
  } |>
    as.State()
}) |>
  as.Generic()

#' @export
#' @method compile_error character
`compile_error.character` <- (function(what, res) {
  {
    stop(structure(
      list(
        message = paste(
          append(what, res[["output" |> as.Character()]]),
          collapse = "\n" |> as.Character()
        ),
        call = NULL,
        type = NULL,
        output = res[["output" |> as.Character()]]
      ) |>
        as.Generic(),
      class = c(
        "typrtools_compile_error" |> as.Character(),
        "typrtools_error" |> as.Character(),
        "error" |> as.Character(),
        "condition" |> as.Character()
      )
    ))
  } |>
    as.Empty0()
}) |>
  as.Function8()

#' @export
#' @method compile_done default
`compile_done.default` <- (function(res) {
  {
    message(paste(tail(res[["output" |> as.Character()]], 1L |> as.Integer())))
    invisible(res[["output" |> as.Character()]])
  } |>
    as.State()
}) |>
  as.Generic()

#' @export
#' @method compile_result default
`compile_result.default` <- (function(res) {
  {
    if (`as.integer`(res[["status" |> as.Character()]]) == 0L |> as.Integer()) {
      compile_done(res)
    } else {
      compile_error("`typr build` failed:" |> as.Character(), res)
    }
  } |>
    as.State()
}) |>
  as.Generic()

#' @param path \code{T}
#' @param typr \code{any}
#' @return \code{any}
#' @export
#' @method compile_types default
`compile_types.default` <- (function(
  path = "." |> as.Character(),
  typr = NULL
) {
  {
    compile_result(run_typr("build" |> as.Character(), path, find_typr(typr)))
  } |>
    as.State()
}) |>
  as.Generic()

#' @export
#' @method check_differs integer
`check_differs.integer` <- (function(status, res) {
  {
    if (status == 1L |> as.Integer()) {
      structure(
        FALSE |> as.Boolean(),
        output = res[["output" |> as.Character()]]
      )
    } else {
      compile_error("`typr build --check` failed:" |> as.Character(), res)
    }
  } |>
    as.State()
}) |>
  as.Generic()

#' @export
#' @method check_result default
`check_result.default` <- (function(res) {
  {
    `status` <- `as.integer`(res[["status" |> as.Character()]])

    if (status == 0L |> as.Integer()) {
      TRUE |> as.Boolean()
    } else {
      check_differs(status, res)
    }
  } |>
    as.State()
}) |>
  as.Generic()

#' @param path \code{T}
#' @param typr \code{any}
#' @return \code{any}
#' @export
#' @method check_generated default
`check_generated.default` <- (function(
  path = "." |> as.Character(),
  typr = NULL
) {
  {
    check_result(run_typr(
      c("build" |> as.Character(), "--check" |> as.Character()),
      path,
      find_typr(typr)
    ))
  } |>
    as.State()
}) |>
  as.Generic()
