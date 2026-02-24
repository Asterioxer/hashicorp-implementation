# DEV-544: Incident Playbook and DR (Phase 3)

This structured operational playbook expands on the troubleshooting paths defined on Page 17 of the architecture blueprint. It dictates steps for tracking down node failures, consensus loss, state corruption, and recovery timelines.

## 1. Node Failure (Data Plane)

**Symptom:** Nomad allocation failures, missing heartbeats, or Consul health checks failing for a physical worker node (e.g. EC2 instance crash).

**Action Plan:**
1. **Verify node status:**
   ```bash
   consul members | grep failed
   nomad node status
   ```
2. **Drain the node (if partially alive):**
   ```bash
   nomad node drain -enable <node-id>
   ```
   *Nomad will automatically reschedule the containers onto healthy nodes if the node is entirely dead.*
3. **Inspect Application Logs:**
   If the container is crashing but the physical node is fine:
   ```bash
   nomad alloc logs <alloc-id>
   ```
4. **Force Removal (if node cannot be recovered):**
   ```bash
   consul force-leave <node-name>
   ```

## 2. Consul Raft Consensus Loss (Control Plane)

**Symptom:** Services cannot register, KV store is read-only, `consul.raft.leader.lastContact` metrics spike in Grafana.

**Action Plan:**
1. **Check Systemd Logs:**
   ```bash
   journalctl -u consul -f
   ```
2. **Review Raft Peers:**
   ```bash
   consul operator raft list-peers
   ```
3. **Escalation Path:** If the cluster has lost quorum (e.g., 2 out of 3 servers died), a new leader cannot be elected. **Escalate to Tier 3 Infrastructure team.**
4. **Manual Recovery (Tier 3 Only):**
   A `peers.json` file must be manually assembled mapping the remaining alive node to force it to become the leader:
   ```json
   [
     {"id": "alive-node-id", "address": "10.0.0.1:8300", "non_voter": false}
   ]
   ```
   Place this in `/opt/consul/raft/peers.json` and restart the Consul service.

## 3. Vault State Loss (Catastrophic DR)

**Symptom:** Vault cluster is entirely unresponsive or storage backend is corrupted. 

**Expectations:**
- **RTO (Recovery Time Objective):** < 15 minutes.
- **RPO (Recovery Point Objective):** < 5 minutes (via automated cron snapshots).

**Action Plan:**
1. Do NOT attempt standard unseal if storage is verifiably corrupt.
2. Locate the most recent automated snapshot from the EFS/S3 backup mount (e.g., `vault_2024-05-19.snap`).
3. Stop the active Vault service to prevent split-brain: `systemctl stop vault`
4. Perform the Restore:
   ```bash
   vault operator raft snapshot restore /mnt/efs/backups/vault/vault_latest.snap
   ```
5. Start Vault: `systemctl start vault`

> [!WARNING]
> **Post-Restore Impact:** Restoring Vault rewrites the entire cryptographic state. All dynamic database credentials or Nomad JWT tokens issued *after* the snapshot was taken will instantly become invalid. Microservices may temporarily fail database authentication until they request new leases.

## 4. General Observability / Metrics Checks

Continuously monitor these endpoints via Prometheus to prevent incidents before they occur:
- **Consul/Nomad Host Health:** Hit `/v1/metrics` endpoints natively available on all agents.
- **Vault Status Check:** Verify `vault.core.unsealed` metric == `1`.

If anomalous behaviors resist the above operational playbooks for > 15 minutes, page the SRE On-Call.
