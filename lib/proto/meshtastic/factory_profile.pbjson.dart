// This is a generated file - do not edit.
//
// Generated from meshtastic/factory_profile.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports
// ignore_for_file: unused_import

import 'dart:convert' as $convert;
import 'dart:core' as $core;
import 'dart:typed_data' as $typed_data;

@$core.Deprecated('Use factoryProfileDescriptor instead')
const FactoryProfile$json = {
  '1': 'FactoryProfile',
  '2': [
    {'1': 'version', '3': 1, '4': 1, '5': 13, '10': 'version'},
    {'1': 'name', '3': 2, '4': 1, '5': 9, '10': 'name'},
    {'1': 'long_name', '3': 3, '4': 1, '5': 9, '10': 'longName'},
    {'1': 'short_name', '3': 4, '4': 1, '5': 9, '10': 'shortName'},
    {
      '1': 'config',
      '3': 5,
      '4': 1,
      '5': 11,
      '6': '.meshtastic.FactoryProfile.ConfigDefaults',
      '10': 'config'
    },
    {
      '1': 'module_config',
      '3': 6,
      '4': 1,
      '5': 11,
      '6': '.meshtastic.FactoryProfile.ModuleConfigDefaults',
      '10': 'moduleConfig'
    },
    {
      '1': 'channels',
      '3': 7,
      '4': 3,
      '5': 11,
      '6': '.meshtastic.ChannelSettings',
      '10': 'channels'
    },
    {'1': 'canned_messages', '3': 8, '4': 1, '5': 9, '10': 'cannedMessages'},
    {
      '1': 'splash',
      '3': 9,
      '4': 1,
      '5': 11,
      '6': '.meshtastic.FactoryProfile.OemSplash',
      '10': 'splash'
    },
    {
      '1': 'fixed_position',
      '3': 10,
      '4': 1,
      '5': 11,
      '6': '.meshtastic.FactoryProfile.FixedPosition',
      '10': 'fixedPosition'
    },
    {'1': 'ringtone', '3': 11, '4': 1, '5': 9, '10': 'ringtone'},
    {
      '1': 'event_mode',
      '3': 12,
      '4': 1,
      '5': 11,
      '6': '.meshtastic.FactoryProfile.EventMode',
      '10': 'eventMode'
    },
  ],
  '3': [
    FactoryProfile_ConfigDefaults$json,
    FactoryProfile_ModuleConfigDefaults$json,
    FactoryProfile_EventMode$json,
    FactoryProfile_FixedPosition$json,
    FactoryProfile_OemSplash$json
  ],
};

@$core.Deprecated('Use factoryProfileDescriptor instead')
const FactoryProfile_ConfigDefaults$json = {
  '1': 'ConfigDefaults',
  '2': [
    {
      '1': 'device',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.meshtastic.FactoryProfile.ConfigDefaults.Device',
      '10': 'device'
    },
    {
      '1': 'position',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.meshtastic.FactoryProfile.ConfigDefaults.Position',
      '10': 'position'
    },
    {
      '1': 'network',
      '3': 4,
      '4': 1,
      '5': 11,
      '6': '.meshtastic.FactoryProfile.ConfigDefaults.Network',
      '10': 'network'
    },
    {
      '1': 'lora',
      '3': 6,
      '4': 1,
      '5': 11,
      '6': '.meshtastic.FactoryProfile.ConfigDefaults.LoRa',
      '10': 'lora'
    },
    {
      '1': 'bluetooth',
      '3': 7,
      '4': 1,
      '5': 11,
      '6': '.meshtastic.FactoryProfile.ConfigDefaults.Bluetooth',
      '10': 'bluetooth'
    },
    {
      '1': 'security',
      '3': 9,
      '4': 1,
      '5': 11,
      '6': '.meshtastic.FactoryProfile.ConfigDefaults.Security',
      '10': 'security'
    },
  ],
  '3': [
    FactoryProfile_ConfigDefaults_Device$json,
    FactoryProfile_ConfigDefaults_Position$json,
    FactoryProfile_ConfigDefaults_Network$json,
    FactoryProfile_ConfigDefaults_LoRa$json,
    FactoryProfile_ConfigDefaults_Bluetooth$json,
    FactoryProfile_ConfigDefaults_Security$json
  ],
};

