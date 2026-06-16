# EKS Cluster

Create an EKS cluster with the following items:

- VPC network
- Security Group
- IAM cluster role
- IAM node group role
- EKS Cluster
- Node Groups

For a detailed view of how these pieces fit together, see
[`ARCHITECTURE.md`](ARCHITECTURE.md).

## Prerequisite: admin IAM user

This stack does **not** create the administrator user. Before running it you must already have an IAM user in AWS (its name is passed via the `eks_cluster_admin_user` variable) that:

- has **programmatic access** enabled (an access key / secret used to run
  Terraform), and
- holds the IAM permissions listed below.

This user is also the principal that receives `AmazonEKSClusterAdminPolicy` on the cluster through the EKS access entry, so it ends up as cluster admin.

### Minimum IAM policies

To provision everything in this stack the user needs permissions across the services it touches. The least-privilege set is the AWS-managed policies:

- `AmazonEKSClusterPolicy` — manage the EKS control plane
- `AmazonVPCFullAccess` — create the VPC, subnets, NAT/IGW, route tables
- `IAMFullAccess` (or a scoped policy allowing `iam:CreateRole`,
  `iam:AttachRolePolicy`, `iam:PassRole`, `iam:CreatePolicy`, `iam:TagRole`) —
  create and attach the cluster and node group roles
- `AmazonEC2FullAccess` — launch templates, security groups, instances

> **Easiest option:** if scoping these down is not a concern for your
> environment, simply attach **`AdministratorAccess`** to the user. It covers
> all of the above.

## Inputs / Outputs

### Input variables

| Name | Description | Type | Default | Required |
| --- | --- | --- | --- | :---: |
| `eks0_project` | Project the provisioning operation refers to (prefixes cluster/VPC names). | `string` | — | yes |
| `eks_cluster_admin_user` | Name of the pre-existing IAM user who administers the cluster (must be non-empty). | `string` | — | yes |
| `eks_region` | AWS region where resources are provisioned. | `string` | `"eu-west-1"` | no |
| `kube_version` | Kubernetes version of the cluster. | `string` | `"1.36"` | no |
| `eks_node_group_ami` | AMI type for the node groups. | `string` | `"BOTTLEROCKET_x86_64"` | no |
| `node_groups` | Map of node group configs (instance type, scaling, labels, taints, …). | `map(object)` | a `generic` + `validator` group | no |
| `vpc_sg_inbound_ports` | Inbound ports opened on the cluster security group. | `map(object)` | `80`, `443`, `26656` | no |

### Outputs

| Name | Description |
| --- | --- |
| `eks_cluster_id` | ID of the created EKS cluster. |
| `kube-config` | Ready-to-run `aws eks update-kubeconfig` command to switch kube context to the new cluster. |

## Provisioning

### Default — local state

Out of the box, state is stored locally in a `terraform.tfstate` file. Nothing
to set up:

```sh
# Placeholders values for inputs
export TF_VAR_eks0_project=eks-000
export TF_VAR_eks_cluster_admin_user=eks-admin
terraform init
terraform plan
terraform apply --auto-approve
```

### Optional — remote state on S3

To store state remotely on S3 instead (recommended for shared/team use):

1. Create the state bucket once (versioned + encrypted) using the bootstrap
   stack in [`remote_state/`](remote_state):

   ```sh
   terraform -chdir=remote_state init
   terraform -chdir=remote_state apply
   ```

2. Enable the backend: uncomment the `backend "s3"` block in
   [`versions.tf`](versions.tf). The bucket/key/region live in
   [`backend.hcl`](backend.hcl). Native S3 locking (`use_lockfile`) is used, so
   **no DynamoDB table is required**.

3. Initialize against the bucket and apply:

   ```sh
   terraform init -backend-config=backend.hcl
   terraform plan
   terraform apply
   ```

> If you switch an already-initialized stack from local to S3, Terraform will
> offer to migrate the existing local state to the bucket during `init` — answer
> `yes`.

## Cleanup

Before destroying the stack, **fully remove the Kubernetes workloads running on the cluster first**. Resources created by the cluster itself (not by Terraform) must be gone for `terraform destroy` to succeed:

```sh
# Delete in-cluster workloads that provision AWS resources, e.g.
kubectl delete svc --all-namespaces --field-selector spec.type=LoadBalancer
kubectl delete ingress --all --all-namespaces
# ...then
terraform destroy --auto-approve
```

> **⚠️ Caveat — leftover load balancers stall VPC deletion.** Service-type
> `LoadBalancer` and Ingress objects create AWS **ALBs/NLBs** outside of Terraform's knowledge. If they are not removed before `terraform destroy`, their managed **elastic network interfaces (ENIs)** stay attached to the VPC subnets. Terraform then cannot delete the VPC (and its subnets / security groups) and the destroy hangs or fails with dependency / "network interface in use" errors. Delete every Kubernetes `LoadBalancer`/`Ingress` first, confirm no ALBs/NLBs and orphaned ENIs remain in the region, then re-run `terraform destroy`.
