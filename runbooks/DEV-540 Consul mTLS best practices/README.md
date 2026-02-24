# DEV-540: Consul mTLS Best Practices (Zero Trust)

This runbook outlines the required steps to enforce Zero Trust networking using Consul Connect mTLS.

## 1. Generating Certificates

To enable mutual TLS, Consul needs a Certificate Authority (CA) and leaf certificates for servers and clients.

On the primary server, bootstrap the built-in CA:
```bash
# Initialize CA
consul tls ca create

# Generate Server certificates (Repeat for each server)
consul tls cert create -server -dc us-east-1

# Generate Client certificates (For worker nodes)
consul tls cert create -client -dc us-east-1
```

*Ensure the `.pem` and `-key.pem` files are deposited into `/opt/consul/tls/` across your fleet, matching the mocked paths in `server.json` and `client.json`.*

## 2. Enabling Connect

In both `server.json` and `client.json`, the configuration block naturally enables Connect:
```json
"connect": {
  "enabled": true
}
```
Reload Consul (`consul reload`) on all agents to apply.

## 3. Bootstrapping ACLs

Before applying Zero Trust intentions, ACLs must be bootstrapped.
```bash
# Run ONCE on a server leader
consul acl bootstrap
```
*Save the generated `SecretID` (Management Token). Set it as your `CONSUL_HTTP_TOKEN` environment variable.*

## 4. Deploying the Connect-Enabled Nomad Job

Submit the sample job, which uses the Bridge network mode and spawns an automatically configured Envoy sidecar proxy representing the `payment-gateway`:
```bash
nomad job run payment-api.nomad
```

## 5. Validating Zero Trust (Intentions)

Consul's default behavior (via `default_policy: "deny"`) means that without explicit permission, microservices cannot communicate.

### Step A: Deny Traffic
Create a blanket deny rule (if default was allow, this guarantees zero trust):
```bash
consul intention create -deny * *
```
*Attempt to curl the API via its sidecar proxy port. The traffic will be aggressively dropped.*

### Step B: Allow Specific Traffic
Create an intention to specifically permit a web-frontend service to communicate with the `payment-api`:
```bash
consul intention create -allow web payment-api
```
*Only the authorized `web` service can now communicate with `payment-api` over an encrypted mTLS tunnel.* 

You have successfully achieved cryptographic identity enforcement decoupled from IP addresses.