@$core.Deprecated('Use factoryProfileDescriptor instead')
const FactoryProfile_ConfigDefaults_Device$json = {
  '1': 'Device',
  '2': [
    {
      '1': 'role',
      '3': 1,
      '4': 1,
      '5': 14,
      '6': '.meshtastic.Config.DeviceConfig.Role',
      '9': 0,
      '10': 'role',
      '17': true
    },
    {
      '1': 'rebroadcast_mode',
      '3': 6,
      '4': 1,
      '5': 14,
      '6': '.meshtastic.Config.DeviceConfig.RebroadcastMode',
      '9': 1,
      '10': 'rebroadcastMode',
      '17': true
    },
    {
      '1': 'node_info_broadcast_secs',
      '3': 7,
      '4': 1,
      '5': 13,
      '9': 2,
      '10': 'nodeInfoBroadcastSecs',
      '17': true
    },
    {'1': 'tzdef', '3': 11, '4': 1, '5': 9, '9': 3, '10': 'tzdef', '17': true},
  ],
  '8': [
    {'1': '_role'},
    {'1': '_rebroadcast_mode'},
    {'1': '_node_info_broadcast_secs'},
    {'1': '_tzdef'},
  ],
};

@$core.Deprecated('Use factoryProfileDescriptor instead')
const FactoryProfile_ConfigDefaults_Position$json = {
  '1': 'Position',
  '2': [
    {
      '1': 'position_broadcast_secs',
      '3': 1,
      '4': 1,
      '5': 13,
      '9': 0,
      '10': 'positionBroadcastSecs',
      '17': true
    },
    {
      '1': 'position_broadcast_smart_enabled',
      '3': 2,
      '4': 1,
      '5': 8,
      '9': 1,
      '10': 'positionBroadcastSmartEnabled',
      '17': true
    },
    {
      '1': 'gps_mode',
      '3': 13,
      '4': 1,
      '5': 14,
      '6': '.meshtastic.Config.PositionConfig.GpsMode',
      '9': 2,
      '10': 'gpsMode',
      '17': true
    },
  ],
  '8': [
    {'1': '_position_broadcast_secs'},
    {'1': '_position_broadcast_smart_enabled'},
    {'1': '_gps_mode'},
  ],
};

@$core.Deprecated('Use factoryProfileDescriptor instead')
const FactoryProfile_ConfigDefaults_Network$json = {
  '1': 'Network',
  '2': [
    {
      '1': 'wifi_enabled',
      '3': 1,
      '4': 1,
      '5': 8,
      '9': 0,
      '10': 'wifiEnabled',
      '17': true
    },
    {
      '1': 'wifi_ssid',
      '3': 3,
      '4': 1,
      '5': 9,
      '9': 1,
      '10': 'wifiSsid',
      '17': true
    },
    {
      '1': 'wifi_psk',
      '3': 4,
      '4': 1,
      '5': 9,
      '8': {},
      '9': 2,
      '10': 'wifiPsk',
      '17': true
    },
  ],
  '8': [
    {'1': '_wifi_enabled'},
    {'1': '_wifi_ssid'},
    {'1': '_wifi_psk'},
  ],
};

