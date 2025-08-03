echo "--------------------------------"
echo "RUN THIS SCRIPT AS USER WITH SUDO PRIVILEGES"

echo "--------------------------------"
echo "Install Caddy"
# https://caddyserver.com/docs/install#debian-ubuntu-raspbian

sudo apt install -y debian-keyring debian-archive-keyring apt-transport-https curl
curl -1sLf 'https://dl.cloudsmith.io/public/caddy/stable/gpg.key' | sudo gpg --dearmor -o /usr/share/keyrings/caddy-stable-archive-keyring.gpg
curl -1sLf 'https://dl.cloudsmith.io/public/caddy/stable/debian.deb.txt' | sudo tee /etc/apt/sources.list.d/caddy-stable.list
chmod o+r /usr/share/keyrings/caddy-stable-archive-keyring.gpg
chmod o+r /etc/apt/sources.list.d/caddy-stable.list
sudo apt update
sudo apt install caddy

echo "--------------------------------"

echo "Create Caddyfile"
cat <<EOF > ~/Caddyfile
:80 {
        reverse_proxy :9000
}
EOF

# TODO add configuration to caddy file
touch ~/Caddyfile

sudo caddy stop

sudo caddy start --config ~/Caddyfile

sudo caddy reload


