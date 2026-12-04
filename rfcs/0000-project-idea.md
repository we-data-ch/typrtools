# RFC : TypR Runtime for R

**Statut :** Draft  
**Date :** 3 décembre 2026  
**Projet :** TypR  
**Nom de travail du package :** `typr`  
**Type :** Extension de l'écosystème R  
**Objectif :** Rendre le système de types de TypR accessible aux développeurs R sans nécessiter l'adoption du langage TypR dans leurs applications.

---

# 1. Résumé

Cette RFC propose le développement d'un package R permettant d'exploiter le système de types de TypR dans des projets R traditionnels.

L'objectif est de fournir aux développeurs R des fonctionnalités de construction, de validation, de coercion et de manipulation de données fondées sur les déclarations de types TypR.

Le projet s'appuie sur une capacité déjà présente dans TypR : les déclarations de types génèrent automatiquement du code R correspondant, comprenant notamment des constructeurs, des validateurs et des fonctions de coercion.

Plutôt que de réimplémenter ces fonctionnalités dans R, le package exploitera directement les capacités du compilateur TypR pour produire du code R réutilisable.

Le principe architectural est le suivant :

**TypR définit les contrats, son compilateur génère les outils R, et R assure leur exécution.**

Cette approche permet aux développeurs de bénéficier du système de types de TypR sans nécessairement écrire leurs applications en TypR.

# 2. Motivation

R est largement utilisé pour le traitement de données, l'analyse statistique, la modélisation et le développement de packages.

Cependant, la manipulation des données repose souvent sur des structures relativement permissives. La validité des objets et le respect des contrats attendus dépendent fréquemment de vérifications réalisées manuellement dans les fonctions.

Plusieurs packages proposent déjà des mécanismes de validation :

- `checkmate` pour la vérification de types et de propriétés ;
- `vetr` pour la validation de structures ;
- `pointblank` pour la validation de données ;
- `schemate` pour la définition et la validation de schémas.

Ces solutions répondent à des besoins importants, mais elles possèdent leurs propres mécanismes de déclaration et de représentation des contraintes.

TypR dispose déjà d'un système de types avec des capacités de génération de code R.

Il serait donc intéressant de rendre ce système directement exploitable par les développeurs R, en évitant la duplication des mécanismes de validation et de coercion.

## 2.1. Vision

Le projet vise à rendre les types TypR utilisables comme un système de contrats pour les applications R.

Les développeurs pourraient définir leurs structures une seule fois dans TypR, puis exploiter les fonctionnalités générées directement depuis leur code R.

Cette approche permettrait notamment de :

- définir des structures de données réutilisables ;
- valider les entrées et sorties des fonctions ;
- contrôler les données reçues depuis des API ;
- garantir la conformité des configurations ;
- effectuer des conversions contrôlées ;
- partager des contrats entre plusieurs applications ;
- générer des schémas réutilisables dans d'autres environnements.

# 3. Objectifs

Le projet poursuit les objectifs suivants.

### 3.1. Réutiliser le système de types TypR

Le package ne doit pas introduire un second système de types indépendant.

Les déclarations, les règles de validation et les règles de coercion doivent provenir du compilateur TypR.

### 3.2. Fournir une interface R ergonomique

Les développeurs doivent pouvoir exploiter les fonctionnalités générées à partir de leur code R, sans avoir à connaître les détails internes du compilateur.

### 3.3. Préserver la compatibilité avec R

Les objets manipulés doivent rester des objets R natifs.

Le package ne doit pas imposer un nouveau système de représentation des données ni rendre nécessaire l'utilisation d'un runtime externe.

### 3.4. Faciliter l'intégration dans les packages R

Les déclarations TypR doivent pouvoir être intégrées dans le cycle de développement classique d'un package R.

### 3.5. Éviter la duplication des fonctionnalités

Le package doit exploiter les constructeurs, validateurs et fonctions de coercion déjà générés par TypR.

Il ne doit pas réimplémenter leur logique métier.

# 4. Périmètre fonctionnel

Le projet doit initialement se concentrer sur cinq domaines.

## 4.1. Construction d'objets

Les déclarations de types TypR permettent de générer automatiquement des constructeurs R.

Le package doit permettre d'exploiter ces constructeurs depuis R.

Exemple conceptuel :

