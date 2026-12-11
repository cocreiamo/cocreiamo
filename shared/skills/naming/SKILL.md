---
name: naming
description: "Use when creating or reviewing a name of any kind (a file, command, query, event, function, test, requirement, branch, commit, workflow, variable, label, image, capability, translation key), adding a class of names, or when `mise run naming:check` fails: name the role with the standard vocabulary, keep the domain in its fence, let the check refuse the shape and the review judge the meaning."
metadata:
  family: organization
  paths: "standards/naming.toml, mise-tasks/naming/**, **/contexts/**, **/commands/**, **/queries/**, **/events/**, **/i18n/**, **/locales/**"
---

# Naming

A name is the interface between people, agents and tools. Every named thing belongs to one declared class, every class has one formula, and a name that fits no formula is the violation. In one line: name the role with the standard vocabulary, keep the domain in its fence, let the machine check the shape and people check the meaning.

## Use this when

- Creating a name of any kind, or finding one that is misleading.
- Adding a class of names, or a repository's own `naming.toml`.
- Naming a command, a query, an event, a function that configures or reads the injector, a piece of generic code, or a key of a translation file.
- Reviewing a pull request: the meaning of its names is judged there (rule 21).

## Rules

1. **A name says the role, never the product, the tool or the value behind it** (`access`, not the identity provider's name). A product's name appears only where it is the thing: an adapter, a fork, a technology skill. A name outlives the values it holds, so ask: if the value changes, is the name still true? If not, move the value into a parameter or into data. Bad: `speakItalian()`, false the day English arrives. Good: `provideLocale(locale)`.
2. **A name is the identifier.** No number beside it, unless a tool imposes one (a record's number, a task's); a requirement is its name, and its file, its test and its package are the same words in the case of their class.
3. **Terms come from the glossary** (`Terms` of the repository's `AGENTS.md`). A term not there is not coined: it enters the glossary first. A misleading name is a defect, fixed at its root.
4. **The form tells the class**: kebab case for files and commands, camel case for TypeScript values and for a requirement or an attribute, Pascal case for TypeScript types, snake case only for what an existing tool imposes (the name of a verification `test_<requirement>`), Pascal case for a port, upper case for a variable, a date and a slug for a record. Lower case and ASCII; the separator is fixed per class.
5. **One concept, one name everywhere**: directory, command area, test area, requirement, package.
6. **Names sort meaningfully** (a date or an area first), and a list of names is kept sorted.
7. **A rename is one change.** An alias stays only where an outside reference exists, with an end (`skills/recording-decisions/SKILL.md`, rule 6).
8. **No abbreviation outside the glossary; every class has a bound on length.**
9. **A formula** has: the class; where its members are discovered; the grammar, as named parts (`<area>:<verb>[-<object>]`); the pattern derived from it; an example and a counter-example; the owner; the check. It is one table of a register.
10. **Owners.** Enabling declares the classes common to all repositories, in `standards/naming.toml` here. Platform declares those of the shared mechanisms and of anything on the hosting platform or in the cloud; a class it has not yet declared is listed as pending. A product declares its own, in its own `naming.toml`, and owns what it publishes (`image-name`, `image-tag`).
11. **Enforcement, cheapest first** (`skills/writing-fitness-functions/SKILL.md`). By construction: a generator or template that produces the name, so that none is typed. Else the static check `mise run naming:check`, which discovers the members, never from a list kept by hand, and compares each with the pattern of its class. A name the files cannot show (branch, commit, pull request, platform object, tag) is checked with `--live`, at the review moment and not on a commit.
12. **A thing that fits no class fails**: "declare its class or rename it". A class with no member found is not declared: a repository removes it.
13. **A product's `naming.toml`** adds classes of scope `repository`, and to a class of the organization only its legacy fields (`legacy_pattern`, `legacy_end`, `legacy_max`) and `accepted_names`, each `NAME: the consumer that fixes it`. It may not loosen a pattern. The legacy count is a ratchet: `legacy_max` is the count today; the check fails above it and, in files, below it until it is lowered. The product calls the check through its `shared/` pointer, and the check reads both files.
14. **A formula changes by pull request**, with the names it breaks counted per repository in the description.
15. Unverified: **parts of speech, outside the shapes of rule 20.** A task's verb and a requirement's property are judged by the review, not by a pattern; abbreviations, glossary terms and that one concept keeps one name across classes are not checked; a live class is capped but not held to its count.
16. **No new term is coined;** terms live in `GLOSSARY.md` and a misleading name is a defect. The glossary check is a later work item (learning `2026-11-28-no-coined-terms`).
17. **Generic code knows neither the domain nor the brand.** A runtime, an engine or a projection speaks of rows, views, commands and fields, never of listings or contacts; a framework that contains a product's name is not a framework. Bad: `renderListingRow(listing)` in the engine, `AcmeTable` in a shared library. Good: `renderRow(row)` in the engine, `Table`.
18. **The domain lives in one place, `contexts/`, and there its names are mandatory.** Inside a context a generic word hides the meaning: name the thing as the domain does. Bad: `contexts/listings/commands/UpdateItem.ts`. Good: `contexts/listings/commands/PublishListing.ts`.
19. **Standard vocabulary first, invented vocabulary second.** When the framework, the platform or a known pattern already names the thing, use that name: `provideX`, `injectX`, `withX` (Angular), `XPort` and `XAdapter` in code (ports and adapters; a port of a model is named by its role alone, class `port`), `locale`, `messages`. A standard name needs no documentation; an invented one must be explained to every newcomer, and enters the glossary first (rule 16). Bad: `setupLanguageStuff()`, `LanguageThing`. Good: `provideLocale()`, `TranslationPort`. Unverified: no page of ports and adapters was read for the suffixes.
20. **The shape of a name tells the kind of thing**, and the register refuses a wrong shape (`mise run naming:check`, classes `domain-command`, `domain-query`, `domain-event`, `provider-function`, `reader-function`; requirement `theShapeOfANameTellsItsKind`). A command is an imperative verb and a noun, exported from a `commands/` folder: bad `ListingPublished`, good `PublishListing`. A query starts with `Get`, `List` or `Search`, exported from `queries/`: bad `ListingsQuery`, good `ListListings`. An event is a noun and a past participle, exported from `events/`: bad `PublishListing`, good `ListingPublished`. A function that returns providers configures, and is `provideX` or `configureX`: bad `speakItalian`, good `provideLocale`. A function that returns what the injector holds reads, and is `injectX` or `getX`: bad `currentLocale`, good `injectLocale`. The check finds a member by where it is declared (the folder, the return type, a body that returns `inject(`), so put each kind where the check looks.
21. **Meaning is judged in review, never by a rule.** "Does this name state the role?" and "is this word from the domain?" are questions of meaning, where a list or a regular expression fails both ways; ask them of every new name in the review, with rules 1, 17, 18 and 19 as the criteria. Only the shape of rule 20 is a check (decision `2026-12-10-meaning-is-reviewed-shape-is-checked`). Bad: a list of forbidden words in a linter. Good: the reviewer asks the questions of this skill.
22. **A name hard to find is a symptom: rethink the piece before the name.** When no honest name fits, the design is usually wrong. Bad: renaming `speakItalian` to `setLanguage` and keeping a fixed language in global state with texts outside the translation system. Good: a `provideLocale(locale)` that configures, an `injectLocale()` that reads, and the texts in the translation files.
23. **English in code, the user's language in texts.** Identifiers, comments and command names are English; what the user reads lives in translation files, under a key that states the role, never the text. Bad: `const messaggio = "Troppo corto"`, key `errors.troppo_corto`. Good: `messages["validation.too_small"]`.

## Questions to answer before proposing

- Which class is this, and is its formula in the register?
- Does the name say the role, and would it survive replacing the product or the value behind it?
- Is this generic code? Then does any name in it speak of the domain or a brand?
- Does the framework, the platform or a known pattern already have a name for this thing?
- Was the name hard to find, and is the piece itself the problem?
- Can a generator produce it instead of a person typing it?
- Is the class owned by the team that changes the things it names?

## Where the result goes

The class in `naming.toml` (the organization's: this repository; a product's: its own); the check and its tests in `mise-tasks/naming/` and `tests/`; a term in the glossary; a decision in [`decisions/`](../../../architecture/decisions).

## Sources

- https://learn.microsoft.com/en-us/dotnet/architecture/microservices/microservice-ddd-cqrs-patterns/microservice-application-layer-implementation-web-api: commands and their handlers; states that commands are imperatives, named with a verb in the imperative mood. Read 2026-12-10, version none.
- https://learn.microsoft.com/en-us/dotnet/architecture/microservices/microservice-ddd-cqrs-patterns/domain-events-design-implementation: domain events; states that an event's name is a past-tense verb, because an event happened in the past. Read 2026-12-10, version none.
- https://learn.microsoft.com/en-us/azure/architecture/patterns/cqrs: the pattern; commands are business tasks, not data updates; it states no naming of queries, so the `Get`, `List`, `Search` shape of rule 20 is the founder's, Unverified: as a published convention. Read 2026-12-10, version none.
- https://angular.dev/guide/di/defining-dependency-providers: the `provide` pattern of library authors (`provideRouter`, `provideHttpClient`) and the `with` features; shown by example, not stated as a naming rule. Read 2026-12-10, Angular version 22.3.3.
- https://angular.dev/guide/di/dependency-injection-context: where `inject()` works; the helper `injectNativeElement` shows the `inject` prefix by example, not as a rule. Read 2026-12-10, Angular version 22.3.3.
- https://angular.dev/style-guide: prefers `inject()` to constructor parameters; its naming section covers files only. Read 2026-12-10, Angular version 22.3.3.
