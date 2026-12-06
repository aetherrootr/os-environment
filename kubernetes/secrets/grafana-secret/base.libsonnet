local secretUtils = import 'utils/secret-utils.libsonnet';

{
  namespace:: error ('namespace is required'),

  apiVersion: 'apps/v1',
  kind: 'list',
  items: [
    secretUtils.generateBitwardenSecret(
      secretName='grafana-secret',
      namespace=$.namespace,
      bwSecret=[
        secretUtils.generateBwSecret(
          bwSecretId='8fb9c134-8a1a-46c2-9e30-b2e60127f151',
          secretKeyName='password',
        ),
        secretUtils.generateBwSecret(
          bwSecretId='a1e07281-7da8-4223-9e42-b3030058d05f',
          secretKeyName='oauth-client-secret',
        ),
      ],
    ),
  ],
}