@$core.Deprecated('Use factoryProfileDescriptor instead')
const FactoryProfile_ConfigDefaults_LoRa$json = {
  '1': 'LoRa',
  '2': [
    {
      '1': 'modem_preset',
      '3': 2,
      '4': 1,
      '5': 14,
      '6': '.meshtastic.Config.LoRaConfig.ModemPreset',
      '9': 0,
      '10': 'modemPreset',
      '17': true
    },
    {
      '1': 'region',
      '3': 7,
      '4': 1,
      '5': 14,
      '6': '.meshtastic.Config.LoRaConfig.RegionCode',
      '9': 1,
      '10': 'region',
      '17': true
    },
    {
      '1': 'hop_limit',
      '3': 8,
      '4': 1,
      '5': 13,
      '9': 2,
      '10': 'hopLimit',
      '17': true
    },
    {
      '1': 'tx_enabled',
      '3': 9,
      '4': 1,
      '5': 8,
      '9': 3,
      '10': 'txEnabled',
      '17': true
    },
    {
      '1': 'tx_power',
      '3': 10,
      '4': 1,
      '5': 5,
      '9': 4,
      '10': 'txPower',
      '17': true
    },
    {
      '1': 'channel_num',
      '3': 11,
      '4': 1,
      '5': 13,
      '9': 5,
      '10': 'channelNum',
      '17': true
    },
    {
      '1': 'ignore_mqtt',
      '3': 104,
      '4': 1,
      '5': 8,
      '9': 6,
      '10': 'ignoreMqtt',
      '17': true
    },
    {
      '1': 'config_ok_to_mqtt',
      '3': 105,
      '4': 1,
      '5': 8,
      '9': 7,
      '10': 'configOkToMqtt',
      '17': true
    },
  ],
  '8': [
    {'1': '_modem_preset'},
    {'1': '_region'},
    {'1': '_hop_limit'},
    {'1': '_tx_enabled'},
    {'1': '_tx_power'},
    {'1': '_channel_num'},
    {'1': '_ignore_mqtt'},
    {'1': '_config_ok_to_mqtt'},
  ],
};

@$core.Deprecated('Use factoryProfileDescriptor instead')
const FactoryProfile_ConfigDefaults_Bluetooth$json = {
  '1': 'Bluetooth',
  '2': [
    {
      '1': 'mode',
      '3': 2,
      '4': 1,
      '5': 14,
      '6': '.meshtastic.Config.BluetoothConfig.PairingMode',
      '9': 0,
      '10': 'mode',
      '17': true
    },
    {
      '1': 'fixed_pin',
      '3': 3,
      '4': 1,
      '5': 13,
      '8': {},
      '9': 1,
      '10': 'fixedPin',
      '17': true
    },
  ],
  '8': [
    {'1': '_mode'},
    {'1': '_fixed_pin'},
  ],
};

@$core.Deprecated('Use factoryProfileDescriptor instead')
const FactoryProfile_ConfigDefaults_Security$json = {
  '1': 'Security',
  '2': [
    {'1': 'admin_key', '3': 3, '4': 3, '5': 12, '10': 'adminKey'},
    {
      '1': 'is_managed',
      '3': 4,
      '4': 1,
      '5': 8,
      '9': 0,
      '10': 'isManaged',
      '17': true
    },
  ],
  '8': [
    {'1': '_is_managed'},
  ],
};

@$core.Deprecated('Use factoryProfileDescriptor instead')
const FactoryProfile_ModuleConfigDefaults$json = {
  '1': 'ModuleConfigDefaults',
  '2': [
    {
      '1': 'mqtt',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.meshtastic.FactoryProfile.ModuleConfigDefaults.Mqtt',
      '10': 'mqtt'
    },
  ],
  '3': [FactoryProfile_ModuleConfigDefaults_Mqtt$json],
};

