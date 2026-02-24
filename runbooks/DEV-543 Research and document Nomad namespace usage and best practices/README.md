# DEV-543: Nomad Namespace Usage

Enterprise multi-tenancy in Nomad is handled via Namespaces, allowing shared physical infrastructure to operate as isolated logical clusters.

## 1. Creating a Namespace

Using your Management token (`NOMAD_TOKEN` export), create the new logical bound:
```bash
nomad namespace apply -description="Payment gateway services" payments
```

## 2. Deploying a Job into a Namespace

Nomad jobs run in the `default` namespace unless otherwise specified. Submit the `payment-gateway` job directly into the `payments` bucket:

```bash
nomad job run -namespace=payments nomad/payment-api.nomad
```

## 3. Scoping ACLs to Namespaces

To prevent developers in other teams from stopping or modifying jobs in the payments namespace, tokens must be scoped tightly. 

Using the `api-policy.hcl` we created:
```hcl
namespace "payments" {
  capabilities = ["submit-job", "read-job", "read-logs"]
}
```

A developer issued a token tied to this policy will only have authorization context over the `payments` namespace, ensuring secure architectural and tenant isolation.
