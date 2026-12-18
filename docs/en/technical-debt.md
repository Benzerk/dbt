# Technical debt memo

[Version française](../fr/technical-debt.md)

## Scope

This memo records known maintenance risks in the local dbt helper scripts and their dependency setup. It records facts and actionable improvements; it does not claim that these items have already been scheduled or fixed.

Documentation date: 18-Dec-2026.

## High priority

### Preserve dbt selection as an argument array

- Location: [make.sh](../../scripts/make.sh)
- Problem: the `--select` value is stored in the `selection` string and later expanded without quoting.
- Risk: spaces in a node selection can split the value into unintended arguments.
- Action: build a `selection_args=(--select "$2")` array and expand it with `"${selection_args[@]}"`.

### Guard virtual environment reinstallation

- Location: [install.sh](../../scripts/install.sh)
- Problem: installation uses `rm -rf` on the configured virtual environment before recreating it.
- Risk: reinstalling while the environment is active leaves the shell state and virtual environment inconsistent.
- Action: detect an active virtual environment matching the configured target and stop installation with a clear deactivation instruction.

### Make sourced deactivation self-contained

- Location: [deactivate.sh](../../scripts/deactivate.sh)
- Problem: the script assumes `local_logs_dir` was loaded previously and does not load the shared configuration itself.
- Risk: sourcing the script without prior activation can produce an invalid or unintended log cleanup path.
- Action: load and validate `config.sh`, then guard cleanup with an explicit directory check.

## Medium priority

### Verify virtual environment activation

- Location: [activate.sh](../../scripts/activate.sh)
- Problem: activation of `Scripts/activate` is not checked before continuing.
- Risk: the script may proceed with an unusable or wrong Python environment.
- Action: verify the activation script and resulting `VIRTUAL_ENV`, Python executable, and dbt executable.

### Harden SSH agent setup

- Location: [activate.sh](../../scripts/activate.sh)
- Problem: `ssh-agent`, `ssh-add`, and the GitHub SSH probe are invoked with optimistic error handling.
- Risk: SSH setup can fail while activation continues.
- Action: check each command's exit status and report a precise error when it fails.

### Improve operation log uniqueness and handling

- Location: [dbt_operations.sh](../../scripts/dbt_operations.sh)
- Problem: log names use a timestamp at second resolution, and the script expects the log directory to already exist.
- Risk: operations in the same second can overwrite each other; unwritable or missing directories can fail silently or partially.
- Action: include the operation or a collision-resistant suffix in the filename, create and validate the directory, and test the write before dbt execution.

### Add automated shell tests

- Scope: all scripts
- Problem: the repository has no automated test suite or CI workflow.
- Risk: argument parsing, execution contracts, and sourced-script behavior can regress undetected.
- Action: add focused Bash tests covering modes, `--select`, `--vars`, strict mode, active virtual environments, and sourced versus executed invocation.

## Maintenance and architecture

### Reassess temporary dependency pins

- Location: [requirements.txt](../../config/requirements.txt)
- Problem: dbt and connector dependencies are explicitly pinned, including temporary workarounds for `chardet` and `snowflake-connector-python`.
- Risk: pins become stale and no process forces periodic reassessment.
- Action: periodically reinstall and verify the warnings, then remove or update each workaround with an implementation and dependency compatibility check.

### Separate workstation defaults from local overrides

- Location: [config.sh](../../config/config.sh)
- Problem: workstation-specific proxy, certificate, email, and SSH paths are present in the shared tracked configuration.
- Risk: existing shell values are overwritten and unrelated environments must edit tracked files.
- Action: keep safe defaults and a template in Git, while loading machine-specific overrides from an ignored local file or documented environment variables.

### Reduce bilingual documentation drift

- Scope: [README.md](../../README.md), [English architecture](architecture.md), and [French architecture](../fr/architecture.md)
- Problem: equivalent documentation is maintained in separate English and French files.
- Risk: functional changes can update only one language or leave examples inconsistent.
- Action: update both versions in the same change and use a documentation check to compare required sections and links.
