package inhouse

inHouse: "shared/tools/src/bin/merge-drivers.ts": {
	verdict:    "build"
	owner_role: "platform"
	purpose:    "Writes the git merge driver into the configuration, writes .gitattributes from the generator's output list, and writes again after a merge the generated and lock files the driver kept our side of"
	reason:     "git has no built-in driver that keeps a side (only text, binary and union), and a driver is read from git configuration only, so something must write it; the driver itself is the command `true`, and the lock files are written again by their own tools (mise lock, npm install --package-lock-only, pnpm import, bazel mod deps), so this is a thin adapter that only maps a file to its owner"
	alternatives: [
		{name: "git built-in merge drivers (text, binary, union)", url: "https://git-scm.com/docs/gitattributes", read: "2026-12-10"},
		{name: "a custom driver per file kind, written in code", url: "https://git-scm.com/docs/gitattributes#_defining_a_custom_merge_driver", read: "2026-12-10"},
	]
}
