data_dir  = "/opt/nomad/data"
bind_addr = "0.0.0.0"

server {
  enabled          = true
  bootstrap_expect = 5

  server_join {
    retry_join = ["provider=aws tag_key=Role tag_value=nomad-server"]
  }
}

acl {
  enabled = true
}

tls {
  http = true
  rpc  = true
  
  ca_file   = "/opt/nomad/tls/nomad-ca.pem"
  cert_file = "/opt/nomad/tls/server.pem"
  key_file  = "/opt/nomad/tls/server-key.pem"
  
  verify_server_hostname = true
  verify_https_client    = true
}
