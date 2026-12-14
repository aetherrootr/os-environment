local applications = import 'applications.libsonnet';
local nodes = import 'nodes.libsonnet';
local storages = import 'storages.libsonnet';
local switches = import 'switches.libsonnet';
local dnsUtils = import 'utils.libsonnet';

dnsUtils.generateDnsmasqConfig(nodes + applications + storages + switches)
