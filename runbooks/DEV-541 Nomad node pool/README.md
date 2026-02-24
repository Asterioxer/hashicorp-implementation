# DEV-541: Nomad Node Pool

This runbook documents placement control configurations to segregate workloads based on underlying node classes within our HashiCorp architecture blueprint.

## 1. Defining Node Classes

In our architecture, specific worker nodes are designated for specialized workloads by editing their `client.hcl` configuration:
- API-facing workloads are bound to `"api-nodes"`.
- Heavy processing workloads are bound to `"compute-intensive"`.

This is set natively:
```hcl
client {
  enabled    = true
  node_class = "api-nodes"
}
```

## 2. Using Constraints in Job Files

To enforce placement, Nomad jobs require `constraint` blocks:

```hcl
job "payment-gateway" {
  datacenters = ["us-east-1"]
  type        = "service"
  
  constraint {
    attribute = "${node.class}"
    value     = "api-nodes"
  }
}
```

By defining this attribute matching, the `payment-gateway` job is guaranteed by the Nomad scheduler to only execute on physical hardware explicitly tagged with the `api-nodes` class pool.
