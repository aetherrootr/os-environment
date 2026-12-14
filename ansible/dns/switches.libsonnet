local dnsUtils = import 'utils.libsonnet';

[
  dnsUtils.generateDNSRecord('mikrotik.corp.aetherrootr.com', '192.168.8.239'),
]
