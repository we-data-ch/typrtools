# RFC 0000 — Phase 1 : inventaire des capacités du compilateur

**Statut :** Draft
**Date :** 3 décembre 2026
**Compilateur testé :** `typr-cli 0.7.0`
**Méthode :** compilation de types de test (`record`, union littérale, tableau) dans un projet jetable, lecture de `R/*.R`, `typr schema`, exécution sous R.

Ce document remplit le livrable de la Phase 1 du RFC : ce que TypR génère déjà, et l'écart avec ce que le RFC suppose.

## 1. Ce que le compilateur génère

Pour `@pub type User <- list { id: int, name: char, tags: [char] };` :

| Artefact | Fichier | Rôle |
|---|---|---|
| `User(id, name, tags, .spread = NULL)` | `R/main.R` | Constructeur. Passe par `as.User`. |
| `as.User(x)` | `R/main.R` | Pose la classe `c("User","list")`, appelle `validate_User` puis le hook `validate()`. |
| `validate_User(x)` | `R/main.R` | Validateur : champs requis, `inherits()` par champ, `anyNA()`. Retourne `x`. |
| `validate(x, ...)` | `R/std.R` | Générique S3 (défaut : identité), hook utilisateur `validate.User`. |
| `.typr_register_tags(...)` | `R/types.R` | Enregistre les tags de type (liste plate de noms, std inclus). |
| `typr schema [--json]` | CLI | JSON versionné (`"version": 1`) des déclarations : `record`, `alias` + `enum`, `array`, champs imbriqués. |

Le constructeur est déjà exporté pour les types `@pub`. Les autres constructions du compilateur utiles au RFC : `typr build --edge` (cas limites par type), `typr build --checked` (assertions aux frontières), `typr check`.

## 2. Écarts avec les hypothèses du RFC

1. **Pas de fonction de coercion générée.** Le RFC (§1, §4.3) suppose des « fonctions de coercion générées ». Il n'existe que `as.User`, qui valide sans convertir : `as.User(list(id = "42", ...))` échoue (`field 'id' must be of class integer`). `coerce()` ne peut donc pas être un simple délégué : il faut soit une évolution du compilateur, soit une règle de coercion décrite dans le schéma.
2. **Pas de registre des types.** `.typr_register_tags` est une liste de tags, sans lien type → constructeur / validateur / coercer. Le registre du §5.3 est à créer côté compilateur (ou à dériver de `typr schema`).
3. **Erreurs non structurées.** Les validateurs appellent `stop("Validation failed for type User: field 'id' must be of class integer")` : un message texte, sans classe de condition, sans `path`, `expected`, `actual`. Le §8 (erreurs structurées) exige une modification du générateur ; le package ne peut pas le rattraper proprement en analysant les messages.
4. **Pas de validateur pour un alias scalaire.** Les *champs* sont vérifiés contre leur type complet (unions littérales, raffinements, tableaux, `| na`, enregistrements imbriqués : décisions 0038 et 0039). Mais `type Role <- "admin" | "user"` et `type Age <- int & (>= 0)` ne produisent aucun `validate_Role` / `validate_Age` : seuls les records, data frames et alias de tableaux (`validate_Tags`) en ont. On ne peut donc pas valider une valeur isolée par son nom de type.
5. **Cas du §9 à documenter, pas un défaut.** `[char]` désigne un vecteur de toute longueur : `"a"` est valide, c'est voulu. `num` accepte les entiers. Les `NA` sont rejetés sauf `| na`. (Le champ optionnel s'écrit `char | na`, pas `char?`, ce qui explique l'erreur de parseur que j'avais rencontrée.)
6. **Les fonctions générées sont chargées avec tout `std.R`** (génériques `add`, `map`, `filter`, `sum`, `t`, etc. dans `generic_functions.R`). Un package de contrats qui reprend ces fichiers hérite de ce bruit et de ses risques de collision de noms avec base R.

## 3. Ce qui est déjà exploitable