@$core.Deprecated('Use factoryProfileDescriptor instead')
const FactoryProfile_ModuleConfigDefaults_Mqtt$json = {
  '1': 'Mqtt',
  '2': [
    {
      '1': 'enabled',
      '3': 1,
      '4': 1,
      '5': 8,
      '9': 0,
      '10': 'enabled',
      '17': true
    },
    {
      '1': 'address',
      '3': 2,
      '4': 1,
      '5': 9,
      '9': 1,
      '10': 'address',
      '17': true
    },
    {
      '1': 'username',
      '3': 3,
      '4': 1,
      '5': 9,
      '9': 2,
      '10': 'username',
      '17': true
    },
    {
      '1': 'password',
      '3': 4,
      '4': 1,
      '5': 9,
      '8': {},
      '9': 3,
      '10': 'password',
      '17': true
    },
    {
      '1': 'encryption_enabled',
      '3': 5,
      '4': 1,
      '5': 8,
      '9': 4,
      '10': 'encryptionEnabled',
      '17': true
    },
    {
      '1': 'tls_enabled',
      '3': 7,
      '4': 1,
      '5': 8,
      '9': 5,
      '10': 'tlsEnabled',
      '17': true
    },
    {'1': 'root', '3': 8, '4': 1, '5': 9, '9': 6, '10': 'root', '17': true},
  ],
  '8': [
    {'1': '_enabled'},
    {'1': '_address'},
    {'1': '_username'},
    {'1': '_password'},
    {'1': '_encryption_enabled'},
    {'1': '_tls_enabled'},
    {'1': '_root'},
  ],
};

@$core.Deprecated('Use factoryProfileDescriptor instead')
const FactoryProfile_EventMode$json = {
  '1': 'EventMode',
  '2': [
    {
      '1': 'hop_limit',
      '3': 1,
      '4': 1,
      '5': 13,
      '9': 0,
      '10': 'hopLimit',
      '17': true
    },
    {
      '1': 'edition',
      '3': 2,
      '4': 1,
      '5': 14,
      '6': '.meshtastic.FirmwareEdition',
      '10': 'edition'
    },
  ],
  '8': [
    {'1': '_hop_limit'},
  ],
};

@$core.Deprecated('Use factoryProfileDescriptor instead')
const FactoryProfile_FixedPosition$json = {
  '1': 'FixedPosition',
  '2': [
    {'1': 'latitude_i', '3': 1, '4': 1, '5': 15, '10': 'latitudeI'},
    {'1': 'longitude_i', '3': 2, '4': 1, '5': 15, '10': 'longitudeI'},
    {
      '1': 'altitude',
      '3': 3,
      '4': 1,
      '5': 5,
      '9': 0,
      '10': 'altitude',
      '17': true
    },
  ],
  '8': [
    {'1': '_altitude'},
  ],
};

@$core.Deprecated('Use factoryProfileDescriptor instead')
const FactoryProfile_OemSplash$json = {
  '1': 'OemSplash',
  '2': [
    {'1': 'text', '3': 1, '4': 1, '5': 9, '10': 'text'},
    {
      '1': 'font_size',
      '3': 2,
      '4': 1,
      '5': 14,
      '6': '.meshtastic.FactoryProfile.OemSplash.FontSize',
      '10': 'fontSize'
    },
    {'1': 'image_width', '3': 3, '4': 1, '5': 13, '10': 'imageWidth'},
    {'1': 'image_height', '3': 4, '4': 1, '5': 13, '10': 'imageHeight'},
    {'1': 'image_xbm', '3': 5, '4': 1, '5': 12, '10': 'imageXbm'},
  ],
  '4': [FactoryProfile_OemSplash_FontSize$json],
};

@$core.Deprecated('Use factoryProfileDescriptor instead')
const FactoryProfile_OemSplash_FontSize$json = {
  '1': 'FontSize',
  '2': [
    {'1': 'SMALL', '2': 0},
    {'1': 'MEDIUM', '2': 1},
    {'1': 'LARGE', '2': 2},
  ],
};

