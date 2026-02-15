# Chuyên đề 3: Karpenter
## Tuần 8 (5 ngày) — Từ cơ bản đến nâng cao

> `swohn` là prefix công ty. Bitbucket: `https://github.com/softwareOneHN/`

---

### Ngày 36: Kubernetes Scheduling cơ bản

**Lý thuyết (3h)**
- Kubernetes scheduling: kube-scheduler, node selection, pod placement
- Node resources: CPU, memory, allocatable vs capacity
- Labels & Selectors: nodeSelector, node affinity/anti-affinity
- Taints & Tolerations: NoSchedule, PreferNoSchedule, NoExecute
- Pod topology spread constraints
- Resource requests vs limits: QoS classes (Guaranteed, Burstable, BestEffort)
- Cluster Autoscaler vs Karpenter: so sánh kiến trúc và cách tiếp cận

**Thực hành (2h)**
- Hiểu node strategy trong project:

```
EKS Node Strategy:
├── infra-node (Managed Node Group)
│   ├── Taint: CriticalAddonsOnly=:NoSchedule
│   ├── Label: type=infra
│   ├── Purpose: system addons (ArgoCD, Karpenter, Cilium, Crossplane...)
│   └── Sizing: desired=1, min=0, max=2
│
└── workload nodes (Karpenter-managed)
    ├── Không có taint → application pods schedule tự do
    ├── Purpose: application workloads
    └── Auto-scaling theo demand
```

- Phân tích tại sao infra-node có taint `CriticalAddonsOnly`:

```hcl
# catalogs/units/eks-cluster/terragrunt.hcl
eks_managed_node_groups = {
  infra-node = {
    desired_size = 1
    min_size     = 0
    max_size     = 2
    taints = {
      dedicated = {
        key    = "CriticalAddonsOnly"
        effect = "NO_SCHEDULE"
      }
    }
    labels = {
      environment = local.env.master_prefix
      type        = "infra"
    }
  }
}
```

- Hiểu cách addons tolerate taint này:

```hcl
# catalogs/units/eks-addons/terragrunt.hcl
tolerations_default = [
  {
    key      = "CriticalAddonsOnly"
    operator = "Exists"
  }
]
node_selector_default = "type: infra"
```

**Bài kiểm tra:** Giải thích pod scheduling flow khi deploy application mới lên cluster

---

### Ngày 37: Karpenter Concepts — NodePool & EC2NodeClass

**Lý thuyết (3h)**
- Karpenter architecture: controller watches unschedulable pods → provisions nodes
- Core CRDs:
  - `NodePool` (v1): scheduling constraints, limits, disruption policies
  - `EC2NodeClass` (v1): AWS-specific config (AMI, subnets, security groups, userData)
- NodePool requirements: instance types, capacity types, architectures, zones
- `expireAfter`: max node lifetime (force rotation)
- `terminationGracePeriod`: graceful drain time
- Disruption policies: `consolidationPolicy`, `consolidateAfter`
- Consolidation types: `WhenEmpty` vs `WhenEmptyOrUnderutilized`
- Limits: CPU/memory caps cho NodePool

**Thực hành (2h)**
- Phân tích NodePool configuration trong project:

