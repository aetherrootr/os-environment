local k8sUtils = import 'utils/k8s-utils.libsonnet';
local authConfig = importstr 'config/auth.yml';

{
  namespace:: error 'namespace is required',
  appName:: error 'appName is required',
  port:: 9116,

  local containerImage = 'quay.io/prometheus/snmp-exporter:v0.31.0',
  local secretName = 'prometheus-' + $.appName + '-secret',

  local container = k8sUtils.generateContainers(
    containerName=$.appName,
    image=containerImage,
    ports=[
      k8sUtils.generateContainerPort(name='http', containerPort=$.port),
    ],
    resources={
      requests: {
        cpu: '10m',
        memory: '32Mi',
      },
      limits: {
        cpu: '200m',
        memory: '128Mi',
      },
    },
    args=[
      '--config.file=/etc/snmp_exporter/snmp.yml',
      '--config.file=/etc/mikrotik/auth.yml',
      '--config.expand-environment-variables',
    ],
    env=[
      k8sUtils.generateSecretEnv(name='SNMP_AUTH_PASSWORD', secretName=secretName, key='auth-password'),
      k8sUtils.generateSecretEnv(name='SNMP_PRIV_PASSWORD', secretName=secretName, key='priv-password'),
    ],
    volumeMounts=[
      k8sUtils.generateVolumeMount(name='config', mountPath='/etc/mikrotik', readOnly=true),
    ],
  ),

  apiVersion: 'v1',
  kind: 'List',
  items: std.prune([
    k8sUtils.generateConfigMap(
      namespace=$.namespace,
      appName=$.appName,
      data={
        'auth.yml': authConfig,
      },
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
      containers=container,
      podSpec=k8sUtils.generatePodSpec(
        volumes=[
          k8sUtils.generateConfigMapVolume(name='config', configMapName=$.appName),
        ],
      ) + {
        automountServiceAccountToken: false,
      },
      annotations={
        'checksum/config': std.md5(authConfig),
      },
    ),
  ]),
}
