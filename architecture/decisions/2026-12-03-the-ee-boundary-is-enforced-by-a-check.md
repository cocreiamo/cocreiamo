---
id: "2026-12-03-the-ee-boundary-is-enforced-by-a-check"
date: "2026-12-03"
decided: "So that the AGPL of the core does not reach ee/, the modules of ee/ are adapters outside the ports, and the core builds and runs normally with ee/ removed. Ports and adapters make that separation possible but do not guarantee it by construction: it holds only if a check enforces it (the core never imports ee/, and the build and the tests of the core pass with ee/ deleted). Cocreiamo, as the copyright holder, is not bound by its own AGPL; the boundary protects the recipients of the code and the clarity of the offer, and it matters for any third-party copyleft code in the core. The list of the modules of ee/ belongs to Anima's product management, in the anima repository, after the freeze. This is not legal advice; the commercial contract is checked case by case."
words: "allora controllo etc entra in backlog come requisito da costruire"
supersedes: none
applied_in:
  - "work/2026-12-03-anima-checks-that-the-core-never-imports-ee-after-the-freeze.md"
recorded_by: copilot
---

The founder gave the input on 2026-12-03: the modules of ee/ are adapters outside the ports (the examples they gave: a multi-company adapter, an accounting subledger, connectors for SDI, Peppol and EBICS, and a high-availability adapter on NATS), and the core must build and run normally with ee/ removed. The copilot's correction is what this record adds: the separation is enforced by a check, not guaranteed by construction. The founder accepted the correction and turned it into backlog, with «allora» (then), on 2026-12-03.

The licence of ee/ itself is in [`2026-12-03-ee-takes-the-polyform-free-trial-licence`](2026-12-03-ee-takes-the-polyform-free-trial-licence.md). Nothing is changed in anima by this record; the work item waits for the end of the freeze.
