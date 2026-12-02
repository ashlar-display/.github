# bootstrap

The OpenTofu state bucket for the organization's configuration. The bucket was created by
hand in the account regional namespace and imported with `import` blocks, removed once
applied (see this directory's git history); this configuration keeps its settings
(versioning, default encryption, public access blocked). Its own state is in the same
bucket under `bootstrap.tfstate`.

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
region              = "<Region>"
state_bucket_prefix = "<prefix>"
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
