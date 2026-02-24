# DEV-538: Consul Service Discovery

This runbook covers the commands to validate Consul service discovery capabilities of the Consul cluster.

## 1. Deploying the Configurations

Assure that the `server.json` and `client.json` are placed in `/etc/consul.d/` on their respective nodes.
You can then start Consul:
```bash
# On the 3 Servers:
sudo consul agent -config-dir=/etc/consul.d/ -bind=<NODE_PRIVATE_IP>

# On the Client:
sudo consul agent -config-dir=/etc/consul.d/ -bind=<CLIENT_PRIVATE_IP>
```

## 2. Validating the Cluster

Check that all nodes have successfully joined using Raft consensus:
```bash
consul members
```
You should see 3 nodes listed as `server` and 1 node listed as `client`, all returning a status of `alive`.

## 3. Registering the Service

Place `payment.json` into the `/etc/consul.d/` directory on the client node and issue a reload:
```bash
sudo cp path/to/repo/consul/payment.json /etc/consul.d/
consul reload
```

**Verify the service registered:**
```bash
consul catalog services
```
You should see `consul` and `payment-api` in the catalog.
