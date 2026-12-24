# Azure VM

`just hosts deploy-azure` builds locally and activates the VM over SSH.

## Reinstall

Follow [hosts/lowmem-installer/README.md](../hosts/lowmem-installer/README.md) from a fresh Ubuntu image, with
`<host>` = `azure` and the Azure-managed key. The image needs the `kho=off` step.

A new VM has a new SSH host key. Before installing, replace the `azure` recipient in
`.sops.yaml` with `ssh-keyscan -t ed25519 <ip> | ssh-to-age` and run
`sops updatekeys secrets/easytier.yaml`. If the address changed, update
`hosts/mod.just`.

## Recovery

The Azure Linux Agent is not installed, so the portal's Run Command and key reset do not
work. The serial console shows boot output, but the user has no password to log in with.