- `typr schema` fournit l'« information sémantique produite par le compilateur » demandée au §4.4 : `type_info()` et `types()` peuvent s'appuyer dessus, sans analyse textuelle des `.ty`.
- Les constructeurs et validateurs R générés fonctionnent sans le binaire à l'exécution (§5.4 respecté) : la génération est faite à la compilation.
- Le nommage est stable et régulier : `<Type>`, `as.<Type>`, `validate_<Type>`.

## 4. Conséquences pour les phases suivantes

- **Phase 2 :** `validate()` et `construct()` sont réalisables immédiatement par résolution de nom (`get0("validate_<Type>")`). `coerce()` est bloqué par l'écart 1.
- **Phase 3 :** le registre peut être généré par le package à partir de `typr schema` (option JSON → R) en attendant un support compilateur (décision D2).
- **Prérequis compilateur à ouvrir côté TypR** : (a) classe de condition `typr_validation_error` avec `path`/`expected`/`actual` ; (b) validateur pour les alias scalaires ; (c) décision sur la coercion (génération de `coerce_<Type>` ou métadonnée dans le schéma).

## 5. Points à trancher avec toi

- **Nom du package :** le projet s'appelle `typrtools` (DESCRIPTION), le RFC propose `typr` (D1). Le CLI s'appelle déjà `typr`, et un package CRAN du même nom risque de prêter à confusion.
- **Périmètre :** le RFC suppose des évolutions du compilateur (écarts 1 à 4). Veux-tu les traiter dans ce dépôt (si le compilateur y est accessible) ou les limiter au package R avec des contournements ?

## 6. Addendum : vérification de l'implémentation du RFC compilateur (`typr-cli 0.7.1`)

Testé sur un projet jetable (`Role`, `Age`, `User` avec `#! coerce`). **Conforme au RFC :** classes de condition (`typr_<kind>_error` + `typr_validation_error`) avec `type/path/kind/expected/actual`, messages inchangés, `validate_Role` / `validate_Age`, `.typr_registry`, `coerce_User`, `typr schema` v2, `typr build --check` (exit 0).

**Écarts constatés (à remonter au compilateur) :**

1. **`coerce_User` ne traverse pas les alias.** Avec `age: Age` (`Age <- int & (>= 0)`), `coerce_User(list(age = 3, ...))` échoue en `wrong_class` : `3` n'est pas converti en `3L`. Idem pour `3.5`, qui devrait donner `cannot_convert`, pas `wrong_class`. La table de conversion du RFC §4 ne s'applique qu'aux types de base directs.
2. **`fields = list()` dans le registre**, pour les records comme pour les alias. Le schéma JSON contient les champs, pas le registre : `type_info()` ne peut pas les lire depuis R.
3. **`sources = "sha256:"` est vide** dans l'attribut `generator`.
4. **`expected = "refinement"`** pour une violation de raffinement (le RFC prévoyait `">= 0"`), et le message d'un validateur de valeur nue dit `field ''`.

## 7. Addendum : vérification du RFC `contract-follow-ups` (`typr-cli 0.7.1`, 2026-12-04)

Les quatre écarts du §6 sont corrigés : `coerce_User` convertit `age = 3` en `3L` à travers `Age` et refuse `3.5` (`typr_cannot_convert_error`), le registre contient les champs (`type`, `optional`, `base`, `enum`, `refine`), `generator$sources` est un hash SHA-256, `expected` vaut `">= 0"` et le message d'une valeur nue dit `value`. `typr build --check` sort 1 quand les sources changent.

**Reste ouvert :**

1. **`typr_coerce_each` ne convertit pas les éléments d'un tableau.** `coerce_Batch(list(ages = c("1","2")))` échoue en `wrong_class` : dans `std.R`, `elements[[i]] <- helper(...)` assigne un entier dans le vecteur de caractères d'origine, qui le reconvertit en texte. L'erreur d'élément (`ages[2]`) fonctionne. Correction : travailler sur `as.list(x)` puis simplifier (`unlist`) en fin de boucle.
2. **Un champ tableau n'a pas son type d'élément dans le registre** : `ages = list(type = "array", optional = FALSE)`, sans `of`, alors que le schéma JSON l'a.
