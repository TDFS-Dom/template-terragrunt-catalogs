# Chuyên đề 5: Cilium
## Tuần 10 (5 ngày) — Từ cơ bản đến nâng cao

> `swohn` là prefix công ty. Bitbucket: `https://github.com/softwareOneHN/`

---

### Ngày 46: Kubernetes Networking cơ bản

**Lý thuyết (3h)**
- Kubernetes networking model: mỗi Pod có IP riêng, flat network
- 4 networking challenges:
  1. Container-to-Container (localhost)
  2. Pod-to-Pod (CNI)
  3. Pod-to-Service (kube-proxy / eBPF)
  4. External-to-Service (Ingress, LoadBalancer)
- CNI (Container Network Interface): plugin architecture
  - AWS VPC-CNI: mỗi Pod nhận ENI secondary IP từ VPC
  - Calico: overlay network (VXLAN/IPIP)
  - Cilium: eBPF-based networking
- kube-proxy modes: iptables vs IPVS vs eBPF replacement
- Service types: ClusterIP, NodePort, LoadBalancer, ExternalName
- DNS trong Kubernetes: CoreDNS, service discovery

**Thực hành (2h)**
- Kiểm tra networking hiện tại trên cluster:

```bash
# Xem CNI plugin đang dùng
kubectl get pods -n kube-system -l k8s-app=aws-node

# Xem Cilium pods
kubectl get pods -n kube-system -l k8s-app=cilium

# Kiểm tra Pod IP range
kubectl get nodes -o jsonpath='{.items[*].spec.podCIDR}'

# Xem network policies
kubectl get networkpolicies --all-namespaces

# Test Pod-to-Pod connectivity
kubectl exec -it <pod-a> -- curl <pod-b-ip>:8080
```

- Hiểu AWS VPC-CNI:
  - Mỗi node có ENI (Elastic Network Interface)
  - Mỗi ENI có multiple secondary IPs
  - Pod nhận secondary IP → Pod IP = VPC IP (routable)
  - Ưu điểm: native VPC networking, Security Groups
  - Nhược điểm: IP exhaustion, limited by ENI/IP per instance type

**Bài kiểm tra:** Giải thích tại sao Pod IP trong EKS là VPC IP (không phải overlay)

---

### Ngày 47: eBPF & Cilium Fundamentals

**Lý thuyết (3h)**
- eBPF (extended Berkeley Packet Filter):
  - Programmable kernel: chạy sandboxed programs trong Linux kernel
  - Use cases: networking, security, observability, tracing
  - eBPF vs iptables: performance, scalability, programmability
  - eBPF maps: key-value stores trong kernel space
- Cilium architecture:
  - Cilium Agent: DaemonSet trên mỗi node, quản lý eBPF programs
  - Cilium Operator: cluster-wide operations (IP allocation, CRD management)
  - Hubble: observability layer (flow logs, metrics, UI)
  - Cilium CLI: troubleshooting tool
- Cilium features:
  - CNI: Pod networking
  - kube-proxy replacement: eBPF-based service load balancing
  - Network Policies: L3/L4/L7 policies
  - Transparent encryption: WireGuard/IPsec
  - Bandwidth management
  - Multi-cluster (Cluster Mesh)

**Thực hành (2h)**
- Hiểu Cilium deployment mode trong project — CNI chaining:

```
AWS VPC-CNI (primary) → Cilium (chained)

Flow:
1. AWS VPC-CNI cấp IP cho Pod (ENI secondary IP)
2. Cilium chain on top: thêm eBPF programs cho networking
3. Cilium xử lý: network policies, load balancing, observability
4. AWS VPC-CNI vẫn quản lý IP allocation

Tại sao chaining thay vì replace?
- Giữ native VPC networking (Security Groups, VPC Flow Logs)
- Thêm Cilium features (L7 policies, Hubble, eBPF LB)
- Ít rủi ro hơn full replacement
```

- So sánh 3 deployment modes:

```
1. Standalone (replace VPC-CNI):
   - Cilium quản lý toàn bộ networking
   - Cần IPAM mode: cluster-pool hoặc eni
   
2. Chaining (project dùng):
   - chainingMode: aws-cni
   - VPC-CNI cấp IP, Cilium thêm features
   
3. kube-proxy replacement:
   - Cilium thay thế kube-proxy
   - eBPF-based service load balancing
```

**Bài kiểm tra:** So sánh ưu/nhược điểm của 3 deployment modes

