# Vorbereitung

## KVM

### Install required software

```command
sudo apt install libvirt-clients libvirt-daemon virt-install virt-viewer virt-manager cloud-utils
```

1. check that kvm driver is loaded `sudo lsmod | grep kvm`.
   either `kvm_intel` or `kvm_amd` must be loaded
1. check that user is member of `kvm` group `grep kvm /etc/group | grep $USER`

### Create kvm networks

```command
sudo virsh net-start default
sudo virsh net-autostart default
sudo virsh net-define ha-lab.xml
sudo virsh net-autostart ha-lab
sudo virsh net-start ha-lab
```

### Import Debian image

```command
pushd /var/lib/libvirt/images
sudo curl -LO https://cloud.debian.org/cdimage/cloud/bookworm/20261018-2635/debian-12-generic-amd64-20261018-2635.qcow2
popd

sudo qemu-img create -f qcow2 -F qcow2 \
  -b /var/lib/libvirt/images/debian-12-generic-amd64-20261018-2635.qcow2 \
  /var/lib/libvirt/images/lb1.qcow2 80G
```

### Create image for cloud-init

Achtung! In `kvm/clusternode-cloud-init/user-data` den eigenen public SSH Key hinterlegen!

```command
pushd kvm/foreman-cloud-init
sudo cloud-localds -N network-config-clusternode1 /var/lib/libvirt/images/lb1-seed.iso user-data meta-data
popd
```

## VM starten

```command
sudo virt-install \
  --name clusternode1 \
  --memory 2048 \
  --vcpus 1 \
  --os-variant almalinux9 \
  --import \
  --disk path=/var/lib/libvirt/images/lb1.qcow2,format=qcow2,bus=virtio \
  --disk path=/var/lib/libvirt/images/lb1-seed.iso,device=cdrom \
  --network network=default,model=virtio \
  --network network=foreman-lab,model=virtio \
  --graphics none \
  --noautoconsole
```

### get Foreman IP Address

```command
sudo virsh domifaddr lb1
```

Example output:

```text
 Name       MAC address          Protocol     Address
-------------------------------------------------------------------------------
 vnet2      52:54:00:44:86:22    ipv4         192.168.122.235/24
```

```command
export LB1_IP=$(sudo virsh domifaddr clusternode1 | grep ipv4 | awk '{ print $4 }' | cut -d '/' -f1)
```

### Cloud init cleanup

```command
sudo virsh change-media lb1 sda --eject --config 2>/dev/null || \
sudo virsh detach-disk lb1 /var/lib/libvirt/images/lb1-seed.iso --config
```

### Login

```command
ssh user@$LB1_IP # Hint: password = user
sudo -i
```

## VM pruefen

Achtung: Namensauflösung innerhalb der VM.

In `/etc/hosts` sicherstellen, dass folgender Eintrag entfernt wird:

```shell
127.0.1.1 server<n>.betadots.training server<n>
```

Weiter geht es mit [Grundlagen](../01_Grundlagen)
