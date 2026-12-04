# Postmortems

One file per incident or nonconformity worth a review: what happened, its cause, the corrective action and its effectiveness review; closed only when a protection exists (`memory/README.md` of `shared/`). What is learned along the way is first a file in `learnings/`.

The form is `references/templates/postmortem.md` of `shared/`: front matter `state` (`open` or `closed`), `incident` (the stem of the incident record in `work/`) and `protection` (what keeps it from recurring; required when `closed`). The check `incidentIsRecordedBeforeAnyFixAndClosedWithAProtection` fails a closed postmortem that names none.