---

### Ngày 48: Cilium Configuration trong Project

**Lý thuyết (2h)**
- Cilium Helm values: cấu trúc và các section quan trọng
- CNI chaining configuration: `cni.chainingMode`
- BPF settings: `bpf.masquerade`, `bpf.preallocateMaps`
- Hubble configuration: relay, UI, metrics
- Security contexts: capabilities (SYS_ADMIN, BPF, PERFMON)
- Resource management: requests/limits cho agent và operator

**Thực hành (3h)**
- Phân tích Cilium configuration trong project:

```yaml
# catalogs/modules/eks-addons/templates/default-charts/cilium.yaml

# CNI Chaining — chain on top of AWS VPC-CNI
cni:
  install: true
  chainingMode: aws-cni    # ← Key config: chain with VPC-CNI
  exclusive: false          # Không override CNI configs khác

# BPF Configuration
bpf:
  autoMount:
    enabled: true           # Auto-mount BPF filesystem
  root: /sys/fs/bpf
  masquerade: true          # eBPF-based IP masquerading (thay iptables)
  preallocateMaps: false
  datapathMode: veth

# Hubble — Observability
hubble:
  enabled: true
  relay:
    enabled: true
  ui:
    enabled: true
  metrics:
    enabled:
      - dns
      - drop
      - tcp
      - flow
      - icmp
      - http
```

- Phân tích GitOps deployment cho Cilium:

```hcl
# catalogs/modules/eks-addons/cilium.tf
# Terraform commit Cilium values lên Bitbucket → ArgoCD sync

resource "bitbucket_commit_file" "cilium" {
  repo_slug = var.bitbucket_repo.name
  workspace = "softwareOneHN"
  filename  = "default-charts/cilium/values.yaml"
  branch    = var.bitbucket_repo.branch
  content   = templatefile(".../cilium.yaml", {
    container_registry = var.container_registry_default
    tolerations        = var.tolerations_default
    node_selector      = var.node_selector_default
  })
}

resource "bitbucket_commit_file" "cilium_chart" {
  filename = "default-charts/cilium/Chart.yaml"
  content  = templatefile(".../chart.yaml", {
    name          = "cilium"
    version       = var.cilium.version       # "1.17.5"
    helm_registry = "https://helm.cilium.io/"
  })
}
```

- Hiểu Cilium version management qua Terraform variables:

```hcl
# catalogs/modules/eks-addons/variable.tf
variable "cilium" {
  type = object({
    version            = optional(string, "1.17.5")
    helm_registry      = optional(string)
    container_registry = optional(string)
    node_selector      = optional(string)
    tolerations        = optional(list(map(string)))
  })
}
```

**Bài kiểm tra:** Giải thích tại sao `bpf.masquerade = true` và ảnh hưởng đến traffic flow

---

### Ngày 49: Network Policies với Cilium

**Lý thuyết (3h)**
- Kubernetes NetworkPolicy: L3/L4 policies (ingress/egress)
- CiliumNetworkPolicy: extended policies
  - L7 policies: HTTP path/method, gRPC, Kafka topic
  - DNS-based policies: FQDN filtering
  - Identity-based policies: labels, namespaces, service accounts
- CiliumClusterwideNetworkPolicy: cluster-scope policies
- Policy enforcement modes:
  - `default`: enforce khi có policy, allow khi không có
  - `always`: deny all by default
  - `never`: disable enforcement
- Policy audit mode: log violations without blocking

**Thực hành (2h)**
- Viết Network Policies cho microservices:

```yaml
# Ví dụ 1: Chỉ cho phép frontend → backend
apiVersion: cilium.io/v2
kind: CiliumNetworkPolicy
metadata:
  name: backend-ingress
  namespace: app
spec:
  endpointSelector:
    matchLabels:
      app: backend
  ingress:
    - fromEndpoints:
        - matchLabels:
            app: frontend
      toPorts:
        - ports:
            - port: "8080"
              protocol: TCP

---
# Ví dụ 2: L7 policy — chỉ cho phép GET /api/v1/*
apiVersion: cilium.io/v2
kind: CiliumNetworkPolicy
metadata:
  name: api-l7-policy
  namespace: app
spec:
  endpointSelector:
    matchLabels:
      app: api-gateway
  ingress:
    - toPorts:
        - ports:
            - port: "8080"
          rules:
            http:
              - method: GET
                path: "/api/v1/.*"

---
# Ví dụ 3: DNS-based egress — chỉ cho phép access S3
apiVersion: cilium.io/v2
kind: CiliumNetworkPolicy
metadata:
  name: s3-egress-only
  namespace: app
spec:
  endpointSelector:
    matchLabels:
      app: data-processor
  egress:
    - toFQDNs:
        - matchPattern: "*.s3.ap-southeast-1.amazonaws.com"
      toPorts:
        - ports:
            - port: "443"
```

