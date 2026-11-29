resource "kubectl_manifest" "hello_app" {
  manifest = yamldecode(
    file("${path.module}/manifests/applications/hello-app.yaml")
  )
}

resource "kubectl_manifest" "hello_route" {
  manifest = yamldecode(
    file("${path.module}/manifests/applications/hello-route.yaml")
  )

  depends_on = [
    kubectl_manifest.hello_app,
    kubectl_manifest.platform_gateway
  ]
}