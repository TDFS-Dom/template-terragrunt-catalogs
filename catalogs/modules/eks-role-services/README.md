# IAM Role for Service Accounts in EKS

Creates an IAM role which can be assumed by AWS EKS ServiceAccounts with optional policies for commonly used controllers/custom resources within EKS. The policies supported include:

- [Cert-Manager](https://cert-manager.io/docs/configuration/acme/dns01/route53/#set-up-an-iam-role)
- [Cluster Autoscaler](https://github.com/kubernetes/autoscaler/blob/master/cluster-autoscaler/cloudprovider/aws/README.md)
- [EBS CSI Driver](https://github.com/kubernetes-sigs/aws-ebs-csi-driver/blob/master/docs/example-iam-policy.json)
- [EFS CSI Driver](https://github.com/kubernetes-sigs/aws-efs-csi-driver/blob/master/docs/iam-policy-example.json)
- [External DNS](https://github.com/kubernetes-sigs/external-dns/blob/master/docs/tutorials/aws.md#iam-policy)
- [External Secrets](https://github.com/external-secrets/kubernetes-external-secrets#add-a-secret)
- [FSx for Lustre CSI Driver](https://github.com/kubernetes-sigs/aws-fsx-csi-driver/blob/master/docs/README.md)
- [Karpenter](https://github.com/aws/karpenter/blob/main/website/content/en/preview/getting-started/cloudformation.yaml)
- [Load Balancer Controller](https://github.com/kubernetes-sigs/aws-load-balancer-controller/blob/main/docs/install/iam_policy.json)
- [Load Balancer Controller Target Group Binding Only](https://kubernetes-sigs.github.io/aws-load-balancer-controller/v2.4/deploy/installation/#iam-permission-subset-for-those-who-use-targetgroupbinding-only-and-dont-plan-to-use-the-aws-load-balancer-controller-to-manage-security-group-rules)
- [App Mesh Controller](https://github.com/aws/aws-app-mesh-controller-for-k8s/blob/master/config/iam/controller-iam-policy.json)
- [App Mesh Envoy Proxy](https://raw.githubusercontent.com/aws/aws-app-mesh-controller-for-k8s/master/config/iam/envoy-iam-policy.json)
- [Managed Service for Prometheus](https://docs.aws.amazon.com/prometheus/latest/userguide/set-up-irsa.html)
- [Node Termination Handler](https://github.com/aws/aws-node-termination-handler#5-create-an-iam-role-for-the-pods)
- [Velero](https://github.com/vmware-tanzu/velero-plugin-for-aws#option-1-set-permissions-with-an-iam-user)
- [VPC CNI](https://docs.aws.amazon.com/eks/latest/userguide/cni-iam-role.html)
- [Argocd](https://argo-cd.readthedocs.io/en/stable/)
- [Loki](https://grafana.com/docs/loki/latest/operations/storage/)

## Usage

```hcl
module "eks-role-services" {
  source  = "git@github.com:examplae/aws-eks-role-services.git"
  master_prefix       = "dev"
  aws_region          = "ap-southeast-1"
  assume_role         = "arn:aws:iam::111122223333:role/AWSAFTExecution"
  eks_provider_arn    = [
    "arn:aws:iam::111122223333:oidc-provider/oidc.eks.region-code.amazonaws.com/id/EXAMPLED539D4633E53DE1B71EXAMPLE"
  ]
  create_cluster_autoscaler = true
  cluster_autoscaler = {
    namespace_service_accounts = ["kube-infra:cluster-autoscaler"]
  }
  create_ebs_csi = true
  ebs_csi = {
    namespace_service_accounts = ["kube-infra:ebs-csi-controller-sa"]
  }
  create_aws_lb_controller = true
  aws_lb_controller = {
    namespace_service_accounts = ["kube-infra:aws-load-balancer-controller"]
  }
}
```

## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.2.0 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | >= 5.1.0, < 6.0.0 |
| <a name="requirement_random"></a> [random](#requirement\_random) | >= 3.4.3 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_aws"></a> [aws](#provider\_aws) | >= 5.1.0, < 6.0.0 |

## Modules

No modules.

## Resources

| Name | Type |
|------|------|
| [aws_iam_policy.appmesh_controller](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_policy) | resource |
| [aws_iam_policy.appmesh_envoy_proxy](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_policy) | resource |
| [aws_iam_policy.argocd](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_policy) | resource |
| [aws_iam_policy.aws_lb_controller](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_policy) | resource |
| [aws_iam_policy.aws_lb_targetgroup_only](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_policy) | resource |
| [aws_iam_policy.aws_prometheus](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_policy) | resource |
| [aws_iam_policy.cert_manager](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_policy) | resource |
| [aws_iam_policy.cluster_autoscaler](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_policy) | resource |
| [aws_iam_policy.ebs_csi](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_policy) | resource |
| [aws_iam_policy.efs_csi](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_policy) | resource |
| [aws_iam_policy.external_dns](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_policy) | resource |
| [aws_iam_policy.external_secrets](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_policy) | resource |
| [aws_iam_policy.fsx_lustre_csi](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_policy) | resource |
| [aws_iam_policy.karpenter_controller](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_policy) | resource |
| [aws_iam_policy.loki](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_policy) | resource |
| [aws_iam_policy.node_termination_handler](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_policy) | resource |
| [aws_iam_policy.velero](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_policy) | resource |
| [aws_iam_policy.vpc_cni](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_policy) | resource |
| [aws_iam_role.appmesh_controller](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role.appmesh_envoy_proxy](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role.argocd](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role.aws_lb_controller](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role.aws_lb_targetgroup_only](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role.aws_prometheus](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role.cert_manager](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role.cluster_autoscaler](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role.ebs_csi](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role.efs_csi](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role.external_dns](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role.external_secrets](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role.fsx_lustre_csi](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role.karpenter_controller](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role.loki](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role.node_termination_handler](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role.velero](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role.vpc_cni](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role_policy_attachment.appmesh_controller](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachment) | resource |
| [aws_iam_role_policy_attachment.appmesh_envoy_proxy](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachment) | resource |
| [aws_iam_role_policy_attachment.argocd](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachment) | resource |
| [aws_iam_role_policy_attachment.aws_lb_controller](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachment) | resource |
| [aws_iam_role_policy_attachment.aws_lb_targetgroup_only](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachment) | resource |
| [aws_iam_role_policy_attachment.aws_prometheus](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachment) | resource |
| [aws_iam_role_policy_attachment.cert_manager](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachment) | resource |
| [aws_iam_role_policy_attachment.cluster_autoscaler](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachment) | resource |
| [aws_iam_role_policy_attachment.ebs_csi](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachment) | resource |
| [aws_iam_role_policy_attachment.efs_csi](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachment) | resource |
| [aws_iam_role_policy_attachment.external_dns](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachment) | resource |
| [aws_iam_role_policy_attachment.external_secrets](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachment) | resource |
| [aws_iam_role_policy_attachment.fsx_lustre_csi](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachment) | resource |
| [aws_iam_role_policy_attachment.karpenter_controller](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachment) | resource |
| [aws_iam_role_policy_attachment.loki](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachment) | resource |
| [aws_iam_role_policy_attachment.node_termination_handler](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachment) | resource |
| [aws_iam_role_policy_attachment.velero](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachment) | resource |
| [aws_iam_role_policy_attachment.vpc_cni](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachment) | resource |
| [aws_caller_identity.current](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/caller_identity) | data source |
| [aws_iam_policy_document.appmesh_controller](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.appmesh_envoy_proxy](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.argocd](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.aws_lb_controller](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.aws_lb_targetgroup_only](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.aws_prometheus](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.cert_manager](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.cluster_autoscaler](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.ebs_csi](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.efs_csi](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.external_dns](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.external_secrets](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.fsx_lustre_csi](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.irsa_appmesh_controller](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.irsa_appmesh_envoy_proxy](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.irsa_argocd](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.irsa_aws_lb_controller](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.irsa_aws_lb_targetgroup_only](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.irsa_aws_prometheus](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.irsa_cert_manager](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.irsa_cluster_autoscaler](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.irsa_ebs_csi](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.irsa_efs_csi](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.irsa_external_dns](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.irsa_external_secrets](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.irsa_fsx_lustre_csi](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.irsa_karpenter_controller](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.irsa_loki](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.irsa_node_termination_handler](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.irsa_velero](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.irsa_vpc_cni](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.karpenter_controller](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.loki](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.node_termination_handler](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.velero](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.vpc_cni](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_partition.current](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/partition) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_eks_provider_arn"></a> [eks\_provider\_arn](#input\_eks\_provider\_arn) | Amazon Resource Name (ARN) of the EKS Identity Provider Configuration. | `list(string)` | n/a | yes |
| <a name="input_appmesh_controller"></a> [appmesh\_controller](#input\_appmesh\_controller) | List of values within the IAM role for Appmesh Controller. Map should contain the `namespace_service_accounts` | <pre>object({<br>    namespace_service_accounts = optional(list(string), ["infra-tools:appmesh-controller"])<br>  })</pre> | `{}` | no |
| <a name="input_appmesh_envoy_proxy"></a> [appmesh\_envoy\_proxy](#input\_appmesh\_envoy\_proxy) | List of values within the IAM role for Appmesh envoy proxy. Map should contain the `namespace_service_accounts` | <pre>object({<br>    namespace_service_accounts = optional(list(string), ["infra-tools:appmesh-controller"])<br>  })</pre> | `{}` | no |
| <a name="input_argocd"></a> [argocd](#input\_argocd) | List of values within the IAM role for Argocd. Map should contain the `namespace_service_accounts` | <pre>object({<br>    namespace_service_accounts = optional(list(string), ["argocd:argocd-server"])<br>  })</pre> | `{}` | no |
| <a name="input_assume_role"></a> [assume\_role](#input\_assume\_role) | AssumeRole to manage the resources within account that owns | `string` | `null` | no |
| <a name="input_assume_role_condition_test"></a> [assume\_role\_condition\_test](#input\_assume\_role\_condition\_test) | Name of the [IAM condition operator](https://docs.aws.amazon.com/IAM/latest/UserGuide/reference_policies_elements_condition_operators.html) to evaluate when assuming the role | `string` | `"StringEquals"` | no |
| <a name="input_aws_lb_controller"></a> [aws\_lb\_controller](#input\_aws\_lb\_controller) | List of values within the IAM role for Load Balancer Controller. Map should contain the `namespace_service_accounts` | <pre>object({<br>    namespace_service_accounts = optional(list(string), ["infra-tools:aws-load-balancer-controller"])<br>  })</pre> | `{}` | no |
| <a name="input_aws_lb_targetgroup_only"></a> [aws\_lb\_targetgroup\_only](#input\_aws\_lb\_targetgroup\_only) | List of values within the IAM role for  Load Balancer Controller. Map should contain the `namespace_service_accounts` | <pre>object({<br>    namespace_service_accounts = optional(list(string), ["infra-tools:aws-load-balancer-controller"])<br>  })</pre> | `{}` | no |
| <a name="input_aws_prometheus"></a> [aws\_prometheus](#input\_aws\_prometheus) | List of values within the IAM role for Amazon Managed Service for Prometheus. Map should contain the `namespace_service_accounts`, `workspace_arns` | <pre>object({<br>    namespace_service_accounts = optional(list(string), ["infra-tools:managed-service-prometheus"])<br>    workspace_arns             = optional(list(string), ["*"])<br>  })</pre> | `{}` | no |
| <a name="input_aws_region"></a> [aws\_region](#input\_aws\_region) | AWS Region name to deploy resources. | `string` | `"ap-southeast-1"` | no |
| <a name="input_cert_manager"></a> [cert\_manager](#input\_cert\_manager) | List of values within the IAM role for Cert Manager. Map should contain the `namespace_service_accounts`, `hosted_zone_arns` | <pre>object({<br>    namespace_service_accounts = optional(list(string), ["infra-tools:cert-manager"])<br>    hosted_zone_arns           = optional(list(string), ["arn:aws:route53:::hostedzone/*"])<br>  })</pre> | `{}` | no |
| <a name="input_cluster_autoscaler"></a> [cluster\_autoscaler](#input\_cluster\_autoscaler) | List of values within the IAM role for Cluster Autoscaler. Map should contain the `namespace_service_accounts`, `cluster_ids` | <pre>object({<br>    namespace_service_accounts = optional(list(string), ["infra-tools:cluster-autoscaler"])<br>    cluster_ids                = optional(list(string), [])<br>  })</pre> | `{}` | no |
| <a name="input_create_appmesh_controller"></a> [create\_appmesh\_controller](#input\_create\_appmesh\_controller) | Determines whether to attach the Appmesh Controller policy to the role | `bool` | `false` | no |
| <a name="input_create_appmesh_envoy_proxy"></a> [create\_appmesh\_envoy\_proxy](#input\_create\_appmesh\_envoy\_proxy) | Determines whether to attach the Appmesh envoy proxy policy to the role | `bool` | `false` | no |
| <a name="input_create_argocd"></a> [create\_argocd](#input\_create\_argocd) | Determines whether to create the IAM role for Argocd | `bool` | `false` | no |
| <a name="input_create_aws_lb_controller"></a> [create\_aws\_lb\_controller](#input\_create\_aws\_lb\_controller) | Determines whether to attach the Load Balancer Controller policy to the role | `bool` | `false` | no |
| <a name="input_create_aws_lb_targetgroup_only"></a> [create\_aws\_lb\_targetgroup\_only](#input\_create\_aws\_lb\_targetgroup\_only) | Determines whether to attach the Load Balancer Controller policy for the TargetGroupBinding only | `bool` | `false` | no |
| <a name="input_create_aws_prometheus"></a> [create\_aws\_prometheus](#input\_create\_aws\_prometheus) | Determines whether to attach the Amazon Managed Service for Prometheus IAM policy to the role | `bool` | `false` | no |
| <a name="input_create_cert_manager"></a> [create\_cert\_manager](#input\_create\_cert\_manager) | Determines whether to create the IAM role for Cert Manager | `bool` | `false` | no |
| <a name="input_create_cluster_autoscaler"></a> [create\_cluster\_autoscaler](#input\_create\_cluster\_autoscaler) | Determines whether to attach the Cluster Autoscaler IAM policy to the role | `bool` | `false` | no |
| <a name="input_create_ebs_csi"></a> [create\_ebs\_csi](#input\_create\_ebs\_csi) | Determines whether to attach the EBS CSI IAM policy to the role | `bool` | `false` | no |
| <a name="input_create_efs_csi"></a> [create\_efs\_csi](#input\_create\_efs\_csi) | Determines whether to attach the EFS CSI IAM policy to the role | `bool` | `false` | no |
| <a name="input_create_external_dns"></a> [create\_external\_dns](#input\_create\_external\_dns) | Determines whether to attach the External DNS IAM policy to the role | `bool` | `false` | no |
| <a name="input_create_external_secrets"></a> [create\_external\_secrets](#input\_create\_external\_secrets) | Determines whether to attach the External Secrets policy to the role | `bool` | `false` | no |
| <a name="input_create_fsx_lustre_csi"></a> [create\_fsx\_lustre\_csi](#input\_create\_fsx\_lustre\_csi) | Determines whether to attach the FSx for Lustre CSI Driver IAM policy to the role | `bool` | `false` | no |
| <a name="input_create_karpenter_controller"></a> [create\_karpenter\_controller](#input\_create\_karpenter\_controller) | Determines whether to attach the Karpenter Controller policy to the role | `bool` | `false` | no |
| <a name="input_create_loki"></a> [create\_loki](#input\_create\_loki) | Determines whether to attach the Loki IAM policy to the role | `bool` | `false` | no |
| <a name="input_create_node_termination_handler"></a> [create\_node\_termination\_handler](#input\_create\_node\_termination\_handler) | Determines whether to attach the Node Termination Handler policy to the role | `bool` | `false` | no |
| <a name="input_create_velero"></a> [create\_velero](#input\_create\_velero) | Determines whether to attach the Velero IAM policy to the role | `bool` | `false` | no |
| <a name="input_create_vpc_cni"></a> [create\_vpc\_cni](#input\_create\_vpc\_cni) | Determines whether to attach the VPC CNI IAM policy to the role | `bool` | `false` | no |
| <a name="input_custom_kms_arn"></a> [custom\_kms\_arn](#input\_custom\_kms\_arn) | AWS Key Management Service (AWS KMS) customer master key (CMK) to be used for encrypting the build project's. | `string` | `null` | no |
| <a name="input_ebs_csi"></a> [ebs\_csi](#input\_ebs\_csi) | List of values within the IAM role for EBS CSI. Map should contain the `namespace_service_accounts`, `custom_kms_arn` | <pre>object({<br>    namespace_service_accounts = optional(list(string), ["infra-tools:ebs-csi-controller-sa"])<br>    custom_kms_arn             = optional(list(string), [])<br>  })</pre> | `{}` | no |
| <a name="input_efs_csi"></a> [efs\_csi](#input\_efs\_csi) | List of values within the IAM role for EFS CSI. Map should contain the `namespace_service_accounts` | <pre>object({<br>    namespace_service_accounts = optional(list(string), ["infra-tools:efs-csi-controller-sa"])<br>  })</pre> | `{}` | no |
| <a name="input_external_dns"></a> [external\_dns](#input\_external\_dns) | List of values within the IAM role for External DNS. Map should contain the `namespace_service_accounts`, `hosted_zone_arns`, `assume_role_arns` | <pre>object({<br>    namespace_service_accounts = optional(list(string), ["infra-tools:external-dns"])<br>    hosted_zone_arns           = optional(list(string), ["arn:aws:route53:::hostedzone/*"])<br>    assume_role_arns           = optional(list(string), [])<br>  })</pre> | `{}` | no |
| <a name="input_external_secrets"></a> [external\_secrets](#input\_external\_secrets) | List of values within the IAM role for External Secrets. Map should contain the `namespace_service_accounts`, `secrets_manager_arns`, `ssm_parameter_arns` | <pre>object({<br>    namespace_service_accounts = optional(list(string), ["infra-tools:external-secrets"])<br>    secrets_manager_arns       = optional(list(string), ["arn:aws:secretsmanager:*:*:secret:*"])<br>    ssm_parameter_arns         = optional(list(string), ["arn:aws:ssm:*:*:parameter/*"])<br>    custom_kms_arn             = optional(string)<br>  })</pre> | `{}` | no |
| <a name="input_force_detach_policies"></a> [force\_detach\_policies](#input\_force\_detach\_policies) | Whether policies should be detached from this role when destroying | `bool` | `true` | no |
| <a name="input_fsx_lustre_csi"></a> [fsx\_lustre\_csi](#input\_fsx\_lustre\_csi) | List of values within the IAM role for Lustre CSI Driver. Map should contain the `namespace_service_accounts`, `service_role_arns` | <pre>object({<br>    namespace_service_accounts = optional(list(string), ["infra-tools:fsx-csi-node-sa"])<br>    service_role_arns          = optional(list(string), ["arn:aws:iam::*:role/aws-service-role/s3.data-source.lustre.fsx.amazonaws.com/*"])<br>  })</pre> | `{}` | no |
| <a name="input_karpenter_controller"></a> [karpenter\_controller](#input\_karpenter\_controller) | List of values within the IAM role for Karpenter Controller. Map should contain the `namespace_service_accounts`, `ssm_parameter_arns`, `enable_spot_termination`, `tag_key` | <pre>object({<br>    namespace_service_accounts = optional(list(string), ["infra-tools:karpenter"])<br>    ssm_parameter_arns         = optional(list(string), ["arn:aws:ssm:*:*:parameter/aws/service/*"])<br>    enable_spot_termination    = optional(bool, true)<br>    sqs_queue_arn              = optional(string)<br>    cluster_id                 = optional(list(string), ["*"])<br>    tag_key                    = optional(string, "karpenter.sh/discovery")<br>    custom_kms_arn             = optional(string)<br>  })</pre> | `{}` | no |
| <a name="input_loki"></a> [loki](#input\_loki) | List of values within the IAM role for loki. Map should contain the `namespace_service_accounts`, `s3_bucket_arns` | <pre>object({<br>    namespace_service_accounts = optional(list(string), ["infra-tools:loki"])<br>    s3_bucket_arns             = optional(list(string), ["*"])<br>  })</pre> | `{}` | no |
| <a name="input_master_prefix"></a> [master\_prefix](#input\_master\_prefix) | To specify a key prefix for aws resource | `string` | `"non-prod"` | no |
| <a name="input_max_session_duration"></a> [max\_session\_duration](#input\_max\_session\_duration) | Maximum CLI/API session duration in seconds between 3600 and 43200 | `number` | `null` | no |
| <a name="input_node_termination_handler"></a> [node\_termination\_handler](#input\_node\_termination\_handler) | List of values within the IAM role for Node Termination Handler. Map should contain the `namespace_service_accounts`, `sqs_queue_arns`, `autoscaling_group_id`, `custom_kms_arn` | <pre>object({<br>    namespace_service_accounts = optional(list(string), ["infra-tools:aws-node-termination-handler"])<br>    autoscaling_group_id       = optional(list(string), [])<br>    custom_kms_arn             = optional(string)<br>  })</pre> | `{}` | no |
| <a name="input_role_path"></a> [role\_path](#input\_role\_path) | Path of IAM role | `string` | `"/"` | no |
| <a name="input_role_permissions_boundary_arn"></a> [role\_permissions\_boundary\_arn](#input\_role\_permissions\_boundary\_arn) | Permissions boundary ARN to use for IAM role | `string` | `null` | no |
| <a name="input_sts_endpoints"></a> [sts\_endpoints](#input\_sts\_endpoints) | The list AWS Security Token Service (AWS STS) endpoint. | `list(string)` | <pre>[<br>  "sts.amazonaws.com"<br>]</pre> | no |
| <a name="input_tags"></a> [tags](#input\_tags) | A map of tags to add to all resources. | `map(string)` | `{}` | no |
| <a name="input_velero"></a> [velero](#input\_velero) | List of values within the IAM role for velero. Map should contain the `namespace_service_accounts`, `s3_bucket_arns` | <pre>object({<br>    namespace_service_accounts = optional(list(string), ["infra-tools:velero"])<br>    s3_bucket_arns             = optional(list(string), ["*"])<br>    custom_kms_arn             = optional(string)<br>  })</pre> | `{}` | no |
| <a name="input_vpc_cni"></a> [vpc\_cni](#input\_vpc\_cni) | List of values within the IAM role for VPC CNI. Map should contain the `namespace_service_accounts`, `enable_ipv4`, `enable_ipv6` | <pre>object({<br>    namespace_service_accounts = optional(list(string), ["infra-tools:aws-node"])<br>    enable_ipv4                = optional(bool, false)<br>    enable_ipv6                = optional(bool, false)<br>  })</pre> | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_appmesh_controller_iam_role_arn"></a> [appmesh\_controller\_iam\_role\_arn](#output\_appmesh\_controller\_iam\_role\_arn) | ARN of IAM role for Appmesh Controller |
| <a name="output_appmesh_controller_iam_role_name"></a> [appmesh\_controller\_iam\_role\_name](#output\_appmesh\_controller\_iam\_role\_name) | Name of IAM role for Appmesh Controller |
| <a name="output_appmesh_envoy_proxy_iam_role_arn"></a> [appmesh\_envoy\_proxy\_iam\_role\_arn](#output\_appmesh\_envoy\_proxy\_iam\_role\_arn) | ARN of IAM role for Appmesh envoy proxy |
| <a name="output_appmesh_envoy_proxy_iam_role_name"></a> [appmesh\_envoy\_proxy\_iam\_role\_name](#output\_appmesh\_envoy\_proxy\_iam\_role\_name) | Name of IAM role for Appmesh envoy proxy |
| <a name="output_argocd_iam_role_arn"></a> [argocd\_iam\_role\_arn](#output\_argocd\_iam\_role\_arn) | ARN of IAM role for Argocd |
| <a name="output_argocd_iam_role_name"></a> [argocd\_iam\_role\_name](#output\_argocd\_iam\_role\_name) | Name of IAM role for Argocd |
| <a name="output_aws_lb_controller_iam_role_arn"></a> [aws\_lb\_controller\_iam\_role\_arn](#output\_aws\_lb\_controller\_iam\_role\_arn) | ARN of IAM role for AWS Load Balancer Controller |
| <a name="output_aws_lb_controller_iam_role_name"></a> [aws\_lb\_controller\_iam\_role\_name](#output\_aws\_lb\_controller\_iam\_role\_name) | Name of IAM role for AWS Load Balancer Controller |
| <a name="output_aws_lb_targetgroup_only_iam_role_arn"></a> [aws\_lb\_targetgroup\_only\_iam\_role\_arn](#output\_aws\_lb\_targetgroup\_only\_iam\_role\_arn) | ARN of IAM role for AWS Load Balancer Controller addon in TargetGroup binding only |
| <a name="output_aws_lb_targetgroup_only_iam_role_name"></a> [aws\_lb\_targetgroup\_only\_iam\_role\_name](#output\_aws\_lb\_targetgroup\_only\_iam\_role\_name) | Name of IAM role for AWS Load Balancer Controller addon in TargetGroup binding only |
| <a name="output_aws_prometheus_iam_role_arn"></a> [aws\_prometheus\_iam\_role\_arn](#output\_aws\_prometheus\_iam\_role\_arn) | ARN of IAM role for Amazon Managed Service for Prometheus |
| <a name="output_aws_prometheus_iam_role_name"></a> [aws\_prometheus\_iam\_role\_name](#output\_aws\_prometheus\_iam\_role\_name) | Name of IAM role for Amazon Managed Service for Prometheus |
| <a name="output_cert_manager_iam_role_arn"></a> [cert\_manager\_iam\_role\_arn](#output\_cert\_manager\_iam\_role\_arn) | ARN of IAM role for Cert Manager |
| <a name="output_cert_manager_iam_role_name"></a> [cert\_manager\_iam\_role\_name](#output\_cert\_manager\_iam\_role\_name) | Name of IAM role for Cert Manager |
| <a name="output_cluster_autoscaler_iam_role_arn"></a> [cluster\_autoscaler\_iam\_role\_arn](#output\_cluster\_autoscaler\_iam\_role\_arn) | ARN of IAM role for Cluster autoscaler |
| <a name="output_cluster_autoscaler_iam_role_name"></a> [cluster\_autoscaler\_iam\_role\_name](#output\_cluster\_autoscaler\_iam\_role\_name) | Name of IAM role for Cluster autoscaler |
| <a name="output_ebs_csi_iam_role_arn"></a> [ebs\_csi\_iam\_role\_arn](#output\_ebs\_csi\_iam\_role\_arn) | ARN of IAM role for EBS CSI |
| <a name="output_ebs_csi_iam_role_name"></a> [ebs\_csi\_iam\_role\_name](#output\_ebs\_csi\_iam\_role\_name) | Name of IAM role for EBS CSI |
| <a name="output_efs_csi_iam_role_arn"></a> [efs\_csi\_iam\_role\_arn](#output\_efs\_csi\_iam\_role\_arn) | ARN of IAM role for EFS CSI |
| <a name="output_efs_csi_iam_role_name"></a> [efs\_csi\_iam\_role\_name](#output\_efs\_csi\_iam\_role\_name) | Name of IAM role for EFS CSI |
| <a name="output_external_dns_iam_role_arn"></a> [external\_dns\_iam\_role\_arn](#output\_external\_dns\_iam\_role\_arn) | ARN of IAM role for External DNS |
| <a name="output_external_dns_iam_role_name"></a> [external\_dns\_iam\_role\_name](#output\_external\_dns\_iam\_role\_name) | Name of IAM role for External DNS |
| <a name="output_external_secrets_iam_role_arn"></a> [external\_secrets\_iam\_role\_arn](#output\_external\_secrets\_iam\_role\_arn) | ARN of IAM role for External Secrets |
| <a name="output_external_secrets_iam_role_name"></a> [external\_secrets\_iam\_role\_name](#output\_external\_secrets\_iam\_role\_name) | Name of IAM role for External Secrets |
| <a name="output_fsx_lustre_csi_iam_role_arn"></a> [fsx\_lustre\_csi\_iam\_role\_arn](#output\_fsx\_lustre\_csi\_iam\_role\_arn) | ARN of IAM role for FSx Lustre |
| <a name="output_fsx_lustre_csi_iam_role_name"></a> [fsx\_lustre\_csi\_iam\_role\_name](#output\_fsx\_lustre\_csi\_iam\_role\_name) | Name of IAM role for FSx Lustre |
| <a name="output_karpenter_controller_iam_role_arn"></a> [karpenter\_controller\_iam\_role\_arn](#output\_karpenter\_controller\_iam\_role\_arn) | ARN of IAM role for Karpenter |
| <a name="output_karpenter_controller_iam_role_name"></a> [karpenter\_controller\_iam\_role\_name](#output\_karpenter\_controller\_iam\_role\_name) | Name of IAM role for Karpenter |
| <a name="output_karpenter_iam_role_arn"></a> [karpenter\_iam\_role\_arn](#output\_karpenter\_iam\_role\_arn) | ARN of IAM role for Karpenter |
| <a name="output_karpenter_iam_role_name"></a> [karpenter\_iam\_role\_name](#output\_karpenter\_iam\_role\_name) | Name of IAM role for Karpenter |
| <a name="output_loki_iam_role_arn"></a> [loki\_iam\_role\_arn](#output\_loki\_iam\_role\_arn) | ARN of IAM role for Loki |
| <a name="output_loki_iam_role_name"></a> [loki\_iam\_role\_name](#output\_loki\_iam\_role\_name) | Name of IAM role for Loki |
| <a name="output_node_termination_handler_iam_role_arn"></a> [node\_termination\_handler\_iam\_role\_arn](#output\_node\_termination\_handler\_iam\_role\_arn) | ARN of IAM role for Node Termination Handler |
| <a name="output_node_termination_handler_iam_role_name"></a> [node\_termination\_handler\_iam\_role\_name](#output\_node\_termination\_handler\_iam\_role\_name) | Name of IAM role for Node Termination Handler |
| <a name="output_velero_iam_role_arn"></a> [velero\_iam\_role\_arn](#output\_velero\_iam\_role\_arn) | ARN of IAM role for Velero |
| <a name="output_velero_iam_role_name"></a> [velero\_iam\_role\_name](#output\_velero\_iam\_role\_name) | Name of IAM role for Velero |
| <a name="output_vpc_cni_iam_role_arn"></a> [vpc\_cni\_iam\_role\_arn](#output\_vpc\_cni\_iam\_role\_arn) | ARN of IAM role for Amazon VPC CNI Plugin |
| <a name="output_vpc_cni_iam_role_name"></a> [vpc\_cni\_iam\_role\_name](#output\_vpc\_cni\_iam\_role\_name) | Name of IAM role for Amazon VPC CNI Plugin |