```r
user <- typrtools::construct(
  "User",
  id = 42L,
  name = "Fabrice"
)
```

Le constructeur correspondant est celui produit par le compilateur TypR.

Le package peut également permettre l'utilisation directe des fonctions générées lorsque celles-ci sont exportées.

## 4.2. Validation

Le package doit fournir une interface permettant de valider un objet R par rapport à un type TypR.

Exemple :

```r
user <- list(
  id = 42L,
  name = "Fabrice"
)

typrtools::validate(user, "User")
```

La validation doit déléguer l'exécution au validateur généré par TypR.

En cas de succès, la fonction retourne l'objet validé.

En cas d'échec, elle produit une erreur structurée indiquant notamment :

- le type attendu ;
- la valeur ou le champ invalide ;
- le chemin permettant de localiser l'erreur ;
- la nature de l'incompatibilité.

La validation ne doit pas effectuer de coercion implicite.

## 4.3. Coercion et parsing

Le package doit exposer les fonctions de coercion générées par TypR.

Exemple :

```r
payload <- list(
  id = "42",
  name = "Fabrice"
)

user <- typrtools::coerce(payload, "User")
```

La fonction doit déléguer la conversion aux outils de coercion générés par le compilateur.

Il convient de distinguer clairement :

- **Validation :** vérifier qu'une valeur respecte un type.
- **Coercion :** convertir une valeur vers une représentation conforme.
- **Construction :** créer un nouvel objet respectant les contraintes d'un type.

Ces opérations doivent avoir des comportements prévisibles et documentés.

Les conversions impossibles doivent produire des erreurs explicites.

Le package ne doit pas modifier silencieusement les valeurs dans le cadre d'une simple validation.

## 4.4. Inspection des types

Une interface de réflexion doit permettre d'obtenir des informations sur les types disponibles.

Exemples d'informations accessibles :

- nom du type ;
- nature du type ;
- champs et propriétés ;
- types des champs ;
- caractère optionnel ;
- contraintes connues ;
- relations avec d'autres types ;
- fonctions générées associées.

Exemple d'interface envisagée :

```r
typrtools::type_info("User")
```

Cette fonctionnalité doit s'appuyer sur les informations sémantiques produites par le compilateur, plutôt que sur une analyse textuelle des fichiers TypR.

## 4.5. Intégration dans les tests

Le package doit faciliter l'utilisation des types TypR dans les tests R.

Une intégration avec `testthat` est souhaitable.

Exemple :

```r
test_that("user data respects its contract", {
  user <- list(
    id = 42L,
    name = "Fabrice"
  )

  expect_no_error(
    typrtools::validate(user, "User")
  )
})
```

Les erreurs de validation doivent pouvoir être testées grâce à leurs classes et à leurs propriétés structurées.

# 5. Architecture proposée

L'architecture doit exploiter le fonctionnement actuel du compilateur TypR.

Les déclarations TypR sont analysées par le binaire. Le compilateur génère ensuite les fonctions R associées aux types.

Ces fonctions constituent le véritable moteur d'exécution du package.

## 5.1. Vue d'ensemble

```text
             Projet R
                 |
                 |
          Fichiers TypR
                 |
                 v
          Binaire TypR
                 |
          Analyse sémantique
                 |
                 v
          Génération R
                 |
        +--------+--------+
        |        |        |
        v        v        v
    Constructors Validators Coercion
        |        |        |
        +--------+--------+
                 |
                 v
           Code R généré
                 |
                 v
          Package R typr
                 |
                 v
           Application R
```

## 5.2. Génération du code

Le binaire TypR doit rester responsable de :

- l'analyse des déclarations ;
- la résolution des types ;
- la vérification sémantique ;
- la génération des constructeurs ;
- la génération des validateurs ;
- la génération des fonctions de coercion ;
- la production des métadonnées nécessaires à la réflexion.

Le package R ne doit pas reproduire ces mécanismes.

Il doit simplement fournir une interface d'accès aux fonctions générées.

## 5.3. Registre des types

Une représentation des types disponibles doit être générée pour permettre leur résolution depuis R.

Ce registre doit notamment associer chaque type à ses fonctions générées.

Exemple conceptuel :

```r
registry <- list(
  User = list(
    constructor = "new_User",
    validator = "validate_User",
    coercer = "coerce_User"
  )
)
```