- Test network policies:

```bash
# Apply policy
kubectl apply -f backend-ingress.yaml

# Test allowed traffic
kubectl exec -n app frontend-pod -- curl backend:8080  # ✅ OK

# Test blocked traffic
kubectl exec -n app other-pod -- curl backend:8080  # ❌ Blocked

# Check Cilium policy status
kubectl exec -n kube-system cilium-xxxxx -- cilium policy get
```

**Bài kiểm tra:** Thiết kế network policies cho 3-tier app (frontend → backend → database)

---

### Ngày 50: Hubble Observability & Troubleshooting

**Lý thuyết (2h)**
- Hubble architecture:
  - Hubble Server: embedded trong Cilium Agent
  - Hubble Relay: aggregates flows từ tất cả nodes
  - Hubble UI: web dashboard
  - Hubble CLI: command-line flow inspection
- Flow types: L3/L4 (IP, TCP/UDP), L7 (HTTP, DNS, Kafka)
- Flow verdicts: FORWARDED, DROPPED, ERROR, AUDIT
- Hubble metrics: Prometheus-compatible
- Troubleshooting workflow: identify → observe → diagnose → fix

**Thực hành (3h)**
- Sử dụng Hubble CLI:

```bash
# Install Hubble CLI
export HUBBLE_VERSION=$(curl -s https://raw.githubusercontent.com/cilium/hubble/master/stable.txt)
curl -L --remote-name-all https://github.com/cilium/hubble/releases/download/$HUBBLE_VERSION/hubble-linux-amd64.tar.gz
tar xzvf hubble-linux-amd64.tar.gz

# Port-forward Hubble Relay
kubectl port-forward -n kube-system svc/hubble-relay 4245:80

# Observe all flows
hubble observe

# Filter by namespace
hubble observe --namespace app

# Filter dropped traffic
hubble observe --verdict DROPPED

# Filter by destination
hubble observe --to-pod app/backend

# Filter HTTP flows
hubble observe --protocol http --namespace app

# DNS queries
hubble observe --protocol dns
```

- Troubleshooting scenarios:

```bash
# Scenario 1: Pod không thể connect đến service
hubble observe --from-pod app/frontend --to-pod app/backend --verdict DROPPED
# → Kiểm tra NetworkPolicy

# Scenario 2: DNS resolution fails
hubble observe --protocol dns --from-pod app/frontend
# → Kiểm tra CoreDNS, CiliumNetworkPolicy egress DNS

# Scenario 3: External traffic bị block
hubble observe --from-pod app/api --to-fqdn "*.amazonaws.com" --verdict DROPPED
# → Kiểm tra egress policy cho AWS endpoints

# Cilium status check
kubectl exec -n kube-system cilium-xxxxx -- cilium status
kubectl exec -n kube-system cilium-xxxxx -- cilium endpoint list
kubectl exec -n kube-system cilium-xxxxx -- cilium bpf ct list global
```

- Hubble UI:

```bash
# Port-forward Hubble UI
kubectl port-forward -n kube-system svc/hubble-ui 12000:80

# Mở browser: http://localhost:12000
# → Service Map: visualize traffic flows giữa services
# → Flow Table: real-time flow logs
```

**Bài kiểm tra:** Debug scenario: application timeout khi gọi external API — sử dụng Hubble tìm root cause

---

## Tổng kết Tuần 10

| Ngày | Chủ đề | Kỹ năng đạt được |
|------|--------|-------------------|
| 46 | K8s Networking cơ bản | CNI, kube-proxy, Service types, VPC-CNI |
| 47 | eBPF & Cilium Fundamentals | eBPF concepts, Cilium architecture, deployment modes |
| 48 | Cilium Configuration | CNI chaining, BPF masquerade, Hubble, GitOps deployment |
| 49 | Network Policies | L3/L4/L7 policies, DNS-based, identity-based |
| 50 | Hubble & Troubleshooting | Flow observation, Hubble UI, debugging workflows |
