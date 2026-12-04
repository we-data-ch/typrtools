+++
title = "The package is named typrtools"
status = "accepted"
date = "2026-12-03"
tags = ["packaging"]
docs = ["rfcs/0000-project-idea.md"]
proposed_by = "human:Fabrice"
validated_by = "human:Fabrice"
+++

## Context

`rfcs/0000-project-idea.md` (D1) proposed the name `typr` for the R package. The project was created as `typrtools` (`DESCRIPTION`, `uvr.toml`), and `typr` is already the name of the compiler's CLI, so a package of the same name would be easy to confuse with it.

## Decision

The R package is named `typrtools`. Its API is called as `typrtools::validate()`, `typrtools::coerce()`, `typrtools::construct()`, `typrtools::type_info()` and so on.

## Alternatives considered

- `typr`: matches the RFC draft, but collides with the CLI name in documentation and search results.

## Consequences

Documentation and examples use the `typrtools::` prefix. The RFC draft originally said `typr::`; it has been updated to match.

## Revisions

- 2026-12-03: Status proposed -> accepted: chosen by the maintainer
- 2026-12-03: RFC draft updated from typr:: to typrtools:: everywhere
