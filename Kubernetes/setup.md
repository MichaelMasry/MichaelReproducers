# Start

## Setup Minimium LXD VMs:

Master (Control Plane) VM
```
lxc launch ubuntu:24.04 k8s-master --vm \
  -c limits.cpu=2 \
  -c limits.memory=4GiB \
  -d root,size=20GiB
```

Worker VM
```
lxc launch ubuntu:24.04 k8s-worker-1 --vm \
  -c limits.cpu=2 \
  -c limits.memory=2GiB \
  -d root,size=20GiB
```
```
lxc config device override k8s-master eth0 ipv4.address=10.12.242.178
lxc config device override k8s-worker-1 eth0 ipv4.address=10.12.242.210
```
`lxc exec <node> -- bash` for bash access.

## Initialize the VMs (Disable SWAP and enable IPFWD):
```
swapoff -a
sed -i '/ swap / s/^/#/' /etc/fstab
modprobe overlay
modprobe br_netfilter
printf "overlay\nbr_netfilter\n" > /etc/modules-load.d/k8s.conf
printf "net.bridge.bridge-nf-call-iptables = 1\nnet.bridge.bridge-nf-call-ip6tables = 1\nnet.ipv4.ip_forward = 1\n" > /etc/sysctl.d/k8s.conf
sysctl --system
echo 'export TERM=xterm-256color' >> ~/.bashrc
source ~/.bashrc
```

## Install K8s:
```
sudo apt-get update
sudo apt-get install -y apt-transport-https ca-certificates curl gnupg
curl -fsSL https://pkgs.k8s.io/core:/stable:/v1.38/deb/Release.key | sudo gpg --dearmor -o /etc/apt/keyrings/kubernetes-apt-keyring.gpg
sudo chmod 644 /etc/apt/keyrings/kubernetes-apt-keyring.gpg
echo 'deb [signed-by=/etc/apt/keyrings/kubernetes-apt-keyring.gpg] https://pkgs.k8s.io/core:/stable:/v1.38/deb/ /' | sudo tee /etc/apt/sources.list.d/kubernetes.list
sudo chmod 644 /etc/apt/sources.list.d/kubernetes.list
sudo apt-get update
sudo apt-get install -y kubectl kubelet kubeadm containerd
sudo apt-mark hold kubelet kubeadm kubectl
sudo systemctl enable --now kubelet
```
## Init Master only
```
snap install helm
export PATH=$PATH:/snap/bin
kubeadm init --apiserver-advertise-address 10.12.242.178 --pod-network-cidr "10.244.0.0/16" --upload-certs
```
### To start using your cluster, you need to run the following as a regular user:
```
  mkdir -p $HOME/.kube
  sudo cp -i /etc/kubernetes/admin.conf $HOME/.kube/config
  sudo chown $(id -u):$(id -g) $HOME/.kube/config
```
### Alternatively, if you are the root user, you can run:
```
  export KUBECONFIG=/etc/kubernetes/admin.conf
```
### Install CNI
```
kubectl apply -f https://github.com/flannel-io/flannel/releases/latest/download/kube-flannel.yml
```
### Generate token to join:
```
kubeadm token create --print-join-command
```

## Init worker and join:
```
kubeadm join 10.12.242.178:6443 --token ml3qx2.4ep8x2jhf71w7ik2 \
        --discovery-token-ca-cert-hash sha256:d8479891f1a609e2e55cfe906c4c3832614130ca83deaf2426664ef0860e4f23
```
