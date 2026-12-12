// copy.bara.sky, the whole file: the mirrors of components, the import of their pull requests, and one
// workflow per fork of third_party/. It is written by `mise run generate` (generated/copy.bara.sky.cue); the
// forks come from third-party.cue, so a fork is named in one place.
package facts

import "strings"

_thirdPartyCalls: [for name, snapshot in thirdParty if snapshot.refresh {
	"third_party(\"\(name)\", \"https://github.com/\(thirdPartyOrganization)/\(name)\", \"\(snapshot.ref)\")"
}]

copybaraConfig: strings.Join([_copybaraHead, _copybaraThirdParty, _copybaraCalls], "\n")

_copybaraHead: #"""
# Public mirrors of components of the monorepo: each copies one folder, from
# the green ref of that folder (skills/releasing-a-component, rule 9), to the
# default branch of its own repository. Run it only through
# `mise run //shared:components:update-mirror <folder>`.
#
# The way back (decision 2026-12-06-a-business-unit-is-an-application-built-on-anima):
# a pull request on a mirror that a maintainer labels `import` becomes a pull
# request on the monorepo, through
# `mise run //shared:components:update-imports <folder>`.

ORIGIN_URL = "https://github.com/cocreiamo/cocreiamo.git"
MIRROR_AUTHOR = "Cocreiamo Mirror <info@cocreiamo.com>"

def mirror(folder, repository):
    core.workflow(
        name = folder,
        origin = git.origin(url = ORIGIN_URL, ref = "green/" + folder),
        destination = git.destination(
            url = "https://github.com/cocreiamo/%s.git" % repository,
            fetch = "main",
            push = "main",
        ),
        # Everything under the folder; everything else in the destination is
        # removed, so the mirror is an exact copy of the folder.
        origin_files = glob([folder + "/**"]),
        destination_files = glob(["**"]),
        authoring = authoring.overwrite(MIRROR_AUTHOR),
        mode = "SQUASH",
        transformations = [
            core.move(folder, ""),
            metadata.squash_notes(
                prefix = "Mirror %s/ from the monorepo\n\n" % folder,
                oldest_first = True,
            ),
        ],
    )

def import_pull_requests(folder, repository):
    core.workflow(
        name = folder + "-import",
        # Only a pull request a maintainer labelled: the label is the gate
        # that lets outside code run in the checks of the monorepo.
        origin = git.github_pr_origin(
            url = "https://github.com/cocreiamo/%s" % repository,
            required_labels = ["import"],
        ),
        destination = git.github_pr_destination(
            url = "https://github.com/cocreiamo/cocreiamo",
            destination_ref = "main",
            pr_branch = "import/%s-pr-${CONTEXT_REFERENCE}" % repository,
            title = "chore(%s): import cocreiamo/%s#${GITHUB_PR_NUMBER}" % (folder, repository),
            body = "Imported by Copybara from ${GITHUB_PR_URL}, by ${GITHUB_PR_USER}. Review it here; when it merges, the next mirror carries it and the pull request on the mirror is closed.",
            update_description = True,
        ),
        origin_files = glob(["**"]),
        # Only the folder: an outside change never reaches anything else.
        destination_files = glob([folder + "/**"]),
        # The contributor stays the author of the change.
        authoring = authoring.pass_thru(MIRROR_AUTHOR),
        mode = "CHANGE_REQUEST",
        set_rev_id = False,
        transformations = [core.move("", folder)],
    )

"""#

_copybaraThirdParty: #"""
# The snapshots of third-party code (third_party/README.md): one workflow per fork
# writes the fork, as it is at the ref named here, into a folder that
# `mise run snapshots:update <name>` then copies to third_party/<name>/ in a
# pull request, with its METADATA.toml. Copybara never touches the monorepo
# itself here: the folder destination is a local directory. The forks and their
# refs are the list `thirdParty` of shared/facts/third-party.cue.
def third_party(name, fork, ref):
    core.workflow(
        name = "third-party-" + name,
        origin = git.origin(url = fork + ".git", ref = ref),
        destination = folder.destination(),
        origin_files = glob(["**"]),
        authoring = authoring.overwrite(MIRROR_AUTHOR),
        mode = "SQUASH",
    )

"""#

// No component has a public mirror since 2026-12-11 (decision 2026-12-11-the-mirror-repository-of-anima-is-deleted):
// a component that gets one again adds its mirror(...) and import_pull_requests(...) calls here.
_copybaraCalls: strings.Join(_thirdPartyCalls, "\n") + "\n"
