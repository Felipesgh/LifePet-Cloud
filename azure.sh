#!/bin/bash

az login

az group create \
  --name rg-lifepet \
  --location eastus2

az vm create \
  --resource-group rg-lifepet \
  --name vm-lifepet \
  --image Ubuntu2204 \
  --admin-username azureuser \
  --generate-ssh-keys \
  --size Standard_D2s_v3

az vm open-port \
  --resource-group rg-lifepet \
  --name vm-lifepet \
  --port 8080

az vm open-port \
  --resource-group rg-lifepet \
  --name vm-lifepet \
  --port 22

az vm run-command invoke \
  --resource-group rg-lifepet \
  --name vm-lifepet \
  --command-id RunShellScript \
  --scripts "
    sudo apt update &&
    sudo apt install -y docker.io docker-compose git nano &&
    sudo systemctl enable docker &&
    sudo systemctl start docker &&
    sudo usermod -aG docker azureuser
  "

az vm show \
  -d \
  -g rg-lifepet \
  -n vm-lifepet \
  --query publicIps \
  -o tsv > outputs/ip.txt

echo "VM criada!"