Cette représentation est illustrative. Le format définitif doit être déterminé à partir des conventions actuelles de génération du compilateur.

Le registre doit également permettre de distinguer les types appartenant au package courant de ceux provenant de dépendances.

La génération du registre doit être automatisée.

## 5.4. Absence de dépendance au binaire à l'exécution

Le package doit privilégier une architecture de génération à la compilation.

Le binaire TypR est utilisé pendant le développement du package pour générer les fichiers R.

Une fois les fichiers générés intégrés au package, les opérations de construction, validation et coercion doivent être exécutées directement en R.

Cela présente plusieurs avantages :

- aucun processus externe à démarrer à chaque validation ;
- aucune dépendance obligatoire au binaire pour les utilisateurs finaux ;
- intégration simplifiée avec CRAN ;
- compatibilité avec les environnements R classiques ;
- distribution de packages autonomes.

Le binaire reste donc un outil de développement et de génération, pas une dépendance du runtime.

# 6. Intégration dans la structure d'un package R

Le projet doit s'intégrer au fonctionnement conventionnel des packages R.

Une structure possible :

```text
myPackage/
|
+-- DESCRIPTION
+-- NAMESPACE
+-- R/
|   +-- user.R
|   +-- product.R
|   +-- zzz-typr-registry.R
|
+-- TypR/
|   +-- user.ty
|   +-- product.ty
|
+-- man/
+-- tests/
    +-- testthat/
```

Le dossier `TypR/` contient les déclarations de types.

Le dossier `R/` contient les fichiers R générés par le compilateur TypR ainsi que les éventuels wrappers du package.

Le fichier du registre est généré automatiquement.

La convention de compilation existante de TypR, qui transforme les fichiers du dossier `TypR/` en fichiers R dans `R/`, doit être réutilisée autant que possible.

## 6.1. Workflow de développement

Le workflow attendu est le suivant :

1. Le développeur déclare ou modifie ses types dans `TypR/`.
2. Il exécute la commande de compilation TypR.
3. Le compilateur génère les fichiers R correspondants.
4. Les fichiers générés sont disponibles dans `R/`.
5. Le développeur utilise les types et leurs fonctionnalités depuis son code R.
6. Les tests et la construction du package utilisent uniquement le code R généré.

Une fonction R dédiée pourrait simplifier ce workflow :

```r
typrtools::compile_types()
```

Cette fonction servirait de façade au binaire TypR et lancerait la compilation du projet courant.

Elle devrait vérifier la disponibilité du binaire et afficher des erreurs compréhensibles lorsque celui-ci est absent ou incompatible.

## 6.2. Installation du package

L'installation d'un package contenant des types TypR ne doit pas nécessiter le binaire TypR lorsque les fichiers R ont déjà été générés.

Les fichiers générés doivent être présents dans le package source distribué.

Il ne faut pas imposer de compilation TypR pendant `R CMD INSTALL`.

Cette contrainte est importante pour assurer une bonne intégration dans les workflows classiques de distribution des packages R.

# 7. API publique proposée

L'API ci-dessous représente une proposition initiale. Elle devra être ajustée en fonction des fonctions déjà disponibles dans le compilateur et des conventions de génération existantes.

| Fonction | Responsabilité |
|---|---|
| `compile_types()` | Compiler les déclarations TypR du projet |
| `validate()` | Valider un objet par rapport à un type |
| `coerce()` | Convertir un objet vers un type |
| `construct()` | Construire un objet à partir d'un type |
| `type_info()` | Obtenir les informations d'un type |
| `types()` | Lister les types disponibles |
| `check_generated()` | Vérifier la cohérence des fichiers générés |

Exemples d'utilisation :

```r
# Compiler les déclarations TypR
typrtools::compile_types()

# Valider un objet
typrtools::validate(data, "User")

# Effectuer une coercion
user <- typrtools::coerce(data, "User")

# Construire un objet
user <- typrtools::construct(
  "User",
  id = 42L,
  name = "Fabrice"
)

# Inspecter un type
typrtools::type_info("User")

# Lister les types
typrtools::types()
```

L'API publique doit rester relativement petite.

Les utilisateurs avancés doivent conserver la possibilité d'appeler directement les fonctions R générées par TypR.

# 8. Gestion des erreurs

