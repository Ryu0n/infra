resource "kubectl_manifest" "namespace_argocd" {
  yaml_body  = <<YAML
apiVersion: v1
kind: Namespace
metadata:
  name: argocd
YAML
  depends_on = [module.eks]
}

resource "helm_release" "argocd" {
  name       = "argocd"
  repository = "https://argoproj.github.io/argo-helm"
  chart      = "argo-cd"
  version    = "5.35.0"
  namespace  = "argocd"

  depends_on = [kubectl_manifest.namespace_argocd]

  set {
    name  = "configs.cm.server.insecure"
    value = "true"
  }
}
