
locals {
  gateway_api_objects = provider::kubectl::manifest_decode_multi(
    file("${path.module}/manifests/gateway-api/gateway-api-standard.yaml")
  )

  # Gateway API CustomResourceDefinitions
  gateway_api_crds = {
    for obj in local.gateway_api_objects :
    obj.metadata.name => obj
    if obj.kind == "CustomResourceDefinition"
  }

  # Other Kubernetes resources, including safe-upgrades policy
  gateway_api_other_resources = {
    for obj in local.gateway_api_objects :
    "${obj.kind}/${obj.metadata.name}" => obj
    if obj.kind != "CustomResourceDefinition"
  }
}

# Wait for CRDs to become established.
resource "kubectl_manifest" "gateway_api_crds" {
  for_each = local.gateway_api_crds

  manifest = each.value

  wait = {
    conditions = [
      {
        type   = "Established"
        status = "True"
      }
    ]
  }
}

# Manage non-CRD resources without the CRD Established condition.
resource "kubectl_manifest" "gateway_api_other" {
  for_each = local.gateway_api_other_resources

  manifest = each.value

  depends_on = [
    kubectl_manifest.gateway_api_crds
  ]
}
