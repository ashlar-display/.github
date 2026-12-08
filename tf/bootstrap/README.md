# bootstrap

The OpenTofu state bucket for the organization's configuration. The bucket was created by
hand in the account regional namespace and imported with `import` blocks, removed once
applied (see this directory's git history); this configuration keeps its settings
(versioning, default encryption, public access blocked). Its own state is in the same
bucket under `bootstrap.tfstate`.

It also holds the maintainer's AWS identities (`identities.tf`): an IAM user that can only
use `../org`'s state (`github.tfstate` and its lock file), and an `admin` role that user
can assume. Everyday `tofu` runs use the user; this directory, and its state, only through
the role. The bucket refuses requests without TLS.

`ci.tf` lets the drift job in `.github` read `../org`'s state: GitHub's OIDC provider and
a role (`ashlar-tofu-drift`) that only jobs in `.github`'s `drift` environment can assume,
allowed to list the bucket and read `github.tfstate`. No AWS key is stored in GitHub.

## Running it

Needs OpenTofu 1.13 and AWS credentials for the account that owns the bucket.

Two untracked files hold the values that name the account:

```hcl
# backend.hcl
bucket = "<prefix>-<account ID>-<Region>-an"
region = "<Region>"
```

```hcl
# terraform.tfvars
region               = "<Region>"
state_bucket_prefix  = "<prefix>"
maintainer_user_name = "<IAM user name>"
```

Then:

```sh
tofu init -backend-config=backend.hcl
tofu plan
tofu apply
```

With the bucket already in the state, the plan shows no changes. Importing it again (for
example after losing the state) means restoring the `import` blocks from history first;
that plan must show no resource to be replaced or destroyed.

## Signing in

The IAM user's console password and MFA device are set by hand in the IAM console (kept
out of the state). Then, in `~/.aws/config`, a profile for the user and one that assumes
the role:

```ini
[profile ashlar]
region = <Region>
# login_session written by: aws login --profile ashlar

[profile ashlar-admin-role]
role_arn = arn:aws:iam::<account ID>:role/admin
source_profile = ashlar
region = <Region>

[profile ashlar-admin]
credential_process = aws configure export-credentials --profile ashlar-admin-role --format process
region = <Region>
```

`AWS_PROFILE=ashlar` for everyday runs, `AWS_PROFILE=ashlar-admin` for this directory:
`./apply.sh` sets it and runs `tofu apply`, which shows the plan and asks before changing
anything.

OpenTofu reads the `aws login` profile itself, but its AWS SDK cannot assume a role from
one (`failed to load assume role ... of profile ashlar`), so `ashlar-admin` has the AWS
CLI do the role hop and hand OpenTofu the credentials.
