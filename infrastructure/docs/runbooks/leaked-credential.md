# A leaked credential: what to do

A credential is leaked when its value may have been seen by someone who
should not hold it: pasted in a public place, shown in a log, kept on a
machine that was lost. An encrypted file in this repository is not a leak:
it is public on purpose.

Act in this order. The first step is the only urgent one.

## 1. Revoke it at its source

In the console of its platform, revoke or delete the credential. Do not
wait to have its replacement: a pipeline that fails is a smaller problem
than a credential in the wrong hands.

| The credential                  | Where it is revoked                                         |
| ------------------------------- | ----------------------------------------------------------- |
| A token of a platform           | The page of the tokens, in the console of the platform      |
| The private key of a GitHub App | The settings of the App: delete the key, generate a new one |
| The secret of a sign-in client  | The page of the client: add a new secret, delete the old    |
| A recovery code of an account   | The security settings of the account: generate new codes    |
| The maintainer's own sign-in    | Change the password, close every session, check the devices |

The pipeline holds no long-lived credential for the platform that hosts the
state and the keys: it signs in by federation, and there is nothing to
revoke there.

## 2. Replace it

Create the new credential and write it as in [secrets](secrets.md). Merge
the pull request; the apply uses it.

## 3. Look for what it was used for

- In the logs of its platform, look at what the credential did since the
  time it may have leaked.
- Run the drift check by hand (the workflow Drift, "Run workflow"): a
  resource changed with the leaked credential shows as a difference.
- For the keys of the key service, every use is logged with who used it:
  look for a use by anyone who is not the pipeline.

## 4. Write down what happened

Write a work record in `work/` with what leaked (its name, never its value), when, what was
done and what was found. If personal data of a tenant may have been
reached, the record of processing in `docs/privacy/` says who must be
told and within which time.

## If a value was committed in clear

Revoking it at its source is what protects: the history of a public
repository is copied by others within minutes, and rewriting it does not
take the value back. Remove the value with a new commit, and write down
what happened as above.
