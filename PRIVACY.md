# Privacy notice

This notice says what personal data is processed when you sign the
[Contributor License Agreement](CLA.md) (the CLA) of Cocreiamo, and when your
copy of the repository builds with the public build cache, who handles it,
and what your rights are. It covers only those two. For
anything else on GitHub, see the
[GitHub privacy statement](https://docs.github.com/en/site-policy/privacy-policies/github-general-privacy-statement).

## Who is responsible

Cocreiamo, as named in the [CLA](CLA.md), decides why and how the signatures
are recorded and is the controller for them. Cocreiamo is established in
Italy, in the European Union.

## What is collected, and why

You sign the CLA on your first pull request, through CLA Assistant, an
open-source tool that runs as a GitHub App. It records:

- your GitHub user name and numeric GitHub user identifier;
- the repository (and its owner) you signed for, the version of the CLA text
  you signed, and the date and time you signed;
- the address of the CLA text and how you signed (the tool's `origin` field).

For you as the signed-in user, the tool's operator also holds the numbers of
the pull requests it checked for you and the sign-in token that GitHub gives
the tool when you sign in with GitHub, which it uses to read your pull
requests and to post its comment.

CLA Assistant can also ask for more fields (for example a name or an e-mail
address) when its owner configures a form. Cocreiamo does not configure one,
so it asks you for nothing beyond your GitHub sign-in.

The purpose is to keep proof that you agreed to the CLA, so that Cocreiamo
can show it holds the right to distribute your contribution, including under
commercial terms. The data is not used for anything else, not for marketing
and not for profiling.

## Legal basis

Processing is necessary for the legitimate interests of Cocreiamo and its
users in having proof of the licence under which each contribution was made
(Article 6(1)(f) of the GDPR). The data is minimal, it is already public on
your GitHub profile, and you sign knowingly. You may object: see below.

## Where it is kept, and who processes it

CLA Assistant is provided as a hosted service, `cla-assistant.io`, by SAP SE.
Its documentation states that the data is stored in a database hosted on
Microsoft Azure in Europe. SAP SE, which runs the service, and GitHub, which
signs you in, process your data under their own privacy statements:

- [Privacy statement of cla-assistant.io](https://gist.github.com/CLAassistant/3a73e4cd729c9d0a6e30)
- [GitHub privacy statement](https://docs.github.com/en/site-policy/privacy-policies/github-general-privacy-statement)

According to its own privacy statement, SAP SE shares data with companies of
its group and with service providers, and where data leaves the European
Economic Area without an adequacy decision it relies on the standard
contractual clauses of the European Commission. Read its statement, linked
above, for the details; they are SAP SE's, not Cocreiamo's.

Cocreiamo does not keep a copy of the records in its repositories. Nobody
else receives them. A pull request, its comments and your commits are public
on GitHub whether or not you sign.

## Who can read it

The people who administer the organization's repositories on GitHub can see
the list of signers of each version of the CLA, and can export it. The
operator of the hosted service can access its database.

## How long it is kept

For as long as Cocreiamo may need to show that your contribution was made
under the CLA, which is as long as the contribution is distributed. The tool
sets no shorter period and Cocreiamo has no way to set one.

## Your rights

You may ask to see the data held about you, have it corrected, have it erased
or restricted, receive a copy, and object to the processing. Erasing a
signature removes the proof that your contribution was made under the CLA, so
Cocreiamo may have to remove or replace the contribution as well. You may
complain to a data protection authority; in Italy it is the Garante per la
protezione dei dati personali.

To use a right, open an issue in the
[issue tracker of this repository](https://github.com/cocreiamo/cocreiamo/issues)
titled "Privacy request". The issue is public, so it must contain no personal
data and no detail of your request. It only asks Cocreiamo for a private
channel; Cocreiamo answers there, and the request itself goes through that
channel. Cocreiamo answers within one month.

## The public build cache

This section applies once the default configuration of the repository names
the public build cache, and to a clone of that version or a later one.

The repository builds and tests with Bazel. By default a build reads, from
`https://cache.cocreiamo.com`, what the default branch of this repository has
already built, so that it need not build it again. Reading needs no account
and no credential, and nothing is uploaded from your machine: only the jobs of
the default branch write to the cache. Because the cache is on the internet, each
read is a request to its host, which necessarily receives your network address,
the time of the request and the path asked for (a hash of a build step, which
names no file of yours). A build that has to download a pinned input may
likewise ask the public mirror at the same host for it.

- **Who handles it.** Cocreiamo, which decides that the default configuration
  reads the cache, is the controller. The cache is stored and served by a
  provider, Cloudflare, which handles the requests. Whether the provider acts
  as Cocreiamo's processor under a data processing agreement is not yet
  confirmed; this notice is corrected when it is. The provider's own terms are
  in [its privacy policy](https://www.cloudflare.com/privacypolicy/). Where
  data leaves the European Economic Area, the provider relies on the
  mechanisms its policy names (such as the standard contractual clauses of the
  European Commission); they are the provider's, not Cocreiamo's, and Cocreiamo
  has not yet checked which apply to this service.
- **What is kept.** What Cocreiamo itself keeps of these requests, and what the
  provider keeps by default and for how long, are not yet confirmed: Cocreiamo
  is to ask the platform that runs the service and this notice is completed
  from its answer, before the default configuration names the cache. Until then
  nothing here promises that no log exists.
- **Legal basis.** The legitimate interests of Cocreiamo and its users in
  fast builds that anyone can repeat (Article 6(1)(f) of the GDPR). You may
  object. Building with `--config=nocache` turns off the build cache only: it
  makes no request to the cache, but a build still asks the public mirror, at
  the same host, for each pinned input it does not already hold. There is not
  yet a setting that stops the mirror requests; the way to make none is to
  build without a network, which works only for a clone that already holds
  every pinned input it needs, so the first build needs the network. With the
  inputs held, the result is the same as with the cache, though the build
  takes longer.
- **How long.** The cache itself holds build outputs, not requests, and
  removes them by age. How long any record of the requests is kept depends on
  the answer awaited above, and this notice states it once that is known.

Your rights above apply to this data as well.

## Changes

A change to this notice is a change to this file; the history shows what
changed and when.
