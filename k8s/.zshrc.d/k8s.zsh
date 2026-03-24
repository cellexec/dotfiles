# Kubernetes configuration
export KUBECONFIG=/etc/rancher/k3s/k3s.yaml

alias k="kubectl"
alias fr="flux reconcile kustomization flux-system -n flux-system --with-source"
