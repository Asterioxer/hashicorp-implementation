# DEV-542: Nomad Security Documentation

This runbook details how to enforce authentication, authorization, and TLS encryption natively within Nomad.

## 1. Enabling TLS

Per the production architecture, TLS is enabled for both HTTP and RPC in `server.hcl`:
```hcl
tls {
  http = true
  rpc  = true
  verify_server_hostname = true
  verify_https_client    = true
}
```
This guarantees that all API requests to Nomad must be authenticated via a client certificate (mTLS) and that Nomad agents verify the server they are communicating with is legitimate.

## 2. Bootstrapping ACLs

Nomad ACLs ensure that users or CI/CD systems only have permissions to execute approved actions.

In `server.hcl`, ACLs are turned on:
```hcl
acl {
  enabled = true
}
```

**Bootstrap the cluster (run once on a server leader):**
```bash
nomad acl bootstrap
```
*Save the `SecretID` returned. This is your Management Token. Set it broadly as `export NOMAD_TOKEN="<SecretID>"`.*

## 3. Creating and Testing Policies

We will deploy `api-policy.hcl` which grants limited capabilities to submit jobs to the `payments` namespace.

**Apply the policy:**
```bash
nomad acl policy apply api-policy nomad/api-policy.hcl
```

**Generate a Token linked to this policy:**
```bash
nomad acl token create -name="jenkins-deployer" -policy="api-policy"
```

### Unauthed Test
Clear your token and attempt to submit the payment job.
```bash
unset NOMAD_TOKEN
nomad job run nomad/payment-api.nomad
```
**Expected Result:** You will receive a `403 Forbidden` / `Permission denied` error.

## 4. Vault Integration for Job-Level Secrets

As seen in `nomad/payment-api.nomad` (mirrored from Page 7), Nomad jobs authenticate directly to Vault to fetch dynamic credentials:

```hcl
vault {
  policies = ["payment-db-read"]
}
...
template {
  data = <<EOH
    DB_USER="{{ with secret "database/creds/payment" }}{{ .Data.username }}{{ end }}"
  EOH
}
```

Because Nomad is integrated with Vault via a JWT auth method, Nomad seamlessly requests a Vault token scoped exactly to the `"payment-db-read"` policy on behalf of the job at launch time. If Vault determines the job is unauthorized, the template will fail to render, and Nomad will refuse to start the container. This represents complete Job-Level Policy Enforcement.
