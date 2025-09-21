#!/usr/bin/env bash
set -e

# Функція для перевірки наявності команди
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

echo "[INFO] Перевірка та встановлення необхідних інструментів..."

# === Docker ===
if ! command_exists docker; then
    echo "[INFO] Встановлення Docker..."
    sudo apt-get update
    sudo apt-get install -y ca-certificates curl gnupg lsb-release
    sudo mkdir -p /etc/apt/keyrings
    curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
    echo \
      "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] \
      https://download.docker.com/linux/ubuntu \
      $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
    sudo apt-get update
    sudo apt-get install -y docker-ce docker-ce-cli containerd.io
    sudo usermod -aG docker $USER
else
    echo "[OK] Docker вже встановлено."
fi

# === Docker Compose ===
if ! command_exists docker-compose; then
    echo "[INFO] Встановлення Docker Compose..."
    sudo curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" \
      -o /usr/local/bin/docker-compose
    sudo chmod +x /usr/local/bin/docker-compose
else
    echo "[OK] Docker Compose вже встановлено."
fi

# === Python 3.9+ ===
if command_exists python3; then
    PYV=$(python3 -V 2>&1 | awk '{print $2}')
    if dpkg --compare-versions "$PYV" ge "3.9"; then
        echo "[OK] Python $PYV встановлено."
    else
        echo "[INFO] Python < 3.9, встановлюю 3.10..."
        sudo apt-get install -y python3.10 python3.10-venv python3.10-distutils
    fi
else
    echo "[INFO] Встановлюю Python 3.10..."
    sudo apt-get update
    sudo apt-get install -y python3.10 python3.10-venv python3.10-distutils
fi

# === pip ===
if ! command_exists pip3; then
    echo "[INFO] Встановлення pip..."
    curl -sS https://bootstrap.pypa.io/get-pip.py | python3
else
    echo "[OK] pip вже встановлено."
fi

# === Python-бібліотеки ===
for pkg in torch torchvision pillow django; do
    if python3 -c "import $pkg" 2>/dev/null; then
        echo "[OK] Python-бібліотека $pkg встановлена."
    else
        echo "[INFO] Встановлення $pkg..."
        pip3 install $pkg
    fi
done

echo "[DONE] Середовище готове!"