Les erreurs produites par les validateurs doivent être cohérentes et exploitables par les applications.

Le package doit définir une hiérarchie d'erreurs identifiable par des classes R.

Exemple conceptuel :

```r
structure(
  list(
    message = "Invalid value for field 'id'",
    path = "User.id",
    expected = "int",
    actual = "character"
  ),
  class = c(
    "typr_validation_error",
    "error",
    "condition"
  )
)
```

Les erreurs doivent idéalement fournir des informations structurées indépendamment de leur représentation textuelle.

Cette distinction facilitera leur utilisation dans :

- les tests ;
- les API ;
- les applications Shiny ;
- les interfaces utilisateur ;
- les outils de diagnostic.

L'objectif est de permettre aux développeurs de traiter les erreurs programmatiquement plutôt que de devoir analyser leurs messages.

# 9. Compatibilité et sémantique

Le package doit respecter la sémantique du système de types TypR.

Il ne doit pas introduire de règles de validation concurrentes.

Une attention particulière doit être accordée aux différences entre les représentations de données de R et les types TypR.

Les cas suivants devront notamment être documentés et testés :

- `integer` et `numeric` ;
- valeurs manquantes (`NA`) ;
- valeurs nulles (`NULL`) ;
- vecteurs de longueur nulle ;
- vecteurs de longueur supérieure à un ;
- listes nommées ;
- data frames ;
- structures S3 ;
- classes et attributs R ;
- champs optionnels.

Les règles de coercion doivent être déterminées par TypR et non par des conversions implicites propres au package.

Le package devra également respecter la distinction entre validation d'une valeur et validation d'une structure complète.

# 10. Dépendances et distribution

Le package doit minimiser ses dépendances.

Le binaire TypR constitue une dépendance de développement.

Il n'est pas nécessairement une dépendance d'exécution.

Le code R généré doit pouvoir fonctionner dans un environnement R standard, sous réserve des dépendances éventuellement requises par les fonctionnalités générées.

## 10.1. Gestion des versions

Le package doit pouvoir identifier la version du compilateur ayant généré ses fichiers.

Il est recommandé d'enregistrer cette information dans les métadonnées de génération.

Une incompatibilité entre la version des fichiers générés et celle du package runtime doit produire un avertissement ou une erreur appropriée.

## 10.2. Compilation reproductible

La génération du code doit être reproductible.

À partir des mêmes déclarations TypR et de la même version du compilateur, les mêmes fichiers R doivent être produits.

Une commande de vérification doit permettre de détecter les fichiers générés obsolètes.

Cette fonctionnalité est importante pour les pipelines CI/CD et la maintenance des packages.

# 11. Sécurité et robustesse

La compilation doit être explicite.

Le package ne doit pas exécuter automatiquement un binaire provenant d'une source inconnue ou télécharger du code sans consentement.

Le lancement du compilateur doit utiliser une interface d'exécution de processus qui sépare correctement les arguments et évite la construction de commandes shell à partir de valeurs non fiables.

Les déclarations utilisées comme source de génération doivent être traitées comme du code source de confiance.

Les erreurs de compilation doivent être remontées au développeur sans masquer les diagnostics produits par TypR.

# 12. Fonctionnalités hors périmètre initial

Les fonctionnalités suivantes ne sont pas indispensables à la première version :

- remplacement du système de types R ;
- création d'un nouveau format universel d'objets ;
- exécution du code TypR dans R ;
- runtime dynamique interprétant les déclarations TypR ;
- génération automatique de toutes les interfaces API ;
- intégration avancée avec les systèmes de sérialisation ;
- génération de bindings pour d'autres langages.

Ces fonctionnalités pourront être considérées dans des RFC ultérieures.

# 13. Plan d'implémentation

Le développement devrait être progressif.

## Phase 1 — Inventaire des capacités existantes

Objectif : identifier précisément les fonctionnalités déjà produites par le compilateur.

Travaux :

- documenter les constructeurs générés ;
- documenter les validateurs générés ;
- documenter les fonctions de coercion ;
- identifier les conventions de nommage ;
- identifier les informations sémantiques disponibles ;
- déterminer les modalités d'accès aux types générés.

Livrable : spécification de l'interface entre le compilateur TypR et le package R.

## Phase 2 — Package minimal

Objectif : proposer une première intégration fonctionnelle.

