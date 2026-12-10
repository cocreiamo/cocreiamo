---
name: modeling-data-types
description: "Use when designing or changing a TypeScript type, a schema or a state model, or when a type collects `?`, `| null` or `| undefined`: how to find the imprecise model behind them and the type that replaces it."
metadata:
  family: organization
  paths: "**/*.ts, **/*.cue"
---

# Modeling data types

Scattered `?`, `| null` and `| undefined` usually signal an imprecise data model: the type admits states that cannot exist, so every reader re-checks them. The cure is a more precise type, not more checks.

## Use this when

- Writing or changing a type, a schema or a state model.
- A type has several optional fields, or code tests the same field for absence in more than one place.
- A lookup returns `undefined` and the caller carries on.

## Rules

1. **Several states in one type: a discriminated union, one variant per state.** `publishedAt?` and `withdrawnAt?` in one type allow "withdrawn but never published"; write `{ state: "draft" } | { state: "published"; publishedAt: Date } | { state: "withdrawn"; publishedAt: Date; withdrawnAt: Date }`. Make the illegal state unrepresentable: the reason a state machine is declared (XState) and not left to flags.
2. **The same check repeated inside the code: parse, do not validate.** Read the data once at the boundary with a schema (Zod), so the type is certain from there on and no later line asks again.
3. **One type for two purposes: two types.** A form to fill in (everything optional) and the saved record (everything present) are different types; the second is the result of parsing the first.
4. **A lookup that finds nothing fails explicitly**: it throws an error that names what was looked up and where, or returns a result type the caller must handle; it never returns `undefined` for the caller to forget. `noUncheckedIndexedAccess` already makes an index read possibly absent; handle it where the index is read.
5. **An absent value is legitimate in three cases**: data optional by nature (a note, a second phone number), configuration that may be absent, and an external answer before it is parsed at the boundary. Write `?` there, and nowhere else.
6. **A non-null assertion (`!`) is never the cure**: `typescript/no-non-null-assertion` is an error in `.oxlintrc.json`. Do not replace it with an unchecked `?.` chain that hides the same absence; change the type.
7. **`exactOptionalPropertyTypes` is on**: `field?: T` means absent or `T`, never `undefined`. A field that may be present and empty says `field: T | undefined` or, better, a variant.

## Questions to answer before proposing

- Which states can this type represent that cannot happen? Which variant removes them?
- Where is the one boundary at which this data is parsed?
- Is each `?` one of the three legitimate cases of rule 5?

## Where the result goes

The types and the schema beside the code that reads the data at its boundary; what can be refused by a program goes to `.oxlintrc.json` (`work/2026-12-10-lint-rules-against-imprecise-optional-types.md`).

## Sources

- https://www.typescriptlang.org/tsconfig/exactOptionalPropertyTypes.html: `exactOptionalPropertyTypes`: an optional property is absent or of its declared type, never explicitly `undefined` unless the type says so. Read 2026-12-10, version none.
- https://lexi-lambda.github.io/blog/2019/11/05/parse-don-t-validate/: parse, do not validate: turn loose input into a precise type once at the boundary, and model data so that invalid cases cannot be expressed. Read 2026-12-10, version none.
- https://oxc.rs/docs/guide/usage/linter/rules.html: Oxlint rules on non-null assertions and unnecessary conditions (`no-non-null-assertion`, `no-unnecessary-condition`, `no-unnecessary-type-assertion`; the second is in the nursery category). Read 2026-12-10, version none.
