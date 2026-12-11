package inhouse

inHouse: "shared/tools/src/bin/founder-report.ts": {
	verdict:    "build"
	owner_role: "platform"
	purpose:    "The founder's preflight: lists in one go the expired gcloud sign-in, a bootstrap plan that is not empty, the runs waiting for an approval and the open records labelled waiting-founder or founder-browser, each with its one command"
	reason:     "a thin list over the answers of gcloud, terragrunt plan -detailed-exitcode and gh api; no tool gathers what only one person must do across a cloud, a plan and the platform's approvals"
	alternatives: [
		{name: "gh api, pending deployments of a run", url: "https://docs.github.com/en/rest/actions/workflow-runs", read: "2026-12-11"},
	]
}
