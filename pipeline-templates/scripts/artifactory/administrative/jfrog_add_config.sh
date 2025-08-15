#!/bin/bash

artifactory_user=$1
artifactory_access_token=$2
artifactory_url=${3:-"brm.sartorius.com"}

jfrog config remove sartorius-brm --quiet || true
jfrog config add sartorius-brm --interactive=false --url="https://${artifactory_url}" --user=${artifactory_user} --access-token=${artifactory_access_token}
jfrog config use sartorius-brm

jfrog rt ping