local secretUtils = import 'utils/secret-utils.libsonnet';

{
  namespace:: error 'namespace is required',

  apiVersion: 'v1',
  kind: 'List',
  items: [
    secretUtils.generateBitwardenSecret(
      secretName='prometheus-mikrotik-exporter-secret',
      namespace=$.namespace,
      bwSecret=[
        secretUtils.generateBwSecret(bwSecretId='f136ef69-73ee-4e23-9370-b520014960a5', secretKeyName='auth-password'),
        secretUtils.generateBwSecret(bwSecretId='60a8d2f9-c002-4475-a4b4-b520014980c5', secretKeyName='priv-password'),
      ],
    ),
  ],
}
