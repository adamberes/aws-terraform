#!/bin/sh
#
#

OLDPWD=$(pwd)
cd ../onlyVpc
terraform destroy --auto-approve
cd "$OLDPWD"
terraform destroy --auto-approve
