.typr_registry <- list(
  Role = list(name = "Role", kind = "alias", package = "probe", exported = TRUE, constructor = "Role", validator = "validate_Role", coercer = NULL, fields = list(), base = "char", enum = c("admin", "user")),
  Age = list(name = "Age", kind = "alias", package = "probe", exported = TRUE, constructor = "Age", validator = "validate_Age", coercer = NULL, fields = list(), base = "int", refine = list(lo = 0L, lo_open = FALSE, hi = NULL, hi_open = FALSE)),
  User = list(name = "User", kind = "record", package = "probe", exported = TRUE, constructor = "User", validator = "validate_User", coercer = "coerce_User", fields = list(id = list(type = "int", optional = FALSE), role = list(type = "Role", optional = FALSE, base = "char", enum = c("admin", "user")), age = list(type = "Age", optional = FALSE, base = "int", refine = list(lo = 0L, lo_open = FALSE, hi = NULL, hi_open = FALSE)), nick = list(type = "char", optional = TRUE))),
  Batch = list(name = "Batch", kind = "record", package = "probe", exported = TRUE, constructor = "Batch", validator = "validate_Batch", coercer = "coerce_Batch", fields = list(ages = list(type = "array", optional = FALSE), note = list(type = "char", optional = TRUE)))
)
attr(.typr_registry, "generator") <- list(compiler = "0.7.1", schema_version = 2L, sources = "sha256:3639a8be3f2ff4f3451606cb07e703bcfdb73463d76014d65f5418adfc551394")
