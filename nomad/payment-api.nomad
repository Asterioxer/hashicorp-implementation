job "payment-gateway" {
  datacenters = ["us-east-1"]
  type        = "service"
  
  constraint {
    attribute = "${node.class}"
    value     = "api-nodes"
  }
  
  group "api" {
    count = 3
    
    network {
      mode = "bridge"
    }

    service {
      name = "payment-api"
      port = "9090"
      
      connect {
        sidecar_service {}
      }
      
      check {
        type     = "http"
        path     = "/health"
        interval = "10s"
        timeout  = "2s"
      }
    }
    
    task "gateway" {
      driver = "docker"
      
      vault {
        policies = ["payment-db-read"]
      }
      
      config {
        image = "glynac/payment-gateway:v1.4.2"
      }
      
      template {
        data = <<EOH
          DB_USER="{{ with secret "database/creds/payment" }}{{ .Data.username }}{{ end }}"
          DB_PASS="{{ with secret "database/creds/payment" }}{{ .Data.password }}{{ end }}"
        EOH
        destination = "secrets/db.env"
        env         = true
      }
    }
  }
}