Travaux :

- initialiser le package R ;
- implémenter la détection du binaire TypR ;
- implémenter `compile_types()` ;
- exposer les validateurs existants ;
- exposer les constructeurs ;
- exposer les fonctions de coercion ;
- ajouter les premières fonctions de diagnostic.

Livrable : package capable d'utiliser les types TypR dans un projet R.

## Phase 3 — Métadonnées et réflexion

Objectif : rendre les types accessibles dynamiquement.

Travaux :

- générer le registre des types ;
- implémenter `type_info()` ;
- implémenter `types()` ;
- prendre en charge la résolution des types provenant de dépendances ;
- gérer les conflits de noms.

Livrable : système d'accès et de réflexion sur les types.

## Phase 4 — Intégration dans l'écosystème R

Objectif : faciliter l'adoption.

Travaux :

- intégration `testthat` ;
- intégration avec les conventions des packages R ;
- documentation des fonctions générées ;
- vérification des fichiers générés ;
- documentation des workflows CI/CD.

Livrable : package utilisable dans des projets R conventionnels.

## Phase 5 — Extensions

Objectif : augmenter les possibilités d'interopérabilité.

Pistes :

- génération de JSON Schema ;
- génération de schémas OpenAPI ;
- validation de réponses API ;
- intégration Shiny ;
- outils de validation de data frames ;
- sérialisation et désérialisation ;
- génération de documentation à partir des types.

Ces extensions feront éventuellement l'objet de RFC spécifiques.

# 14. Critères d'acceptation

La première version peut être considérée comme fonctionnelle lorsque les conditions suivantes sont remplies :

1. Un développeur peut déclarer des types dans un dossier `TypR/` d'un package R.
2. Le binaire TypR peut compiler ces déclarations et générer les fichiers R correspondants.
3. Les constructeurs générés sont utilisables depuis R.
4. Les validateurs générés sont utilisables depuis R.
5. Les fonctions de coercion générées sont utilisables depuis R.
6. Le package peut résoudre les types à partir de leur nom.
7. Les erreurs de validation sont exploitables programmatiquement.
8. Le package peut être installé et utilisé sans disposer du binaire TypR, dès lors que le code R généré est présent.
9. Le workflow fonctionne avec les outils classiques de développement des packages R.
10. Les résultats de validation sont cohérents avec la sémantique du système de types TypR.

# 15. Décisions techniques à confirmer

Les points suivants devront être examinés pendant l'implémentation.

**D1 — Nom du package**

Le nom `typr` est proposé pour le package R. Il faudra vérifier sa disponibilité et sa compatibilité avec les conventions de distribution de R.

**D2 — Format du registre**

Déterminer si le compilateur doit générer une représentation JSON, un fichier R ou les deux.

La représentation R pourrait être privilégiée pour simplifier l'exécution.

**D3 — API publique**

Déterminer dans quelle mesure les fonctionnalités doivent être exposées par des fonctions génériques ou par les fonctions spécifiques générées pour chaque type.

**D4 — Résolution des types externes**

Définir comment les types exportés par un package R peuvent être utilisés dans un autre package dépendant de celui-ci.

**D5 — Gestion des versions**

Définir la politique de compatibilité entre le compilateur TypR, les fichiers générés et le package R.

**D6 — Vérification des fichiers générés**

Déterminer si la vérification de cohérence doit reposer sur les empreintes des fichiers sources, une comparaison du code généré ou une commande spécifique du compilateur.

# 16. Conclusion

Cette RFC propose de rendre le système de types TypR accessible à l'ensemble des développeurs R.

L'idée fondamentale est de tirer parti du travail déjà réalisé dans le compilateur TypR : les déclarations de types produisent déjà des constructeurs, des validateurs et des outils de coercion en R.

Le package ne doit donc pas reconstruire ces fonctionnalités, mais fournir une interface ergonomique, cohérente et intégrée à l'écosystème R.

Cette approche permet de dissocier deux usages complémentaires :

- TypR comme langage de programmation avec un système de types statique ;
- TypR comme système de définition de contrats et de validation pour les applications R.

Le résultat recherché est un système dans lequel un développeur peut profiter des garanties et des outils de TypR sans avoir à migrer son application vers un nouveau langage.

**TypR ne remplace pas R : il enrichit les possibilités de développement dans R.**
