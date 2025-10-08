#!/bin/sh
#
#

OLDPWD=$(pwd)
cd ../onlyVpc
terraform apply --auto-approve
cd "$OLDPWD"
terraform apply --auto-approve
