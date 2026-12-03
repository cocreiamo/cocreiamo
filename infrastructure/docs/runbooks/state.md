# State: bring back an earlier version

The state of each unit is one object in the state store, encrypted before
it leaves the machine that writes it
([ADR-0004](../adr/0004-state-storage-and-encryption.md)). The store keeps
the earlier versions of every object: at least the last ten, and every
version of the last year.

Bring a version back when a state was damaged or written wrongly. When the
state is right and reality is wrong, this is not the procedure: change the
code or the resource.

## Before

- Signed in with `gcloud auth login` as an owner of the project.
- No run of the pipeline in progress or waiting for approval: cancel it, so
  that nothing writes the state meanwhile.

## Steps

The object of a unit is `<unit>/default.tfstate` in the state store, whose
name is in `root.hcl`.

1. List the versions of the object, newest first:

   ```sh
   gcloud storage ls --all-versions --long gs://<store>/<unit>/default.tfstate
   ```

   Each line ends with `#<generation>`: the number that names a version.

2. Choose the last version written before the damage, by its date.
3. Copy that version over the current one. The current one is not lost: it
   becomes one more earlier version.

   ```sh
   gcloud storage cp gs://<store>/<unit>/default.tfstate#<generation> gs://<store>/<unit>/default.tfstate
   ```

4. Plan every unit and read the summary:

   ```sh
   mise run pipeline:plan
   ```

   The unit must show no difference, or only the changes made to the
   resources after the version that was brought back. Those are adopted
   again with a pull request, like any change.

## When no version is good

Every unit keeps the declarations that adopted its resources. Move the
damaged object aside, open a pull request that changes nothing but a
comment in the unit, and the pipeline adopts again what exists.

## What is not possible

Reading a state without the key service: the versions are encrypted, and
the key never leaves the service. Losing the key would lose every version;
the keys cannot be deleted by the code and no version of a key is ever
destroyed.
