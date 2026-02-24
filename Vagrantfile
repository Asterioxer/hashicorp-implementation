# -*- mode: ruby -*-
# vi: set ft=ruby :

Vagrant.configure("2") do |config|
  # Base Ubuntu 22.04 LTS image
  config.vm.box = "bento/ubuntu-22.04"

  # 3 Consul Servers
  (1..3).each do |i|
    config.vm.define "consul-#{i}" do |node|
      node.vm.hostname = "consul-#{i}"
      node.vm.network "private_network", ip: "192.168.56.1#{i}"
      node.vm.provider "virtualbox" do |vb|
        vb.memory = "1024"
        vb.cpus = 1
      end
    end
  end

  # 3 Nomad Servers
  (1..3).each do |i|
    config.vm.define "nomad-#{i}" do |node|
      node.vm.hostname = "nomad-#{i}"
      node.vm.network "private_network", ip: "192.168.56.2#{i}"
      node.vm.provider "virtualbox" do |vb|
        vb.memory = "1024"
        vb.cpus = 1
      end
    end
  end

  # 3 Vault Servers
  (1..3).each do |i|
    config.vm.define "vault-#{i}" do |node|
      node.vm.hostname = "vault-#{i}"
      node.vm.network "private_network", ip: "192.168.56.3#{i}"
      node.vm.provider "virtualbox" do |vb|
        vb.memory = "1024"
        vb.cpus = 1
      end
    end
  end

  # 2 Worker Nodes (Nomad Clients)
  (1..2).each do |i|
    config.vm.define "worker-#{i}" do |node|
      node.vm.hostname = "worker-#{i}"
      node.vm.network "private_network", ip: "192.168.56.4#{i}"
      node.vm.provider "virtualbox" do |vb|
        vb.memory = "2048"
        vb.cpus = 2
      end
    end
  end
end
