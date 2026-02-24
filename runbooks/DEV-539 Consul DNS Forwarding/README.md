# DEV-539: Consul DNS Forwarding

This runbook covers how to test and validate DNS resolution capabilities of the Consul cluster.

## 1. Test DNS Resolution

Consul answers DNS requests on port 8600. Using `dig`, we can look up the A record for the service tracked in DEV-538:
```bash
dig @127.0.0.1 -p 8600 payment-api.service.consul
```
The output should list the internal IP address of the client running the mock payment service.

## 2. Testing Recursor Forwarding

Since we set `recursors = ["8.8.8.8", "8.8.4.4"]` in `server.json`, you can test an external domain against the Consul DNS server:
```bash
dig @127.0.0.1 -p 8600 google.com
```
Consul will forward this request out and return an external internet IP cleanly.

## 3. Configure systemd-resolved (Optional OS Integration)

To use `.consul` domains without specifying the DNS server manually via `dig`, configure your local resolver:
```bash
sudo mkdir -p /etc/systemd/resolved.conf.d/
echo -e "[Resolve]\nDNS=127.0.0.1:8600\nDomains=~consul" | sudo tee /etc/systemd/resolved.conf.d/consul.conf
sudo systemctl restart systemd-resolved
```
