# Flux on GKE (Terraform)

Terraform setup that spins up a cluster, bootstraps Flux and points it to a GitOps repo.
Flux then deploys my [kbot](https://github.com/g-surkis/kbot) app via Helm.

## What's inside
I used a few ready-made modules:
- `tf-hashicorp-tls-keys` – SSH keys for Flux (had to switch to ECDSA, GitHub rejected the 2048-bit RSA key)
- `tf-github-repository` – creates the `flux-gitops` repo + deploy key
- `tf-google-gke-cluster` – GKE cluster
- `tf-fluxcd-flux-bootstrap` – installs Flux

## How it works
Push to `develop` in kbot → GitHub Actions builds a multi-arch image (amd64 + arm64) →
CI bumps the image tag and chart version → Flux notices and rolls out a new pod.

## Running it
```bash
export TF_VAR_GITHUB_OWNER=<your github user>
export TF_VAR_GITHUB_TOKEN=<classic token with repo + delete_repo>
export TF_VAR_GOOGLE_PROJECT=<gcp project>
export TF_VAR_GOOGLE_REGION=<region>

terraform init
terraform apply
```
kbot needs a Telegram token, I add it by hand for now:
```bash
kubectl create secret generic kbot -n demo --from-literal=token=<TELE_TOKEN>
```

## Testing
I tested the whole flow locally on `kind` (`tf-kind-cluster` module) – Flux picked up
a new commit and replaced the pod on its own. The GKE part passes `terraform validate`,
but I haven't actually applied it yet.

## Links
- App: https://github.com/g-surkis/kbot
- Terraform: https://github.com/g-surkis/week7_3_tf-flux-gke
- Flux: https://github.com/g-surkis/flux-gitops