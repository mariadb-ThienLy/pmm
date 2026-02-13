Vagrant.configure("2") do |config|
  config.vm.box = "generic/ubuntu2204"
  config.vm.provider "libvirt" do |libvirt|
    libvirt.cpus = 2
    libvirt.memory = 2048
  end

  # PMM Server
  config.vm.define "pmm-server" do |pmm|
    pmm.vm.hostname = "pmm-server"
    pmm.vm.network "private_network", ip: "192.168.56.60"
    pmm.vm.provider "libvirt" do |libvirt|
      libvirt.memory = 4096
      libvirt.cpus = 4
    end
    pmm.vm.provision "shell", path: "scripts/provision-pmm-server.sh"
  end

  # MySQL Server 1
  config.vm.define "mysql-1" do |mysql1|
    mysql1.vm.hostname = "mysql-1"
    mysql1.vm.network "private_network", ip: "192.168.56.61"
    mysql1.vm.provision "shell", path: "scripts/provision-mysql.sh", args: ["mysql-1", "192.168.56.61"]
  end

  # MySQL Server 2
  config.vm.define "mysql-2" do |mysql2|
    mysql2.vm.hostname = "mysql-2"
    mysql2.vm.network "private_network", ip: "192.168.56.62"
    mysql2.vm.provision "shell", path: "scripts/provision-mysql.sh", args: ["mysql-2", "192.168.56.62"]
  end

  # MySQL Server 3
  config.vm.define "mysql-3" do |mysql3|
    mysql3.vm.hostname = "mysql-3"
    mysql3.vm.network "private_network", ip: "192.168.56.63"
    mysql3.vm.provision "shell", path: "scripts/provision-mysql.sh", args: ["mysql-3", "192.168.56.63"]
  end
end
