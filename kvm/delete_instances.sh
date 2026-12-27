#!/bin/bash
# check for argument
if [ -z "$1" ]; then
  echo 'Usage: create_instance.sh [all, lb, app, lb1,lb2, app1, app2, app3]'
  exit 1
fi

# check for argument value
target=$1
allowed_list=('all' 'lb' 'app' 'lb1' 'lb2' 'app1' 'app2' 'app3')

found=false
for item in "${allowed_list[@]}"; do
    if [[ "$item" == "$target" ]]; then
        found=true
        break
    fi
done

if [[ "$found" == true ]]; then
    echo "Match found: $target"
else
    echo "Not in list"
fi

case "$target" in
  "lb")
    target_list=('lb1' 'lb2')
    ;;
  "app")
    target_list=('app1' 'app2' 'app3')
    ;;
  "all")
    target_list=('lb1' 'lb2' 'app1' 'app2' 'app3')
    ;;
  *)
    target_list=("$target")
    ;;
esac

# check for script start locatoin
if [ $(dirname $0) != '.' ]; then
  echo "You MUST run the script from the kvm folder directly"
  exit
fi

for line in ${target_list[@]}; do
  echo "Deleting $line"
  sudo virsh destroy $line
  sudo virsh undefine $line
  sudo virsh vol-delete --pool images $line.qcow2
  sudo virsh vol-delete --pool images $line-seed.iso
  sudo rm -fr /var/lib/libvirt/iames/$line.qcow2
  sudo rm -fr /var/lib/libvirt/iames/$line-seed.iso
done
# sudo virsh vol-delete --pool images debian-12-generic-amd64-20261018-2635.qcow2
