---
id: "2026-12-04-client-tenants-live-in-the-private-monorepo-by-client"
date: "2026-12-04"
decided: "The platform of Cocreiamo and the reusable modules stay public in cocreiamo/infrastructure. The units of each client tenant move to the private monorepo, in freelance/<client>/infrastructure/, beside the client's other components, and use the public modules pinned by commit. They run on a pipeline of the private repository, whose logs only the organization reads, so real names may be written there in clear. One identity of the private pipeline serves every client, with permissions limited to the cloud folder of the clients and none on the platform; an identity of its own for one client only when that client brings a cloud account of its own. The state of each tenant has a prefix of its own, encrypted as today. The encrypted map of tenants and the codenames of clients leave the public repository. This supersedes the choice of ADR-0011 of infrastructure for client tenants; Cocreiamo's own tenants stay public under codenames. To be carried out after the open fronts are closed."
words: "si va bene ... sono scettico solo su service account per cliente.. di cosa? siamo noi che gestiamo iac di tutti i clienti. poi non so se clienti/infrastructure oppure infrastrucrue/clienti. qual'è il modello piu future proof a un eventuale backstage o altro?"
supersedes: none
alternatives:
  - "Codenames in the public repository with an encrypted map (ADR-0011): not chosen any more, the code of clients already lives in the private monorepo and their infrastructure should be beside it."
  - "infrastructure/<client> in the private monorepo: not chosen, a catalog such as Backstage models a client as a system owning its components, and a client's folder is handed over whole."
  - "An identity per client: deferred, it bounds nothing more while the organization runs every client; the boundary that matters is clients versus platform."
authorises: []
scope: ""
class: ""
applied_in:
  - "work/2026-12-04-move-the-client-tenants-to-the-private-monorepo.md"
recorded_by: copilot
---

The founder approved the recommendation and asked two questions; the identity and the layout written here are the copilot's answers to them. Confirmed by the founder on 2026-12-04: «si ok ... registra pure e procedi con tutto crea work item».

undo: a later decision moves the units back; nothing is applied by this record.