```yaml
# catalogs/modules/eks-addons/templates/karpenter/workload.yaml
apiVersion: karpenter.sh/v1
kind: NodePool
metadata:
  name: workloads
spec:
  template:
    metadata:
      labels:
        karpenter.sh/nodepool: workloads
    spec:
      expireAfter: 720h             # 30 ngày — force node rotation
      terminationGracePeriod: 10h   # 10 giờ drain gracefully
      nodeClassRef:
        group: karpenter.k8s.aws
        kind: EC2NodeClass
        name: workloads
      requirements:
        - key: "kubernetes.io/arch"
          operator: In
          values: ["arm64", "amd64"]       # Hỗ trợ cả ARM và x86
        - key: "karpenter.sh/capacity-type"
          operator: In
          values: ["spot"]                  # Chỉ dùng Spot instances
        - key: "karpenter.k8s.aws/instance-generation"
          operator: Gt
          values: ["2"]                     # Chỉ instance gen 3+
        - key: "karpenter.k8s.aws/instance-hypervisor"
          operator: In
          values: ["nitro"]                 # Chỉ Nitro-based instances
        - key: "node.kubernetes.io/instance-type"
          operator: In
          values:
            - "m6i.large"
            - "m5a.large"
            - "m6a.large"
            - "m6g.large"    # ARM (Graviton)
            - "m6gd.large"
            - "m7g.large"    # ARM (Graviton 3)
            - "m7gd.large"
  limits:
    cpu: 100                        # Max 100 vCPU cho NodePool
  disruption:
    consolidationPolicy: WhenEmptyOrUnderutilized
    consolidateAfter: 10m           # Consolidate sau 10 phút idle
```

- Phân tích EC2NodeClass:

```yaml
apiVersion: karpenter.k8s.aws/v1
kind: EC2NodeClass
metadata:
  name: workloads
spec:
  amiFamily: Bottlerocket            # OS tối ưu cho containers
  amiSelectorTerms:
    - alias: bottlerocket@latest     # Luôn dùng AMI mới nhất
  role: nonprod-shared-service-karpenter-eks-node-group
  subnetSelectorTerms:
    - tags:
        karpenter.sh/discovery: "true"
  securityGroupSelectorTerms:
    - tags:
        Name: "nonprod-shared-service-node-sg"
  userData: |
    [settings.kubernetes]
    kube-api-qps = 30
    [settings.kernel]
    lockdown = "integrity"           # Kernel security
    [settings.host-containers.admin]
    enabled = false                  # Disable admin container
  blockDeviceMappings:
    - deviceName: /dev/xvda          # OS volume
      ebs:
        volumeType: gp3
        volumeSize: 4Gi
        encrypted: true
        kmsKeyID: arn:aws:kms:...    # KMS encryption
    - deviceName: /dev/xvdb          # Container data volume
      ebs:
        volumeType: gp3
        volumeSize: 30Gi
        encrypted: true
        kmsKeyID: arn:aws:kms:...
  kubelet:
    maxPods: 48
```

- Giải thích từng requirement và tại sao chọn giá trị đó

**Bài kiểm tra:** Thiết kế NodePool cho GPU workloads (instance types p3/g4, On-Demand, limits)

---

### Ngày 38: Karpenter IAM & Infrastructure Setup

**Lý thuyết (2h)**
- IRSA (IAM Roles for Service Accounts): cách Karpenter authenticate với AWS
- Karpenter controller permissions: EC2, EKS, SSM, SQS, IAM
- Node IAM role: instance profile cho nodes Karpenter tạo
- SQS queue: Spot interruption handling
- EventBridge rules: health events, spot interruption, rebalance, state change
- Tag-based discovery: `karpenter.sh/discovery` tag

**Thực hành (3h)**
- Phân tích IRSA setup cho Karpenter controller:

