local k8sUtils = import 'utils/k8s-utils.libsonnet';
local gatewayUtils = import 'utils/gateway-utils.libsonnet';
local headplaneConfig = importstr 'config/config.yaml';

{
  namespace:: error ('namespace is required'),
  appName:: error ('appName is required'),
  port:: std.parseYaml(headplaneConfig).server.port,

  local containerImage = 'ghcr.io/tale/headplane:0.8.2',
  local host = k8sUtils.getServiceHostname(serviceName=$.appName),

  local healthcheck = {
    exec: { command: ['/bin/hp_healthcheck'] },
    timeoutSeconds: 5,
    periodSeconds: 10,
  },

  local containers = k8sUtils.generateContainers(
    containerName=$.appName,
    image=containerImage,
    ports=[
      k8sUtils.generateContainerPort(name='http', containerPort=$.port),
    ],
    resources={
      requests: { cpu: '100m', memory: '128Mi' },
      limits: { cpu: '500m', memory: '512Mi' },
    },
    volumeMounts=[
      k8sUtils.generateVolumeMount(
        name='config',
        mountPath='/etc/headplane/config.yaml',
        subPath='config.yaml',
        readOnly=true,
      ),
      k8sUtils.generateVolumeMount(
        name='secrets',
        mountPath='/etc/headplane/secrets',
        readOnly=true,
      ),
      k8sUtils.generateVolumeMount(
        name=$.appName + '-pvc',
        mountPath='/var/lib/headplane',
        subPath=$.appName,
      ),
    ],
  ) + {
    startupProbe: healthcheck + { failureThreshold: 30 },
    readinessProbe: healthcheck,
    livenessProbe: healthcheck,
  },

  apiVersion: 'apps/v1',
  kind: 'list',
  items: std.prune([
    k8sUtils.generateConfigMap(
      namespace=$.namespace,
      appName=$.appName + '-config',
      data={ 'config.yaml': headplaneConfig },
    ),
    k8sUtils.generateService(
      namespace=$.namespace,
      appName=$.appName,
      ports=[
        k8sUtils.generateServicePort(name='http', port=$.port, targetPort=$.port),
      ],
    ),
    k8sUtils.generateDeployment(
      namespace=$.namespace,
      appName=$.appName,
      containers=containers,
      replicas=1,
      annotations={ 'checksum/config': std.md5(headplaneConfig) },
      podSpec=k8sUtils.generatePodSpec(
        volumes=[
          k8sUtils.generateConfigMapVolume(name='config', configMapName=$.appName + '-config'),
          k8sUtils.generateSecretVolume(name='secrets', secretName=$.appName + '-secret', items=[
            k8sUtils.generateVolumeItem(key='cookie-secret', path='cookie-secret'),
            k8sUtils.generateVolumeItem(key='headscale-api-key', path='headscale-api-key'),
            k8sUtils.generateVolumeItem(key='oidc-client-secret', path='oidc-client-secret'),
          ]),
          {
            name: $.appName + '-pvc',
            persistentVolumeClaim: {
              claimName: k8sUtils.getPVCName(namespace=$.namespace, storageClass='service-data'),
            },
          },
        ],
      ) + { automountServiceAccountToken: false },
    ) + {
      spec+: { strategy: { type: 'Recreate' } },
    },
    k8sUtils.generateHTTPRoutes(
      namespace=$.namespace,
      appName=$.appName,
      serviceName=$.appName,
      port=$.port,
      httpsListener='https-wildcard',
      hostnameList=[host],
      rules=[
        {
          matches: [{ path: { type: 'Exact', value: '/' } }],
          filters: [{ type: 'RequestRedirect', requestRedirect: { path: { type: 'ReplaceFullPath', replaceFullPath: '/admin/' }, statusCode: 302 } }],
        },
        gatewayUtils.rule('/admin', $.appName, $.port),
      ],
    ),
  ]),
}
