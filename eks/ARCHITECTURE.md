# Infra architecture

## VPC

- 2 Subnets public - Auto assign IPv4 address
- 2 Subnets private
- IGW: Internet Gateway
- S3 VPC Endpoint

## EKS Cluster

- Cluster Role: `eks-cluster-access-role`
- Cluster security group
- Observability
  - Controller
  - Scheduler
- AddOns
  - Kube-proxy
  - CoreDNS
  - Amazon VPC CNI
  - Amazon EKS Pod Identity Agent

## Node Groups

### Commons

- Role -> `eks-nodegroup-role`
- AMI -> `Bottlerocket`
- Instance type -> On-demand + `c6in.large`
- Storage: 20GB - `gp3`
- Node group update configuration -> Maximum unavailable: 30%
- Subnets -> VPC public networks
