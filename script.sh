#!/usr/bin/env bash
# Bootstrap script to set up CI/CD Sandbox Environment VM

set -e
export DEBIAN_FRONTEND=noninteractive

echo "[0/6] Updating apt package index and installing prerequisites..."
sudo apt update -y
sudo apt install -y ca-certificates curl gnupg lsb-release apt-transport-https

echo "[1/6] Installing Docker Engine if missing..."
if ! command -v docker >/dev/null 2>&1; then
    
    sudo install -m 0755 -d /etc/apt/keyrings
    if [ ! -f /etc/apt/keyrings/docker.asc ]; then
      sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
      sudo chmod a+r /etc/apt/keyrings/docker.asc
    fi

    # Add the Docker repository (no leading spaces allowed)
    sudo tee /etc/apt/sources.list.d/docker.sources <<-EOF
Types: deb
URIs: https://download.docker.com/linux/ubuntu
Suites: $(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}")
Components: stable
Signed-By: /etc/apt/keyrings/docker.asc
EOF

    sudo apt update -y
    sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

    sudo systemctl enable docker
    sudo systemctl start docker

    # Ensure vagrant user can use Docker without sudo
    target_user="${SUDO_USER:-vagrant}"
    sudo usermod -aG docker "$target_user" || true

else
    echo "Docker already installed."
fi


echo "[2/6] Installing Git if missing..."
if ! command -v git >/dev/null 2>&1; then
    sudo apt install -y git
else
    echo "Git already installed."
fi


echo "[3/6] Installing Node.js (LTS) + build tools if missing..."
if ! command -v node >/dev/null 2>&1; then
    curl -fsSL https://deb.nodesource.com/setup_lts.x | sudo -E bash -
    sudo apt install -y nodejs build-essential
else
    echo "Node.js already installed."
fi


echo "[4/6] Installing MiniKube and kubectl if missing..."
if ! command -v kubectl >/dev/null 2>&1; then
    # Install kubectl
    curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
    sudo install -o root -g root -m 0755 kubectl /usr/local/bin/kubectl
    rm kubectl
else
    echo "kubectl already installed."
fi


echo "[5/6] Cleaning apt cache..."
sudo apt autoremove -y
sudo apt clean -y


echo "[6/6] Displaying version summary..."
docker --version || true
git --version || true
node -v || true
npm -v || true
kubectl version --client || true



echo "------------------------------------------------------"
echo "🎉 CI/CD DevOps Sandbox environment setup completed!"
echo "------------------------------------------------------"
echo "ℹ️  Log out and back in for Docker group permissions to apply."
