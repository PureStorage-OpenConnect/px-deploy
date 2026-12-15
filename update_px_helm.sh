#!/bin/bash

# update "offline" portworx helm repo to latest version

rm -rf assets/px-helm/portworx
mkdir px_helm_tmp

git clone https://github.com/portworx/helm.git px_helm_tmp
cp -a px_helm_tmp/charts/portworx assets/px-helm/

rm -rf px_helm_tmp
