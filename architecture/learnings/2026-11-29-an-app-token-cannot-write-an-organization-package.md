---
id: "2026-11-29-an-app-token-cannot-write-an-organization-package"
date: "2026-11-29"
observed_by: platform
observed: "The container registry accepts the sign-in of an App's installation token and refuses its push to a package of the organization, whatever the package grants the repository; what a workflow token may do to a package is the role the package gives its repository for workflows, whether or not the package inherits access from the repository."
evidence:
  - "A throwaway package linked to the product's repository, the App holding the permission to write packages on that repository: refused with the role for workflows at read and inheritance off, at read and inheritance on, and at write and inheritance on (runs 46242019878, 46242113623 and 46242173081 of the product's repository)."
  - "The workflow token on the same package: accepted with the role at admin (run 46241645822), refused at read with inheritance off (46241974713) and on (46242111001)."
  - "The package's page offers access to repositories, people and teams, not to an App. The platform's documents name only a classic personal token beside the workflow token."
proposed_home: "record `work/2026-11-29-publication-to-the-products-container-packages-only-from.md`: the design of the gate of publication"
status: "captured"
---
