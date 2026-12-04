# What stops working if known is secret; everything else is public

Stated by the founder on 2026-12-03.

## Principle

The test: does it stop working if an adversary knows it? Then it is secret. Otherwise it is public by default.

The founder's analogy: in war, what stays secret is what stops working if the enemy knows it (operations, timing, positions, keys); what is public is what works better when everyone knows it (intents, commitments, doctrine, deterrence, alliances).

## For Cocreiamo

- Public, because it attracts contributors and aligns agents: strategy, plans, decisions, architecture, principles, standards, requirements, learnings and postmortems (written without values, identifiers or tenant names).
- Secret, because it stops working if known: credentials, keys, tokens, recovery codes, and the real names of subtenants, the customers of a brand (a subtenant is named by a codename in public text).
- Out of every repository, whatever its visibility: the names and addresses of persons; two exceptions: the legal name of the copyright holder in licence texts, and the legal name of the controller in the legal pages of the site, which the law requires.

## Where secret things live

In secret stores (encrypted files whose values are sealed, the secrets of the hosting platform, the key service), never in git in clear, never in a log, a plan summary, a learning or a message.

## Sources

- The founder, 2026-12-03.
- Kerckhoffs's principle (1883): a system must not depend on the secrecy of its design, only of its key. Unverified: read as recalled, not from the text.

## How it is checked

- By the review of each change: a doubt is settled with the test above, not with caution about plans.
- Secrets in files are caught by the existing scanners and by `skills/using-sops-key-service/SKILL.md`; no new check.
