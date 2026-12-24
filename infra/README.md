# Infra

Local Terranix + OpenTofu configuration. State stays local (gitignored) and
credentials stay off `bunker`.

## Setup

### 1. Create `secrets/tofu-env`

Create a Tailscale OAuth client in the admin console with the `policy_file`
write scope, then encrypt the credentials for `yorha2b` and `yorhaA2`:

```bash
sops secrets/tofu-env
```

Put:

```dotenv
TAILSCALE_OAUTH_CLIENT_ID=...
TAILSCALE_OAUTH_CLIENT_SECRET=...
```

`.sops.yaml` encrypts this file only for `yorha2b` and `yorhaA2`.

### 2. Wire `sops-nix`

After `secrets/tofu-env` exists, add it to both
`users/andrew/home/yorha2b/default.nix` and
`users/andrew/home/yorhaA2/default.nix`:

```nix
sops.secrets.tofu-env = {
  sopsFile = ../../../../secrets/tofu-env;
  format = "binary";
};

home.sessionVariables.TOFU_ENV = config.sops.secrets.tofu-env.path;
```

Rebuild and open a new shell (so `TOFU_ENV` is set). `nix run .#tofu`
auto-sources `$TOFU_ENV` when it is set and readable.

## First-time import (per machine)

`overwrite_existing_content` is kept `false` and `terraform.tfstate` is local
and gitignored, so import the existing policy once on each machine before
planning:

```bash
nix run .#tofu -- import tailscale_acl.policy acl
nix run .#tofu -- plan
```

The first `plan` should report no changes against the live policy.

## Usage

```bash
nix run .#tofu -- plan
nix run .#tofu -- apply
```
