# Capability map

What Cocreiamo and its platform can do, by neutral name, and which product provides each capability. It is the capability level of the enterprise architecture ([`README.md`](../README.md)). The name says what the capability does, never the product that provides it. The founder decided the form ([record](../decisions/2026-12-03-the-capability-map-and-product-management-are-two-levels.md)).

## Two levels

1. **The capability map, here.** One map, one row per capability: its neutral name, the provider today and the provider tomorrow. It shows duplicates and gaps and tells a new brand where to start. The capabilities of Anima stay described in Anima's own model, its ports; the map only lists them.
2. **Product management, in the repository of each product.** Features, epics, roadmap and customers of one product are kept in that product's repository. Every repository such as `rogita` or `anima` is a product.

## The map

| Capability            | Provider today                                       | Provider tomorrow                                    | Note                                                                                                 |
| --------------------- | ---------------------------------------------------- | ---------------------------------------------------- | ---------------------------------------------------------------------------------------------------- |
| identity              | Anima                                                | Anima                                                | A brand with several instances that wants one sign-in uses an external provider through Anima's port |
| secrets               | Anima (tenants); SOPS with Cloud KMS (control plane) | Anima (tenants); SOPS with Cloud KMS (control plane) | Emergency credentials stay offline, an exception to infrastructure ADR 0005                          |
| certificates          | Anima                                                | Anima                                                | Mutual TLS only where traffic leaves the container                                                   |
| observability         | Journal, Healthchecks.io, Cloudflare analytics       | Anima                                                | No separate metrics stack                                                                            |
| metering              | None                                                 | Anima, with OpenMeter as its adapter                 | Cocreiamo uses it by dogfooding if it needs it                                                       |
| database              | Anima                                                | Anima                                                | The PostgreSQL fork; one instance has one PostgreSQL server, a database holds contexts (schemas)     |
| mail sending          | Amazon SES (control plane, already in use)           | Amazon SES                                           | On the list of [allowed providers](../strategy/allowed-providers.md)                                 |
| status pages          | `status` (the monitor of the organization)           | `status`                                             | Replaces Upptime                                                                                     |
| real-estate valuation | None                                                 | Rogita                                               | The first vertical; nothing more is said of it here                                                  |

The map is filled in the order that Rogita needs the capabilities. A row is added only when a decision establishes it, never to make the map look complete.
