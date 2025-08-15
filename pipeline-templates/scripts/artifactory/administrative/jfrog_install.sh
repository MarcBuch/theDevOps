#!/bin/bash

# TODO: add argument for version, set default to 'latest'
# TODO: add installation for JFrog Artifactory

wget -qO - https://releases.jfrog.io/artifactory/api/gpg/key/public | sudo apt-key add -;
echo "deb https://releases.jfrog.io/artifactory/jfrog-debs xenial contrib" | sudo tee -a /etc/apt/sources.list;
sudo apt update;
sudo apt install -y jfrog-cli-v2;
