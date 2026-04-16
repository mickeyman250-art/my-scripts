#!/bin/bash

NODES_FILE="nodes.txt"
REMOTE_USER="arqam"

# Prompt for passwords once
read -s -p "Enter SSH password: " SSH_PASS
echo
read -s -p "Enter SUDO password: " SUDO_PASS
echo

for NODE in $(cat $NODES_FILE); do
    echo "=============================="
    echo "Installing NRPE on $NODE"
    echo "=============================="

    # Copy script using sshpass
    sshpass -p "$SSH_PASS" scp install_nrpe.sh ${REMOTE_USER}@${NODE}:/tmp/install_nrpe.sh

    # Run it as root using sudo -S
    sshpass -p "$SSH_PASS" ssh -o StrictHostKeyChecking=no ${REMOTE_USER}@${NODE} \
        "echo $SUDO_PASS | sudo -S chmod +x /tmp/install_nrpe.sh && echo $SUDO_PASS | sudo -S /tmp/install_nrpe.sh"

    if [ $? -eq 0 ]; then
        echo "✔ NRPE installed successfully on $NODE"
    else
        echo "✖ FAILED on $NODE"
    fi
done
