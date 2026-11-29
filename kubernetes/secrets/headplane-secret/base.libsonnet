local secretUtils = import 'utils/secret-utils.libsonnet';

{
  namespace:: error ('namespace is required'),

  apiVersion: 'apps/v1',
  kind: 'list',
  items: [
    secretUtils.generateBitwardenSecret(
      secretName='headplane-secret',
      namespace=$.namespace,
      bwSecret=[
        secretUtils.generateBwSecret(
          bwSecretId='c24d0413-ba3c-4a57-8d88-b511007bc6a2',
          secretKeyName='cookie-secret',
        ),
        secretUtils.generateBwSecret(
          bwSecretId='a17f7370-631f-4793-b4de-b5110083688b',
          secretKeyName='headscale-api-key',
        ),
        secretUtils.generateBwSecret(
          bwSecretId='200c7f22-a917-4886-8703-b5110083c0ef',
          secretKeyName='oidc-client-secret',
        ),
      ],
    ),
  ],
}
