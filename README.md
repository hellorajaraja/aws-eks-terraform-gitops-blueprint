# AWS EKS + Terraform + ArgoCD Blueprint

Reference starter manifests and Infrastructure-as-Code patterns for running **Amazon EKS**, **Terraform**, **Helm**, and **GitOps (ArgoCD)** with modern identity and deployment hygiene.

> *Sanitized architectural reference for demonstration and discussion only—contains no proprietary client code, internal names, or credentials.*

## Included Starter Artifacts

- `terraform/eks-access-and-oidc.tf` — Example EKS Access Entry / cluster admin policy association and GitHub Actions OIDC IAM role pattern (replacing legacy `aws-auth` ConfigMaps and static IAM keys).
- `gitops/argocd/app-of-apps.yaml` — Root ArgoCD `Application` manifest pointing to a GitOps workload directory with automated sync, prune, and self-heal.
- `gitops/workloads/sample-service/values.yaml` — Starter Helm values with resource requests/limits, health probes, and Ingress/rate-limiting placeholders.

## Typical Usage Flow

1. Provision/manage cluster access and CI/CD OIDC trust using Terraform (`terraform/`).
2. Bootstrap ArgoCD and apply `gitops/argocd/app-of-apps.yaml`.
3. Manage application releases declaratively via Git commits and Helm values (`gitops/workloads/`).
