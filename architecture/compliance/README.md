# Compliance

How far the organization meets a standard is stated as SysML requirements with sources, in [`model/`](../model/), not as a table written by hand. There is no skill per standard (decision [`2026-12-03-conformance-lives-in-compliance-profiles`](../decisions/2026-12-03-conformance-lives-in-compliance-profiles.md)): a skill carries the rule, the model carries the proof.

## The profile of a standard

A profile is a directory of requirements, `model/compliance/<standard>/`, one file per applicable clause (the first is [`model/compliance/iso-iec-ieee-12207-2026/`](../model/compliance/iso-iec-ieee-12207-2026/): 30 processes and the tailoring annex, claimed tailored by outcomes, [decision](../decisions/2026-12-03-iso-12207-is-claimed-tailored-by-outcomes.md)). Each requirement:

- states in the organization's own words what the clause asks of it, never the words of the standard;
- carries its source, `@Source { kind = SourceKind::clause; 'standard' = "..."; clause = "..."; }`: the standard with its edition and the clause number only, never the text and never the title of a clause (the standards are in the organization's private library);
- carries its applicability, `@Applicability { applicability = ApplicabilityKind::applies; rationale = "..."; }`, with `notApplicable` and the reason for a clause that does not apply (that clause is a file too, so that nothing is silently left out);
- has a verification, which is the founder's validation until a system requirement in a repository that derives from it has its own.

`@Source` is the organization's one trace library, `shared/requirements/traceability.sysml` (package `Traceability`, from `shared/`). `@Applicability` and `@Example`, which that library lacks, are in [`model/structure.sysml`](../model/structure.sysml).

## Traceability

Every requirement traces backward to its source: a clause of a standard, a stakeholder requirement or a decision of the founder. The stakeholder requirements, one file each, are in [`model/stakeholder/`](../model/stakeholder/), each with the decision it comes from. The system requirements of the repositories derive from a stakeholder requirement or a clause; verifications, work items and commits trace to a requirement.

`mise run model:check` validates the model with the SysML v2 pilot and fails when a requirement has no source, when a source points at nothing (a decision with no file, a stakeholder requirement that does not exist), when a clause has no applicability and rationale, or when nothing verifies a requirement. The check has its companions in [`tools/tests/model-sources.test.ts`](../tools/tests/model-sources.test.ts).

## The matrix is a view

The table of clause, applicability and requirement is generated from the model, never written: `mise run model:matrix` prints it. Evidence and gaps are read from the requirements that derive from a clause and from the work items that close what is missing.

## Rules

1. ISO/IEC/IEEE 12207:2026 and ISO/IEC/IEEE 29148:2018 run together, on the founder's decision of 2026-12-06 («ok per» the two together, 42001 after); ISO/IEC 42001 starts when both are done, one standard at a time from then on. OWASP DSOMM is the exception: it runs in parallel as the security profile, on the founder's instruction of 2026-12-04 ([decision](../decisions/2026-12-04-owasp-dsomm-is-a-compliance-profile-run-in-parallel.md)). Its source is the activity, named by dimension, sub-dimension, level and id, and its licence (GPL-3.0) forbids copying any text of it.
2. A profile is written by the founder with the copilot (the founder owns architecture).
3. Clause numbers only, never text; a title of a clause is not copied either.
4. The profile does not change a rule. A rule that a gap needs is a work item for the platform.
5. A profile names the edition of the standard it was read in, in the `standardId` of every requirement.

## Measuring the level

The requirements that the organization already meets without having written them are derived backward from what exists (skill rules, checks, tests, records) and compared with the profile: [`work/2026-12-03-reverse-extraction-of-implied-requirements.md`](../../work/2026-12-03-reverse-extraction-of-implied-requirements.md), owned by the founder with the copilot.

[`dotgithub.md`](dotgithub.md) is an older review of one repository against the to-be, not a profile of a standard.

## Profiles

| Standard                | Profile                                                                                                                          | Work item                                                                                                          |
| ----------------------- | -------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------ |
| ISO/IEC/IEEE 12207:2026 | confirmed by the founder on 2026-12-04 (decision `2026-12-04-the-12207-profile-is-confirmed-and-freelance-supply-is-consulting`) | [`2026-12-03-compliance-profile-12207-2026`](../../work/2026-12-03-compliance-profile-12207-2026.md)               |
| ISO/IEC/IEEE 29148:2018 | written, to be confirmed by the founder (32 clauses; 8 gaps open, 1 future)                                                      | [`2026-12-06-compliance-profile-29148-2018`](../../work/2026-12-06-compliance-profile-29148-2018.md)               |
| ISO/IEC 42001           | not yet                                                                                                                          | after 12207 and 29148                                                                                              |
| OWASP DSOMM 5.1.0       | levels 1 and 2 written, to be read by the founder (security profile, in parallel)                                                | [`2026-12-04-compliance-profile-owasp-dsomm-5-1-0`](../../work/2026-12-04-compliance-profile-owasp-dsomm-5-1-0.md) |
