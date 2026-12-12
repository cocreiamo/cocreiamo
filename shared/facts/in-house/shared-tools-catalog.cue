package inhouse

inHouse: "shared/tools/src/bin/catalog.ts": {
	verdict:    "build"
	owner_role: "platform"
	purpose:    "Writes the generated entities of the Backstage catalog (domains, systems, resources) from the facts and the resource blocks of infrastructure/, and fails on a resource type or a descriptor the facts do not account for"
	reason:     "the entities are a view of declarations that live in CUE and OpenTofu of this repository; a custom entity provider of the Backstage backend would read the same files only at run time, where no pull request can fail on a resource that has no entry, while a generated file is checked by the same generate:check as every other generated file"
	alternatives: [
		{name: "Backstage descriptor format, written as files and read by the GitHub discovery", url: "https://backstage.io/docs/features/software-catalog/descriptor-format/", read: "2026-12-12"},
		{name: "Backstage entity providers (a backend module that emits entities)", url: "https://backstage.io/docs/features/software-catalog/external-integrations/", read: "2026-12-12"},
	]
}
