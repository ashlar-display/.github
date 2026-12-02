# bootstrap

The OpenTofu state bucket for the organization's configuration. The bucket was created by
hand in the account regional namespace; this configuration imports it and keeps its
settings (versioning, default encryption, public access blocked). Its own state is in the
same bucket under `bootstrap.tfstate`.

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

The first plan imports the bucket and its settings. It must show no resource to be
replaced or destroyed; stop if it does.
