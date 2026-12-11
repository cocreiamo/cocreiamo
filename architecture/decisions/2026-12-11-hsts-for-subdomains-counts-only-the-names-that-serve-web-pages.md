---
id: "2026-12-11-hsts-for-subdomains-counts-only-the-names-that-serve-web-pages"
date: "2026-12-11"
decided: "A zone whose Strict-Transport-Security header covers its subdomains is refused only for a name that serves web pages and is not served over HTTPS: a name the edge answers, the zone apex, www, or a name the cell declares as a site. A name that serves no web page (a mail host, the target of a mail exchanger, DKIM, SPF and other text records, service records and similar) is not counted. The rule stays strict for every web name: one the edge does not serve under its certificate is admitted only when its record names who serves it over HTTPS."
words: "«si ok \"Decisione B … il controllo conta solo i nomi che servono pagine web …\" come proponi»"
supersedes: none
authorises: []
scope: "infrastructure/modules/cell"
alternatives:
  - "Count every address and alias record of the zone (the rule as first written): not chosen, it refused a zone for its mail host, which no browser visits, so a zone that keeps mail on another host could never cover its subdomains."
  - "Turn off the coverage of subdomains on the zones that have such names: not chosen, it weakens the header for every web name of the zone to keep a check that was counting the wrong names."
  - "Name every mail host as served over HTTPS by its own host: not chosen, it would write a statement that is not true of a name that serves no web page."
applied_in:
  - "infrastructure/modules/cell/zones.tf: the names that serve web pages, and the precondition of the HSTS setting"
  - "infrastructure/modules/cell/tests/cell.tftest.hcl: a mail name no longer refuses the zone; the apex, www and a site name not served over HTTPS still do"
  - "infrastructure/requirements/every-zone-enforces-https-and-modern-tls.sysml"
recorded_by: copilot
---

The words were said in Italian on 2026-12-11, in answer to the copilot's account of the failed plan of a cell: the precondition added to the HSTS setting refused zones that cover their subdomains because some of their names (mail and similar) serve no web page and are not answered by the edge. The founder approved the copilot's proposal B as stated above.

## Decision

1. **Only a name that serves web pages counts.** It is a name the edge answers (a proxied record), the zone apex, `www`, or the name of a site the cell serves or watches. A name with an underscore is never a host a browser visits.
2. **Every such name is served over HTTPS**: by the edge, under its certificate, which covers the zone and one level below it; or by another host, named in its record after it was seen answering over HTTPS.
3. **Any other name is not counted**: the hosts and targets of mail, text records, service records and similar.

## Consequences

A name that serves web pages but is none of the four kinds above (an address record not proxied, not the apex, not `www` and not a site) is not counted: if a browser is sent to it, the header makes it refuse the name. Declaring such a name as a site, or proxying it, brings it under the check.

## Undo

A later decision supersedes this one; the set of names in `zones.tf` goes back to every address and alias record, with its tests.