/// Descriptor for `FactoryProfile`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List factoryProfileDescriptor = $convert.base64Decode(
    'Cg5GYWN0b3J5UHJvZmlsZRIYCgd2ZXJzaW9uGAEgASgNUgd2ZXJzaW9uEhIKBG5hbWUYAiABKA'
    'lSBG5hbWUSGwoJbG9uZ19uYW1lGAMgASgJUghsb25nTmFtZRIdCgpzaG9ydF9uYW1lGAQgASgJ'
    'UglzaG9ydE5hbWUSQQoGY29uZmlnGAUgASgLMikubWVzaHRhc3RpYy5GYWN0b3J5UHJvZmlsZS'
    '5Db25maWdEZWZhdWx0c1IGY29uZmlnElQKDW1vZHVsZV9jb25maWcYBiABKAsyLy5tZXNodGFz'
    'dGljLkZhY3RvcnlQcm9maWxlLk1vZHVsZUNvbmZpZ0RlZmF1bHRzUgxtb2R1bGVDb25maWcSNw'
    'oIY2hhbm5lbHMYByADKAsyGy5tZXNodGFzdGljLkNoYW5uZWxTZXR0aW5nc1IIY2hhbm5lbHMS'
    'JwoPY2FubmVkX21lc3NhZ2VzGAggASgJUg5jYW5uZWRNZXNzYWdlcxI8CgZzcGxhc2gYCSABKA'
    'syJC5tZXNodGFzdGljLkZhY3RvcnlQcm9maWxlLk9lbVNwbGFzaFIGc3BsYXNoEk8KDmZpeGVk'
    'X3Bvc2l0aW9uGAogASgLMigubWVzaHRhc3RpYy5GYWN0b3J5UHJvZmlsZS5GaXhlZFBvc2l0aW'
    '9uUg1maXhlZFBvc2l0aW9uEhoKCHJpbmd0b25lGAsgASgJUghyaW5ndG9uZRJDCgpldmVudF9t'
    'b2RlGAwgASgLMiQubWVzaHRhc3RpYy5GYWN0b3J5UHJvZmlsZS5FdmVudE1vZGVSCWV2ZW50TW'
    '9kZRr3DwoOQ29uZmlnRGVmYXVsdHMSSAoGZGV2aWNlGAEgASgLMjAubWVzaHRhc3RpYy5GYWN0'
    'b3J5UHJvZmlsZS5Db25maWdEZWZhdWx0cy5EZXZpY2VSBmRldmljZRJOCghwb3NpdGlvbhgCIA'
    'EoCzIyLm1lc2h0YXN0aWMuRmFjdG9yeVByb2ZpbGUuQ29uZmlnRGVmYXVsdHMuUG9zaXRpb25S'
    'CHBvc2l0aW9uEksKB25ldHdvcmsYBCABKAsyMS5tZXNodGFzdGljLkZhY3RvcnlQcm9maWxlLk'
    'NvbmZpZ0RlZmF1bHRzLk5ldHdvcmtSB25ldHdvcmsSQgoEbG9yYRgGIAEoCzIuLm1lc2h0YXN0'
    'aWMuRmFjdG9yeVByb2ZpbGUuQ29uZmlnRGVmYXVsdHMuTG9SYVIEbG9yYRJRCglibHVldG9vdG'
    'gYByABKAsyMy5tZXNodGFzdGljLkZhY3RvcnlQcm9maWxlLkNvbmZpZ0RlZmF1bHRzLkJsdWV0'
    'b290aFIJYmx1ZXRvb3RoEk4KCHNlY3VyaXR5GAkgASgLMjIubWVzaHRhc3RpYy5GYWN0b3J5UH'
    'JvZmlsZS5Db25maWdEZWZhdWx0cy5TZWN1cml0eVIIc2VjdXJpdHkaxgIKBkRldmljZRI9CgRy'
    'b2xlGAEgASgOMiQubWVzaHRhc3RpYy5Db25maWcuRGV2aWNlQ29uZmlnLlJvbGVIAFIEcm9sZY'
    'gBARJfChByZWJyb2FkY2FzdF9tb2RlGAYgASgOMi8ubWVzaHRhc3RpYy5Db25maWcuRGV2aWNl'
    'Q29uZmlnLlJlYnJvYWRjYXN0TW9kZUgBUg9yZWJyb2FkY2FzdE1vZGWIAQESPAoYbm9kZV9pbm'
    'ZvX2Jyb2FkY2FzdF9zZWNzGAcgASgNSAJSFW5vZGVJbmZvQnJvYWRjYXN0U2Vjc4gBARIZCgV0'
    'emRlZhgLIAEoCUgDUgV0emRlZogBAUIHCgVfcm9sZUITChFfcmVicm9hZGNhc3RfbW9kZUIbCh'
    'lfbm9kZV9pbmZvX2Jyb2FkY2FzdF9zZWNzQggKBl90emRlZhquAgoIUG9zaXRpb24SOwoXcG9z'
    'aXRpb25fYnJvYWRjYXN0X3NlY3MYASABKA1IAFIVcG9zaXRpb25Ccm9hZGNhc3RTZWNziAEBEk'
    'wKIHBvc2l0aW9uX2Jyb2FkY2FzdF9zbWFydF9lbmFibGVkGAIgASgISAFSHXBvc2l0aW9uQnJv'
    'YWRjYXN0U21hcnRFbmFibGVkiAEBEkkKCGdwc19tb2RlGA0gASgOMikubWVzaHRhc3RpYy5Db2'
    '5maWcuUG9zaXRpb25Db25maWcuR3BzTW9kZUgCUgdncHNNb2RliAEBQhoKGF9wb3NpdGlvbl9i'
    'cm9hZGNhc3Rfc2Vjc0IjCiFfcG9zaXRpb25fYnJvYWRjYXN0X3NtYXJ0X2VuYWJsZWRCCwoJX2'
    'dwc19tb2RlGqcBCgdOZXR3b3JrEiYKDHdpZmlfZW5hYmxlZBgBIAEoCEgAUgt3aWZpRW5hYmxl'
    'ZIgBARIgCgl3aWZpX3NzaWQYAyABKAlIAVIId2lmaVNzaWSIAQESJgoId2lmaV9wc2sYBCABKA'
    'lCBsrzGAJoAUgCUgd3aWZpUHNriAEBQg8KDV93aWZpX2VuYWJsZWRCDAoKX3dpZmlfc3NpZEIL'
    'Cglfd2lmaV9wc2sa/gMKBExvUmESUQoMbW9kZW1fcHJlc2V0GAIgASgOMikubWVzaHRhc3RpYy'
    '5Db25maWcuTG9SYUNvbmZpZy5Nb2RlbVByZXNldEgAUgttb2RlbVByZXNldIgBARJFCgZyZWdp'
    'b24YByABKA4yKC5tZXNodGFzdGljLkNvbmZpZy5Mb1JhQ29uZmlnLlJlZ2lvbkNvZGVIAVIGcm'
    'VnaW9uiAEBEiAKCWhvcF9saW1pdBgIIAEoDUgCUghob3BMaW1pdIgBARIiCgp0eF9lbmFibGVk'
    'GAkgASgISANSCXR4RW5hYmxlZIgBARIeCgh0eF9wb3dlchgKIAEoBUgEUgd0eFBvd2VyiAEBEi'
    'QKC2NoYW5uZWxfbnVtGAsgASgNSAVSCmNoYW5uZWxOdW2IAQESJAoLaWdub3JlX21xdHQYaCAB'
    'KAhIBlIKaWdub3JlTXF0dIgBARIuChFjb25maWdfb2tfdG9fbXF0dBhpIAEoCEgHUg5jb25maW'
    'dPa1RvTXF0dIgBAUIPCg1fbW9kZW1fcHJlc2V0QgkKB19yZWdpb25CDAoKX2hvcF9saW1pdEIN'
    'CgtfdHhfZW5hYmxlZEILCglfdHhfcG93ZXJCDgoMX2NoYW5uZWxfbnVtQg4KDF9pZ25vcmVfbX'
    'F0dEIUChJfY29uZmlnX29rX3RvX21xdHQalQEKCUJsdWV0b290aBJHCgRtb2RlGAIgASgOMi4u'
    'bWVzaHRhc3RpYy5Db25maWcuQmx1ZXRvb3RoQ29uZmlnLlBhaXJpbmdNb2RlSABSBG1vZGWIAQ'
    'ESKAoJZml4ZWRfcGluGAMgASgNQgbK8xgCaAFIAVIIZml4ZWRQaW6IAQFCBwoFX21vZGVCDAoK'
    'X2ZpeGVkX3BpbhpaCghTZWN1cml0eRIbCglhZG1pbl9rZXkYAyADKAxSCGFkbWluS2V5EiIKCm'
    'lzX21hbmFnZWQYBCABKAhIAFIJaXNNYW5hZ2VkiAEBQg0KC19pc19tYW5hZ2VkGsYDChRNb2R1'
    'bGVDb25maWdEZWZhdWx0cxJICgRtcXR0GAEgASgLMjQubWVzaHRhc3RpYy5GYWN0b3J5UHJvZm'
    'lsZS5Nb2R1bGVDb25maWdEZWZhdWx0cy5NcXR0UgRtcXR0GuMCCgRNcXR0Eh0KB2VuYWJsZWQY'
    'ASABKAhIAFIHZW5hYmxlZIgBARIdCgdhZGRyZXNzGAIgASgJSAFSB2FkZHJlc3OIAQESHwoIdX'
    'Nlcm5hbWUYAyABKAlIAlIIdXNlcm5hbWWIAQESJwoIcGFzc3dvcmQYBCABKAlCBsrzGAJoAUgD'
    'UghwYXNzd29yZIgBARIyChJlbmNyeXB0aW9uX2VuYWJsZWQYBSABKAhIBFIRZW5jcnlwdGlvbk'
    'VuYWJsZWSIAQESJAoLdGxzX2VuYWJsZWQYByABKAhIBVIKdGxzRW5hYmxlZIgBARIXCgRyb290'
    'GAggASgJSAZSBHJvb3SIAQFCCgoIX2VuYWJsZWRCCgoIX2FkZHJlc3NCCwoJX3VzZXJuYW1lQg'
    'sKCV9wYXNzd29yZEIVChNfZW5jcnlwdGlvbl9lbmFibGVkQg4KDF90bHNfZW5hYmxlZEIHCgVf'
    'cm9vdBpyCglFdmVudE1vZGUSIAoJaG9wX2xpbWl0GAEgASgNSABSCGhvcExpbWl0iAEBEjUKB2'
    'VkaXRpb24YAiABKA4yGy5tZXNodGFzdGljLkZpcm13YXJlRWRpdGlvblIHZWRpdGlvbkIMCgpf'
    'aG9wX2xpbWl0Gn0KDUZpeGVkUG9zaXRpb24SHQoKbGF0aXR1ZGVfaRgBIAEoD1IJbGF0aXR1ZG'
    'VJEh8KC2xvbmdpdHVkZV9pGAIgASgPUgpsb25naXR1ZGVJEh8KCGFsdGl0dWRlGAMgASgFSABS'
    'CGFsdGl0dWRliAEBQgsKCV9hbHRpdHVkZRr6AQoJT2VtU3BsYXNoEhIKBHRleHQYASABKAlSBH'
    'RleHQSSgoJZm9udF9zaXplGAIgASgOMi0ubWVzaHRhc3RpYy5GYWN0b3J5UHJvZmlsZS5PZW1T'
    'cGxhc2guRm9udFNpemVSCGZvbnRTaXplEh8KC2ltYWdlX3dpZHRoGAMgASgNUgppbWFnZVdpZH'
    'RoEiEKDGltYWdlX2hlaWdodBgEIAEoDVILaW1hZ2VIZWlnaHQSGwoJaW1hZ2VfeGJtGAUgASgM'
    'UghpbWFnZVhibSIsCghGb250U2l6ZRIJCgVTTUFMTBAAEgoKBk1FRElVTRABEgkKBUxBUkdFEA'
    'I=');
