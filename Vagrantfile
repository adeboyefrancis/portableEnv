
Vagrant.configure("2") do |config|
  
  # Baseline Box for DevOps Sandbox VM
  config.vm.box = "bento/ubuntu-22.04"

  # Sync Local Folder with VM
  config.vm.synced_folder "./", "/home/vagrant/PortableEnv"

  # Provider Configuration for VMware Desktop
  config.vm.provider "vmware_desktop" do |v|
    v.memory = "2048"
    v.cpus = 2
  end

  # Custome VM Settings
  config.vm.define "devopsvm" do |devops_vm|
    devops_vm.vm.hostname = "devops-vm"
    devops_vm.vm.network "forwarded_port", guest: 3000, host: 3000
  end 
end