```hcl
# catalogs/modules/eks-addons/karpenter_controller.tf

# 1. Trust policy — cho phép ServiceAccount assume role
data "aws_iam_policy_document" "irsa_karpenter_controller" {
  dynamic "statement" {
    for_each = var.eks_provider_arn
    content {
      effect  = "Allow"
      actions = ["sts:AssumeRoleWithWebIdentity"]
      principals {
        type        = "Federated"
        identifiers = [statement.value]  # OIDC provider ARN
      }
      condition {
        test     = "StringEquals"
        variable = "...oidc...:sub"
        values   = ["system:serviceaccount:infra-tools:karpenter"]
      }
    }
  }
}

# 2. IAM Role
resource "aws_iam_role" "karpenter_controller" {
  name = "${local.cluster_name}-karpenter-controller-role"
  assume_role_policy = data.aws_iam_policy_document.irsa_karpenter_controller[0].json
}

# 3. Policy — EC2, EKS, SSM, SQS permissions
data "aws_iam_policy_document" "karpenter_controller" {
  statement {
    actions = [
      "ec2:CreateFleet", "ec2:CreateTags",
      "ec2:DescribeInstances", "ec2:DescribeSubnets",
      "ec2:DescribeInstanceTypes", "ec2:RunInstances",
      "ec2:TerminateInstances", "ec2:DeleteLaunchTemplate",
      "eks:DescribeCluster", "pricing:GetProducts",
      ...
    ]
    resources = ["*"]
  }
  # Conditional: SQS permissions cho Spot termination
  dynamic "statement" {
    for_each = var.karpenter_controller.enable_spot_termination ? [1] : []
    content {
      actions   = ["sqs:DeleteMessage", "sqs:GetQueueUrl", "sqs:ReceiveMessage"]
      resources = ["arn:...:sqs:*:${local.account_id}:*"]
    }
  }
}
```

- Phân tích SQS + EventBridge cho Spot interruption:

```hcl
# SQS Queue nhận events từ EventBridge
resource "aws_sqs_queue" "karpenter_controller_queue" {
  name              = "${local.cluster_name}-karpenter"
  kms_master_key_id = var.custom_kms_arn  # Encrypted
}

# 4 EventBridge rules gửi events đến SQS:
# 1. HealthEvent — AWS health events
# 2. SpotInterrupt — EC2 Spot interruption warning
# 3. InstanceRebalance — EC2 rebalance recommendation
# 4. InstanceStateChange — EC2 state change notification
```

- Trace luồng: EventBridge Rule → SQS Queue → Karpenter Controller → Drain & Replace Node

**Bài kiểm tra:** Vẽ sơ đồ IAM trust chain từ Karpenter Pod → IRSA → AWS API

---

### Ngày 39: Karpenter Helm Deployment & GitOps Integration

**Lý thuyết (2h)**
- Karpenter Helm chart: cấu trúc values, controller settings
- Karpenter settings: clusterName, clusterEndpoint, interruptionQueue
- Batch provisioning: `batchMaxDuration`, `batchIdleDuration`
- Log levels: debug, info, error
- Priority class: `system-cluster-critical`
- GitOps pattern: Terraform tạo Helm values → commit lên Bitbucket → ArgoCD sync

**Thực hành (3h)**
- Phân tích Helm values template:

```yaml
# catalogs/modules/eks-addons/templates/default-charts/karpenter.yaml
karpenter:
  serviceAccount:
    create: true
    name: "karpenter"
    annotations:
      eks.amazonaws.com/role-arn: ${role}  # IRSA role ARN
  replicas: 1
  priorityClassName: system-cluster-critical
  hostNetwork: false
  dnsPolicy: Default
  tolerations:
    - key: CriticalAddonsOnly
      operator: Exists
  controller:
    image:
      tag: 1.5.1
    resources:
      requests:
        cpu: 200m
        memory: 256Mi
  settings:
    clusterName: ${cluster_id}
    clusterEndpoint: ${cluster_endpoint}
    interruptionQueue: ${queue_name}
    batchMaxDuration: 10s
    batchIdleDuration: 1s
```

- Phân tích GitOps flow cho Karpenter:

```hcl
# Terraform commit Helm values lên Bitbucket
resource "bitbucket_commit_file" "karpenter_controller" {
  repo_slug = var.bitbucket_repo.name
  filename  = "default-charts/karpenter/values.yaml"
  workspace = var.bitbucket_workspace
  branch    = var.bitbucket_repo.branch
  content   = templatefile(".../karpenter.yaml", {
    cluster_id       = local.cluster_name
    cluster_endpoint = var.eks_cluster_endpoint
    queue_name       = "${local.cluster_name}-karpenter"
    role             = aws_iam_role.karpenter_controller[0].arn
  })
}

# Commit NodePool + EC2NodeClass manifests
resource "bitbucket_commit_file" "karpenter_node_default" {
  filename = "default-charts/eks-node-templates/workload.yaml"
  content  = templatefile(".../karpenter/workload.yaml", {
    cluster_id        = local.cluster_name
    node_role         = "${local.cluster_name}-karpenter-eks-node-group"
    security_group_id = var.karpenter_controller.security_group_id
    kms_arn           = var.custom_kms_arn
  })
}
```

