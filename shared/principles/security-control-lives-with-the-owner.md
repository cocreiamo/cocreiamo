# A security control lives with the owner of the resource

Approved by the founder on 2026-12-03.

## Principle

The control that protects a resource is enforced by the owner of the resource, in the owner's repository and under the owner's identity. A control kept by the requester, who asks for access, is a request and never the protection: whoever is refused can change it.

## Sources

- NIST SP 800-207 (Zero Trust Architecture): the policy enforcement point sits near the resource it protects.
- Saltzer and Schroeder, "The Protection of Information in Computer Systems" (1975): complete mediation, every access is checked at the resource.

Unverified: both read as recalled from secondary sources, not from the full texts.

## How it is checked

- A static inventory of the protected resources: each declares its owner and at least one control enforced in the owner's repository (requirement `protectedResourceDeclaresOwnerControl`, at commit).
- A periodic attack test with a requester's credentials, which must be refused (requirement `requesterCredentialsRefused`, at runtime), owned by the platform.
- Both are pending verifications: `tests/pending.toml`.
