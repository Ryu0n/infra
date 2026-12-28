resource "kubectl_manifest" "namespace_nginx_ingress_controller" {
  count = var.enable_nginx_ingress_controller ? 1 : 0

  depends_on = [module.eks]

  yaml_body = <<YAML
apiVersion: v1
kind: Namespace
metadata:
  labels:
    app.kubernetes.io/instance: ingress-nginx
    app.kubernetes.io/name: ingress-nginx
  name: ingress-nginx
YAML
}

resource "helm_release" "nginx_ingress_controller" {
  count = var.enable_nginx_ingress_controller ? 1 : 0

  namespace  = "ingress-nginx"
  name       = "ingress-nginx"
  repository = "https://kubernetes.github.io/ingress-nginx"
  chart      = "ingress-nginx"
  version    = "4.11.1"

  depends_on = [kubectl_manifest.namespace_nginx_ingress_controller]

  set {
    name  = "controller.service.annotations.service\\.beta\\.kubernetes\\.io/aws-load-balancer-type"
    value = var.ingress_controller_load_balancer_type
  }

  set {
    name  = "controller.service.annotations.service\\.beta\\.kubernetes\\.io/aws-load-balancer-backend-protocol"
    value = "http"
  }

  set {
    name  = "controller.service.annotations.service\\.beta\\.kubernetes\\.io/aws-load-balancer-ssl-ports"
    value = "https"
  }

  set {
    name  = "controller.service.annotations.service\\.beta\\.kubernetes\\.io/aws-load-balancer-ssl-cert"
    value = var.ingress_controller_load_balancer_ssl_cert_arn
  }

  set {
    name  = "controller.service.annotations.service\\.beta\\.kubernetes\\.io/aws-load-balancer-connection-idle-timeout"
    value = "720"
  }

  set {
    name  = "controller.service.annotations.service\\.beta\\.kubernetes\\.io/aws-load-balancer-connection-draining-timeout"
    value = "720"
  }

  set {
    name  = "controller.service.targetPorts.https"
    value = "http"
  }
}