- Hiểu lifecycle `ignore_changes = [content]`: Terraform chỉ tạo lần đầu, sau đó ArgoCD quản lý

**Bài kiểm tra:** Giải thích tại sao dùng `ignore_changes` cho Bitbucket commit files

---

### Ngày 40: Karpenter Operations — Scaling, Consolidation & Troubleshooting

**Lý thuyết (2h)**
- Provisioning flow: Unschedulable Pod → Karpenter evaluates → Launch EC2 → Pod scheduled
- Consolidation strategies:
  - `WhenEmpty`: chỉ terminate node khi không có pods
  - `WhenEmptyOrUnderutilized`: terminate + replace với node nhỏ hơn
- Disruption budgets: control số nodes bị disrupt cùng lúc
- Drift detection: AMI updates, SecurityGroup changes
- Monitoring: Karpenter metrics (Prometheus), CloudWatch
- Troubleshooting: node not launching, pods pending, consolidation loops

**Thực hành (3h)**
- Scenario 1: Scale-up test

```bash
# Deploy workload yêu cầu nhiều resources
kubectl apply -f - <<EOF
apiVersion: apps/v1
kind: Deployment
metadata:
  name: inflate
spec:
  replicas: 10
  selector:
    matchLabels:
      app: inflate
  template:
    metadata:
      labels:
        app: inflate
    spec:
      containers:
        - name: inflate
          image: public.ecr.aws/eks-distro/kubernetes/pause:3.7
          resources:
            requests:
              cpu: "1"
              memory: "1Gi"
EOF

# Quan sát Karpenter logs
kubectl logs -n infra-tools -l app.kubernetes.io/name=karpenter -f

# Kiểm tra nodes mới
kubectl get nodes -l karpenter.sh/nodepool=workloads
```

- Scenario 2: Consolidation test

```bash
# Scale down → trigger consolidation
kubectl scale deployment inflate --replicas=2

# Quan sát Karpenter consolidate nodes
kubectl get nodeclaims -w
```

- Scenario 3: Troubleshooting

```bash
# Pod pending — kiểm tra events
kubectl describe pod <pending-pod>

# Karpenter không launch node — kiểm tra logs
kubectl logs -n infra-tools -l app.kubernetes.io/name=karpenter | grep -i error

# Kiểm tra NodePool status
kubectl describe nodepool workloads

# Kiểm tra EC2NodeClass
kubectl describe ec2nodeclass workloads

# Kiểm tra SQS queue (Spot interruption)
aws sqs get-queue-attributes \
  --queue-url https://sqs.ap-southeast-1.amazonaws.com/<account>/nonprod-shared-service-karpenter \
  --attribute-names ApproximateNumberOfMessages
```

**Bài kiểm tra:** Thiết kế Karpenter config cho production: On-Demand cho critical workloads, Spot cho batch jobs (2 NodePools)

---

## Tổng kết Tuần 8

| Ngày | Chủ đề | Kỹ năng đạt được |
|------|--------|-------------------|
| 36 | K8s Scheduling cơ bản | Taints, tolerations, node affinity, resource management |
| 37 | NodePool & EC2NodeClass | Karpenter CRDs, requirements, disruption policies |
| 38 | IAM & Infrastructure | IRSA, SQS, EventBridge, tag-based discovery |
| 39 | Helm & GitOps | Helm values, Bitbucket commit, ArgoCD sync pattern |
| 40 | Operations | Scaling, consolidation, monitoring, troubleshooting |
