// This is a generated file - do not edit.
//
// Generated from meshtastic/module_config.proto.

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

@$core.Deprecated('Use remoteHardwarePinTypeDescriptor instead')
const RemoteHardwarePinType$json = {
  '1': 'RemoteHardwarePinType',
  '2': [
    {'1': 'UNKNOWN', '2': 0},
    {'1': 'DIGITAL_READ', '2': 1},
    {'1': 'DIGITAL_WRITE', '2': 2},
  ],
};

/// Descriptor for `RemoteHardwarePinType`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List remoteHardwarePinTypeDescriptor = $convert.base64Decode(
    'ChVSZW1vdGVIYXJkd2FyZVBpblR5cGUSCwoHVU5LTk9XThAAEhAKDERJR0lUQUxfUkVBRBABEh'
    'EKDURJR0lUQUxfV1JJVEUQAg==');

@$core.Deprecated('Use moduleConfigDescriptor instead')
const ModuleConfig$json = {
  '1': 'ModuleConfig',
  '2': [
    {
      '1': 'mqtt',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.meshtastic.ModuleConfig.MQTTConfig',
      '9': 0,
      '10': 'mqtt'
    },
    {
      '1': 'serial',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.meshtastic.ModuleConfig.SerialConfig',
      '9': 0,
      '10': 'serial'
    },
    {
      '1': 'external_notification',
      '3': 3,
      '4': 1,
      '5': 11,
      '6': '.meshtastic.ModuleConfig.ExternalNotificationConfig',
      '9': 0,
      '10': 'externalNotification'
    },
    {
      '1': 'store_forward',
      '3': 4,
      '4': 1,
      '5': 11,
      '6': '.meshtastic.ModuleConfig.StoreForwardConfig',
      '9': 0,
      '10': 'storeForward'
    },
    {
      '1': 'range_test',
      '3': 5,
      '4': 1,
      '5': 11,
      '6': '.meshtastic.ModuleConfig.RangeTestConfig',
      '8': {'3': true},
      '9': 0,
      '10': 'rangeTest',
    },
    {
      '1': 'telemetry',
      '3': 6,
      '4': 1,
      '5': 11,
      '6': '.meshtastic.ModuleConfig.TelemetryConfig',
      '9': 0,
      '10': 'telemetry'
    },
    {
      '1': 'canned_message',
      '3': 7,
      '4': 1,
      '5': 11,
      '6': '.meshtastic.ModuleConfig.CannedMessageConfig',
      '9': 0,
      '10': 'cannedMessage'
    },
    {
      '1': 'audio',
      '3': 8,
      '4': 1,
      '5': 11,
      '6': '.meshtastic.ModuleConfig.AudioConfig',
      '9': 0,
      '10': 'audio'
    },
    {
      '1': 'remote_hardware',
      '3': 9,
      '4': 1,
      '5': 11,
      '6': '.meshtastic.ModuleConfig.RemoteHardwareConfig',
      '9': 0,
      '10': 'remoteHardware'
    },
    {
      '1': 'neighbor_info',
      '3': 10,
      '4': 1,
      '5': 11,
      '6': '.meshtastic.ModuleConfig.NeighborInfoConfig',
      '9': 0,
      '10': 'neighborInfo'
    },
    {
      '1': 'ambient_lighting',
      '3': 11,
      '4': 1,
      '5': 11,
      '6': '.meshtastic.ModuleConfig.AmbientLightingConfig',
      '9': 0,
      '10': 'ambientLighting'
    },
    {
      '1': 'detection_sensor',
      '3': 12,
      '4': 1,
      '5': 11,
      '6': '.meshtastic.ModuleConfig.DetectionSensorConfig',
      '9': 0,
      '10': 'detectionSensor'
    },
    {
      '1': 'paxcounter',
      '3': 13,
      '4': 1,
      '5': 11,
      '6': '.meshtastic.ModuleConfig.PaxcounterConfig',
      '9': 0,
      '10': 'paxcounter'
    },
    {
      '1': 'statusmessage',
      '3': 14,
      '4': 1,
      '5': 11,
      '6': '.meshtastic.ModuleConfig.StatusMessageConfig',
      '8': {},
      '9': 0,
      '10': 'statusmessage'
    },
    {
      '1': 'traffic_management',
      '3': 15,
      '4': 1,
      '5': 11,
      '6': '.meshtastic.ModuleConfig.TrafficManagementConfig',
      '8': {},
      '9': 0,
      '10': 'trafficManagement'
    },
    {
      '1': 'tak',
      '3': 16,
      '4': 1,
      '5': 11,
      '6': '.meshtastic.ModuleConfig.TAKConfig',
      '8': {},
      '9': 0,
      '10': 'tak'
    },
    {
      '1': 'mesh_beacon',
      '3': 17,
      '4': 1,
      '5': 11,
      '6': '.meshtastic.ModuleConfig.MeshBeaconConfig',
      '8': {},
      '9': 0,
      '10': 'meshBeacon'
    },
  ],
  '3': [
    ModuleConfig_MQTTConfig$json,
    ModuleConfig_MapReportSettings$json,
    ModuleConfig_RemoteHardwareConfig$json,
    ModuleConfig_NeighborInfoConfig$json,
    ModuleConfig_DetectionSensorConfig$json,
    ModuleConfig_AudioConfig$json,
    ModuleConfig_PaxcounterConfig$json,
    ModuleConfig_TrafficManagementConfig$json,
    ModuleConfig_SerialConfig$json,
    ModuleConfig_ExternalNotificationConfig$json,
    ModuleConfig_StoreForwardConfig$json,
    ModuleConfig_RangeTestConfig$json,
    ModuleConfig_TelemetryConfig$json,
    ModuleConfig_CannedMessageConfig$json,
    ModuleConfig_AmbientLightingConfig$json,
    ModuleConfig_StatusMessageConfig$json,
    ModuleConfig_MeshBeaconConfig$json,
    ModuleConfig_TAKConfig$json
  ],
  '8': [
    {'1': 'payload_variant'},
  ],
};

@$core.Deprecated('Use moduleConfigDescriptor instead')
const ModuleConfig_MQTTConfig$json = {
  '1': 'MQTTConfig',
  '2': [
    {'1': 'enabled', '3': 1, '4': 1, '5': 8, '8': {}, '10': 'enabled'},
    {'1': 'address', '3': 2, '4': 1, '5': 9, '8': {}, '10': 'address'},
    {'1': 'username', '3': 3, '4': 1, '5': 9, '8': {}, '10': 'username'},
    {'1': 'password', '3': 4, '4': 1, '5': 9, '8': {}, '10': 'password'},
    {
      '1': 'encryption_enabled',
      '3': 5,
      '4': 1,
      '5': 8,
      '8': {},
      '10': 'encryptionEnabled'
    },
    {
      '1': 'json_enabled',
      '3': 6,
      '4': 1,
      '5': 8,
      '8': {'3': true},
      '10': 'jsonEnabled',
    },
    {'1': 'tls_enabled', '3': 7, '4': 1, '5': 8, '8': {}, '10': 'tlsEnabled'},
    {'1': 'root', '3': 8, '4': 1, '5': 9, '8': {}, '10': 'root'},
    {
      '1': 'proxy_to_client_enabled',
      '3': 9,
      '4': 1,
      '5': 8,
      '8': {},
      '10': 'proxyToClientEnabled'
    },
    {
      '1': 'map_reporting_enabled',
      '3': 10,
      '4': 1,
      '5': 8,
      '8': {},
      '10': 'mapReportingEnabled'
    },
    {
      '1': 'map_report_settings',
      '3': 11,
      '4': 1,
      '5': 11,
      '6': '.meshtastic.ModuleConfig.MapReportSettings',
      '10': 'mapReportSettings'
    },
  ],
};

@$core.Deprecated('Use moduleConfigDescriptor instead')
const ModuleConfig_MapReportSettings$json = {
  '1': 'MapReportSettings',
  '2': [
    {
      '1': 'publish_interval_secs',
      '3': 1,
      '4': 1,
      '5': 13,
      '8': {},
      '10': 'publishIntervalSecs'
    },
    {
      '1': 'position_precision',
      '3': 2,
      '4': 1,
      '5': 13,
      '10': 'positionPrecision'
    },
    {
      '1': 'should_report_location',
      '3': 3,
      '4': 1,
      '5': 8,
      '8': {},
      '10': 'shouldReportLocation'
    },
  ],
};

@$core.Deprecated('Use moduleConfigDescriptor instead')
const ModuleConfig_RemoteHardwareConfig$json = {
  '1': 'RemoteHardwareConfig',
  '2': [
    {'1': 'enabled', '3': 1, '4': 1, '5': 8, '10': 'enabled'},
    {
      '1': 'allow_undefined_pin_access',
      '3': 2,
      '4': 1,
      '5': 8,
      '10': 'allowUndefinedPinAccess'
    },
    {
      '1': 'available_pins',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.meshtastic.RemoteHardwarePin',
      '10': 'availablePins'
    },
  ],
};

@$core.Deprecated('Use moduleConfigDescriptor instead')
const ModuleConfig_NeighborInfoConfig$json = {
  '1': 'NeighborInfoConfig',
  '2': [
    {'1': 'enabled', '3': 1, '4': 1, '5': 8, '8': {}, '10': 'enabled'},
    {
      '1': 'update_interval',
      '3': 2,
      '4': 1,
      '5': 13,
      '8': {},
      '10': 'updateInterval'
    },
    {
      '1': 'transmit_over_lora',
      '3': 3,
      '4': 1,
      '5': 8,
      '8': {},
      '10': 'transmitOverLora'
    },
  ],
};

@$core.Deprecated('Use moduleConfigDescriptor instead')
const ModuleConfig_DetectionSensorConfig$json = {
  '1': 'DetectionSensorConfig',
  '2': [
    {'1': 'enabled', '3': 1, '4': 1, '5': 8, '8': {}, '10': 'enabled'},
    {
      '1': 'minimum_broadcast_secs',
      '3': 2,
      '4': 1,
      '5': 13,
      '8': {},
      '10': 'minimumBroadcastSecs'
    },
    {
      '1': 'state_broadcast_secs',
      '3': 3,
      '4': 1,
      '5': 13,
      '8': {},
      '10': 'stateBroadcastSecs'
    },
    {'1': 'send_bell', '3': 4, '4': 1, '5': 8, '8': {}, '10': 'sendBell'},
    {'1': 'name', '3': 5, '4': 1, '5': 9, '8': {}, '10': 'name'},
    {'1': 'monitor_pin', '3': 6, '4': 1, '5': 13, '8': {}, '10': 'monitorPin'},
    {
      '1': 'detection_trigger_type',
      '3': 7,
      '4': 1,
      '5': 14,
      '6': '.meshtastic.ModuleConfig.DetectionSensorConfig.TriggerType',
      '8': {},
      '10': 'detectionTriggerType'
    },
    {'1': 'use_pullup', '3': 8, '4': 1, '5': 8, '8': {}, '10': 'usePullup'},
  ],
  '4': [ModuleConfig_DetectionSensorConfig_TriggerType$json],
};

@$core.Deprecated('Use moduleConfigDescriptor instead')
const ModuleConfig_DetectionSensorConfig_TriggerType$json = {
  '1': 'TriggerType',
  '2': [
    {'1': 'LOGIC_LOW', '2': 0, '3': {}},
    {'1': 'LOGIC_HIGH', '2': 1, '3': {}},
    {'1': 'FALLING_EDGE', '2': 2, '3': {}},
    {'1': 'RISING_EDGE', '2': 3, '3': {}},
    {'1': 'EITHER_EDGE_ACTIVE_LOW', '2': 4, '3': {}},
    {'1': 'EITHER_EDGE_ACTIVE_HIGH', '2': 5, '3': {}},
  ],
};

@$core.Deprecated('Use moduleConfigDescriptor instead')
const ModuleConfig_AudioConfig$json = {
  '1': 'AudioConfig',
  '2': [
    {
      '1': 'codec2_enabled',
      '3': 1,
      '4': 1,
      '5': 8,
      '8': {},
      '10': 'codec2Enabled'
    },
    {'1': 'ptt_pin', '3': 2, '4': 1, '5': 13, '8': {}, '10': 'pttPin'},
    {
      '1': 'bitrate',
      '3': 3,
      '4': 1,
      '5': 14,
      '6': '.meshtastic.ModuleConfig.AudioConfig.Audio_Baud',
      '8': {},
      '10': 'bitrate'
    },
    {'1': 'i2s_ws', '3': 4, '4': 1, '5': 13, '8': {}, '10': 'i2sWs'},
    {'1': 'i2s_sd', '3': 5, '4': 1, '5': 13, '8': {}, '10': 'i2sSd'},
    {'1': 'i2s_din', '3': 6, '4': 1, '5': 13, '8': {}, '10': 'i2sDin'},
    {'1': 'i2s_sck', '3': 7, '4': 1, '5': 13, '8': {}, '10': 'i2sSck'},
  ],
  '4': [ModuleConfig_AudioConfig_Audio_Baud$json],
};

@$core.Deprecated('Use moduleConfigDescriptor instead')
const ModuleConfig_AudioConfig_Audio_Baud$json = {
  '1': 'Audio_Baud',
  '2': [
    {'1': 'CODEC2_DEFAULT', '2': 0, '3': {}},
    {'1': 'CODEC2_3200', '2': 1, '3': {}},
    {'1': 'CODEC2_2400', '2': 2, '3': {}},
    {'1': 'CODEC2_1600', '2': 3, '3': {}},
    {'1': 'CODEC2_1400', '2': 4, '3': {}},
    {'1': 'CODEC2_1300', '2': 5, '3': {}},
    {'1': 'CODEC2_1200', '2': 6, '3': {}},
    {
      '1': 'CODEC2_700',
      '2': 7,
      '3': {'1': true},
    },
    {
      '1': 'CODEC2_700B',
      '2': 8,
      '3': {'1': true},
    },
    {'1': 'CODEC2_700C', '2': 9, '3': {}},
    {'1': 'CODEC2_450', '2': 10, '3': {}},
  ],
};

@$core.Deprecated('Use moduleConfigDescriptor instead')
const ModuleConfig_PaxcounterConfig$json = {
  '1': 'PaxcounterConfig',
  '2': [
    {'1': 'enabled', '3': 1, '4': 1, '5': 8, '8': {}, '10': 'enabled'},
    {
      '1': 'paxcounter_update_interval',
      '3': 2,
      '4': 1,
      '5': 13,
      '8': {},
      '10': 'paxcounterUpdateInterval'
    },
    {
      '1': 'wifi_threshold',
      '3': 3,
      '4': 1,
      '5': 5,
      '8': {},
      '10': 'wifiThreshold'
    },
    {
      '1': 'ble_threshold',
      '3': 4,
      '4': 1,
      '5': 5,
      '8': {},
      '10': 'bleThreshold'
    },
  ],
};

@$core.Deprecated('Use moduleConfigDescriptor instead')
const ModuleConfig_TrafficManagementConfig$json = {
  '1': 'TrafficManagementConfig',
  '2': [
    {
      '1': 'position_min_interval_secs',
      '3': 4,
      '4': 1,
      '5': 13,
      '8': {},
      '10': 'positionMinIntervalSecs'
    },
    {
      '1': 'nodeinfo_direct_response_max_hops',
      '3': 6,
      '4': 1,
      '5': 13,
      '8': {},
      '10': 'nodeinfoDirectResponseMaxHops'
    },
    {
      '1': 'rate_limit_window_secs',
      '3': 8,
      '4': 1,
      '5': 13,
      '8': {},
      '10': 'rateLimitWindowSecs'
    },
    {
      '1': 'rate_limit_max_packets',
      '3': 9,
      '4': 1,
      '5': 13,
      '8': {},
      '10': 'rateLimitMaxPackets'
    },
    {
      '1': 'unknown_packet_threshold',
      '3': 11,
      '4': 1,
      '5': 13,
      '8': {},
      '10': 'unknownPacketThreshold'
    },
  ],
  '9': [
    {'1': 1, '2': 2},
    {'1': 2, '2': 3},
    {'1': 3, '2': 4},
    {'1': 5, '2': 6},
    {'1': 7, '2': 8},
    {'1': 10, '2': 11},
    {'1': 12, '2': 13},
    {'1': 13, '2': 14},
    {'1': 14, '2': 15},
  ],
  '10': [
    'enabled',
    'position_dedup_enabled',
    'position_precision_bits',
    'nodeinfo_direct_response',
    'rate_limit_enabled',
    'drop_unknown_enabled',
    'exhaust_hop_telemetry',
    'exhaust_hop_position',
    'router_preserve_hops'
  ],
};

@$core.Deprecated('Use moduleConfigDescriptor instead')
const ModuleConfig_SerialConfig$json = {
  '1': 'SerialConfig',
  '2': [
    {'1': 'enabled', '3': 1, '4': 1, '5': 8, '8': {}, '10': 'enabled'},
    {'1': 'echo', '3': 2, '4': 1, '5': 8, '8': {}, '10': 'echo'},
    {'1': 'rxd', '3': 3, '4': 1, '5': 13, '8': {}, '10': 'rxd'},
    {'1': 'txd', '3': 4, '4': 1, '5': 13, '8': {}, '10': 'txd'},
    {
      '1': 'baud',
      '3': 5,
      '4': 1,
      '5': 14,
      '6': '.meshtastic.ModuleConfig.SerialConfig.Serial_Baud',
      '8': {},
      '10': 'baud'
    },
    {'1': 'timeout', '3': 6, '4': 1, '5': 13, '8': {}, '10': 'timeout'},
    {
      '1': 'mode',
      '3': 7,
      '4': 1,
      '5': 14,
      '6': '.meshtastic.ModuleConfig.SerialConfig.Serial_Mode',
      '8': {},
      '10': 'mode'
    },
    {
      '1': 'override_console_serial_port',
      '3': 8,
      '4': 1,
      '5': 8,
      '8': {},
      '10': 'overrideConsoleSerialPort'
    },
  ],
  '4': [
    ModuleConfig_SerialConfig_Serial_Baud$json,
    ModuleConfig_SerialConfig_Serial_Mode$json
  ],
};

@$core.Deprecated('Use moduleConfigDescriptor instead')
const ModuleConfig_SerialConfig_Serial_Baud$json = {
  '1': 'Serial_Baud',
  '2': [
    {'1': 'BAUD_DEFAULT', '2': 0, '3': {}},
    {'1': 'BAUD_110', '2': 1, '3': {}},
    {'1': 'BAUD_300', '2': 2, '3': {}},
    {'1': 'BAUD_600', '2': 3, '3': {}},
    {'1': 'BAUD_1200', '2': 4, '3': {}},
    {'1': 'BAUD_2400', '2': 5, '3': {}},
    {'1': 'BAUD_4800', '2': 6, '3': {}},
    {'1': 'BAUD_9600', '2': 7, '3': {}},
    {'1': 'BAUD_19200', '2': 8, '3': {}},
    {'1': 'BAUD_38400', '2': 9, '3': {}},
    {'1': 'BAUD_57600', '2': 10, '3': {}},
    {'1': 'BAUD_115200', '2': 11, '3': {}},
    {'1': 'BAUD_230400', '2': 12, '3': {}},
    {'1': 'BAUD_460800', '2': 13, '3': {}},
    {'1': 'BAUD_576000', '2': 14, '3': {}},
    {'1': 'BAUD_921600', '2': 15, '3': {}},
  ],
};

@$core.Deprecated('Use moduleConfigDescriptor instead')
const ModuleConfig_SerialConfig_Serial_Mode$json = {
  '1': 'Serial_Mode',
  '2': [
    {'1': 'DEFAULT', '2': 0, '3': {}},
    {'1': 'SIMPLE', '2': 1, '3': {}},
    {'1': 'PROTO', '2': 2, '3': {}},
    {'1': 'TEXTMSG', '2': 3, '3': {}},
    {'1': 'NMEA', '2': 4, '3': {}},
    {'1': 'CALTOPO', '2': 5, '3': {}},
    {'1': 'WS85', '2': 6},
    {
      '1': 'VE_DIRECT',
      '2': 7,
      '3': {'1': true},
    },
    {'1': 'MS_CONFIG', '2': 8},
    {
      '1': 'LOG',
      '2': 9,
      '3': {'1': true},
    },
    {
      '1': 'LOGTEXT',
      '2': 10,
      '3': {'1': true},
    },
    {'1': 'MODBUS', '2': 11},
  ],
};

@$core.Deprecated('Use moduleConfigDescriptor instead')
const ModuleConfig_ExternalNotificationConfig$json = {
  '1': 'ExternalNotificationConfig',
  '2': [
    {'1': 'enabled', '3': 1, '4': 1, '5': 8, '8': {}, '10': 'enabled'},
    {'1': 'output_ms', '3': 2, '4': 1, '5': 13, '8': {}, '10': 'outputMs'},
    {'1': 'output', '3': 3, '4': 1, '5': 13, '8': {}, '10': 'output'},
    {
      '1': 'output_vibra',
      '3': 8,
      '4': 1,
      '5': 13,
      '8': {},
      '10': 'outputVibra'
    },
    {
      '1': 'output_buzzer',
      '3': 9,
      '4': 1,
      '5': 13,
      '8': {},
      '10': 'outputBuzzer'
    },
    {'1': 'active', '3': 4, '4': 1, '5': 8, '8': {}, '10': 'active'},
    {
      '1': 'alert_message',
      '3': 5,
      '4': 1,
      '5': 8,
      '8': {},
      '10': 'alertMessage'
    },
    {
      '1': 'alert_message_vibra',
      '3': 10,
      '4': 1,
      '5': 8,
      '8': {},
      '10': 'alertMessageVibra'
    },
    {
      '1': 'alert_message_buzzer',
      '3': 11,
      '4': 1,
      '5': 8,
      '8': {},
      '10': 'alertMessageBuzzer'
    },
    {'1': 'alert_bell', '3': 6, '4': 1, '5': 8, '8': {}, '10': 'alertBell'},
    {
      '1': 'alert_bell_vibra',
      '3': 12,
      '4': 1,
      '5': 8,
      '8': {},
      '10': 'alertBellVibra'
    },
    {
      '1': 'alert_bell_buzzer',
      '3': 13,
      '4': 1,
      '5': 8,
      '8': {},
      '10': 'alertBellBuzzer'
    },
    {'1': 'use_pwm', '3': 7, '4': 1, '5': 8, '8': {}, '10': 'usePwm'},
    {'1': 'nag_timeout', '3': 14, '4': 1, '5': 13, '8': {}, '10': 'nagTimeout'},
    {
      '1': 'use_i2s_as_buzzer',
      '3': 15,
      '4': 1,
      '5': 8,
      '8': {},
      '10': 'useI2sAsBuzzer'
    },
  ],
};

@$core.Deprecated('Use moduleConfigDescriptor instead')
const ModuleConfig_StoreForwardConfig$json = {
  '1': 'StoreForwardConfig',
  '2': [
    {'1': 'enabled', '3': 1, '4': 1, '5': 8, '8': {}, '10': 'enabled'},
    {'1': 'heartbeat', '3': 2, '4': 1, '5': 8, '8': {}, '10': 'heartbeat'},
    {'1': 'records', '3': 3, '4': 1, '5': 13, '8': {}, '10': 'records'},
    {
      '1': 'history_return_max',
      '3': 4,
      '4': 1,
      '5': 13,
      '8': {},
      '10': 'historyReturnMax'
    },
    {
      '1': 'history_return_window',
      '3': 5,
      '4': 1,
      '5': 13,
      '8': {},
      '10': 'historyReturnWindow'
    },
    {'1': 'is_server', '3': 6, '4': 1, '5': 8, '8': {}, '10': 'isServer'},
  ],
};

@$core.Deprecated('Use moduleConfigDescriptor instead')
const ModuleConfig_RangeTestConfig$json = {
  '1': 'RangeTestConfig',
  '2': [
    {'1': 'enabled', '3': 1, '4': 1, '5': 8, '8': {}, '10': 'enabled'},
    {'1': 'sender', '3': 2, '4': 1, '5': 13, '8': {}, '10': 'sender'},
    {'1': 'save', '3': 3, '4': 1, '5': 8, '8': {}, '10': 'save'},
    {
      '1': 'clear_on_reboot',
      '3': 4,
      '4': 1,
      '5': 8,
      '8': {},
      '10': 'clearOnReboot'
    },
  ],
  '7': {'3': true},
};

@$core.Deprecated('Use moduleConfigDescriptor instead')
const ModuleConfig_TelemetryConfig$json = {
  '1': 'TelemetryConfig',
  '2': [
    {
      '1': 'device_update_interval',
      '3': 1,
      '4': 1,
      '5': 13,
      '8': {},
      '10': 'deviceUpdateInterval'
    },
    {
      '1': 'environment_update_interval',
      '3': 2,
      '4': 1,
      '5': 13,
      '8': {},
      '10': 'environmentUpdateInterval'
    },
    {
      '1': 'environment_measurement_enabled',
      '3': 3,
      '4': 1,
      '5': 8,
      '8': {},
      '10': 'environmentMeasurementEnabled'
    },
    {
      '1': 'environment_screen_enabled',
      '3': 4,
      '4': 1,
      '5': 8,
      '8': {},
      '10': 'environmentScreenEnabled'
    },
    {
      '1': 'environment_display_fahrenheit',
      '3': 5,
      '4': 1,
      '5': 8,
      '8': {},
      '10': 'environmentDisplayFahrenheit'
    },
    {
      '1': 'air_quality_enabled',
      '3': 6,
      '4': 1,
      '5': 8,
      '8': {},
      '10': 'airQualityEnabled'
    },
    {
      '1': 'air_quality_interval',
      '3': 7,
      '4': 1,
      '5': 13,
      '8': {},
      '10': 'airQualityInterval'
    },
    {
      '1': 'power_measurement_enabled',
      '3': 8,
      '4': 1,
      '5': 8,
      '8': {},
      '10': 'powerMeasurementEnabled'
    },
    {
      '1': 'power_update_interval',
      '3': 9,
      '4': 1,
      '5': 13,
      '8': {},
      '10': 'powerUpdateInterval'
    },
    {
      '1': 'power_screen_enabled',
      '3': 10,
      '4': 1,
      '5': 8,
      '8': {},
      '10': 'powerScreenEnabled'
    },
    {
      '1': 'health_measurement_enabled',
      '3': 11,
      '4': 1,
      '5': 8,
      '10': 'healthMeasurementEnabled'
    },
    {
      '1': 'health_update_interval',
      '3': 12,
      '4': 1,
      '5': 13,
      '10': 'healthUpdateInterval'
    },
    {
      '1': 'health_screen_enabled',
      '3': 13,
      '4': 1,
      '5': 8,
      '10': 'healthScreenEnabled'
    },
    {
      '1': 'device_telemetry_enabled',
      '3': 14,
      '4': 1,
      '5': 8,
      '8': {},
      '10': 'deviceTelemetryEnabled'
    },
    {
      '1': 'air_quality_screen_enabled',
      '3': 15,
      '4': 1,
      '5': 8,
      '8': {},
      '10': 'airQualityScreenEnabled'
    },
  ],
};

@$core.Deprecated('Use moduleConfigDescriptor instead')
const ModuleConfig_CannedMessageConfig$json = {
  '1': 'CannedMessageConfig',
  '2': [
    {
      '1': 'rotary1_enabled',
      '3': 1,
      '4': 1,
      '5': 8,
      '8': {},
      '10': 'rotary1Enabled'
    },
    {
      '1': 'inputbroker_pin_a',
      '3': 2,
      '4': 1,
      '5': 13,
      '8': {},
      '10': 'inputbrokerPinA'
    },
    {
      '1': 'inputbroker_pin_b',
      '3': 3,
      '4': 1,
      '5': 13,
      '8': {},
      '10': 'inputbrokerPinB'
    },
    {
      '1': 'inputbroker_pin_press',
      '3': 4,
      '4': 1,
      '5': 13,
      '8': {},
      '10': 'inputbrokerPinPress'
    },
    {
      '1': 'inputbroker_event_cw',
      '3': 5,
      '4': 1,
      '5': 14,
      '6': '.meshtastic.ModuleConfig.CannedMessageConfig.InputEventChar',
      '8': {},
      '10': 'inputbrokerEventCw'
    },
    {
      '1': 'inputbroker_event_ccw',
      '3': 6,
      '4': 1,
      '5': 14,
      '6': '.meshtastic.ModuleConfig.CannedMessageConfig.InputEventChar',
      '8': {},
      '10': 'inputbrokerEventCcw'
    },
    {
      '1': 'inputbroker_event_press',
      '3': 7,
      '4': 1,
      '5': 14,
      '6': '.meshtastic.ModuleConfig.CannedMessageConfig.InputEventChar',
      '8': {},
      '10': 'inputbrokerEventPress'
    },
    {
      '1': 'updown1_enabled',
      '3': 8,
      '4': 1,
      '5': 8,
      '8': {},
      '10': 'updown1Enabled'
    },
    {
      '1': 'enabled',
      '3': 9,
      '4': 1,
      '5': 8,
      '8': {'3': true},
      '10': 'enabled',
    },
    {
      '1': 'allow_input_source',
      '3': 10,
      '4': 1,
      '5': 9,
      '8': {'3': true},
      '10': 'allowInputSource',
    },
    {'1': 'send_bell', '3': 11, '4': 1, '5': 8, '8': {}, '10': 'sendBell'},
  ],
  '4': [ModuleConfig_CannedMessageConfig_InputEventChar$json],
};

@$core.Deprecated('Use moduleConfigDescriptor instead')
const ModuleConfig_CannedMessageConfig_InputEventChar$json = {
  '1': 'InputEventChar',
  '2': [
    {'1': 'NONE', '2': 0, '3': {}},
    {'1': 'UP', '2': 17, '3': {}},
    {'1': 'DOWN', '2': 18, '3': {}},
    {'1': 'LEFT', '2': 19, '3': {}},
    {'1': 'RIGHT', '2': 20, '3': {}},
    {'1': 'SELECT', '2': 10, '3': {}},
    {'1': 'BACK', '2': 27, '3': {}},
    {'1': 'CANCEL', '2': 24, '3': {}},
  ],
};

@$core.Deprecated('Use moduleConfigDescriptor instead')
const ModuleConfig_AmbientLightingConfig$json = {
  '1': 'AmbientLightingConfig',
  '2': [
    {'1': 'led_state', '3': 1, '4': 1, '5': 8, '8': {}, '10': 'ledState'},
    {'1': 'current', '3': 2, '4': 1, '5': 13, '8': {}, '10': 'current'},
    {'1': 'red', '3': 3, '4': 1, '5': 13, '8': {}, '10': 'red'},
    {'1': 'green', '3': 4, '4': 1, '5': 13, '8': {}, '10': 'green'},
    {'1': 'blue', '3': 5, '4': 1, '5': 13, '8': {}, '10': 'blue'},
  ],
};

@$core.Deprecated('Use moduleConfigDescriptor instead')
const ModuleConfig_StatusMessageConfig$json = {
  '1': 'StatusMessageConfig',
  '2': [
    {'1': 'node_status', '3': 1, '4': 1, '5': 9, '10': 'nodeStatus'},
  ],
};

@$core.Deprecated('Use moduleConfigDescriptor instead')
const ModuleConfig_MeshBeaconConfig$json = {
  '1': 'MeshBeaconConfig',
  '2': [
    {'1': 'flags', '3': 1, '4': 1, '5': 13, '10': 'flags'},
    {
      '1': 'broadcast_offer_frequency_slot',
      '3': 2,
      '4': 1,
      '5': 13,
      '9': 0,
      '10': 'broadcastOfferFrequencySlot',
      '17': true
    },
    {
      '1': 'broadcast_message',
      '3': 4,
      '4': 1,
      '5': 9,
      '8': {},
      '10': 'broadcastMessage'
    },
    {
      '1': 'broadcast_offer_channel',
      '3': 5,
      '4': 1,
      '5': 11,
      '6': '.meshtastic.ChannelSettings',
      '10': 'broadcastOfferChannel'
    },
    {
      '1': 'broadcast_offer_region',
      '3': 6,
      '4': 1,
      '5': 14,
      '6': '.meshtastic.Config.LoRaConfig.RegionCode',
      '10': 'broadcastOfferRegion'
    },
    {
      '1': 'broadcast_offer_preset',
      '3': 7,
      '4': 1,
      '5': 14,
      '6': '.meshtastic.Config.LoRaConfig.ModemPreset',
      '9': 1,
      '10': 'broadcastOfferPreset',
      '17': true
    },
    {
      '1': 'broadcast_interval_secs',
      '3': 11,
      '4': 1,
      '5': 13,
      '8': {},
      '10': 'broadcastIntervalSecs'
    },
    {
      '1': 'broadcast_targets',
      '3': 13,
      '4': 3,
      '5': 11,
      '6': '.meshtastic.ModuleConfig.MeshBeaconConfig.BroadcastTarget',
      '10': 'broadcastTargets'
    },
  ],
  '3': [ModuleConfig_MeshBeaconConfig_BroadcastTarget$json],
  '4': [ModuleConfig_MeshBeaconConfig_Flags$json],
  '8': [
    {'1': '_broadcast_offer_frequency_slot'},
    {'1': '_broadcast_offer_preset'},
  ],
  '9': [
    {'1': 3, '2': 4},
    {'1': 8, '2': 9},
    {'1': 9, '2': 10},
    {'1': 10, '2': 11},
  ],
  '10': [
    'broadcast_send_as_node',
    'broadcast_on_channel',
    'broadcast_on_region',
    'broadcast_on_preset'
  ],
};

@$core.Deprecated('Use moduleConfigDescriptor instead')
const ModuleConfig_MeshBeaconConfig_BroadcastTarget$json = {
  '1': 'BroadcastTarget',
  '2': [
    {
      '1': 'preset',
      '3': 1,
      '4': 1,
      '5': 14,
      '6': '.meshtastic.Config.LoRaConfig.ModemPreset',
      '9': 0,
      '10': 'preset',
      '17': true
    },
    {
      '1': 'region',
      '3': 2,
      '4': 1,
      '5': 14,
      '6': '.meshtastic.Config.LoRaConfig.RegionCode',
      '10': 'region'
    },
    {
      '1': 'channel_index',
      '3': 4,
      '4': 1,
      '5': 13,
      '9': 1,
      '10': 'channelIndex',
      '17': true
    },
    {
      '1': 'frequency_slot',
      '3': 5,
      '4': 1,
      '5': 13,
      '9': 2,
      '10': 'frequencySlot',
      '17': true
    },
  ],
  '8': [
    {'1': '_preset'},
    {'1': '_channel_index'},
    {'1': '_frequency_slot'},
  ],
};

@$core.Deprecated('Use moduleConfigDescriptor instead')
const ModuleConfig_MeshBeaconConfig_Flags$json = {
  '1': 'Flags',
  '2': [
    {'1': 'FLAG_NONE', '2': 0},
    {'1': 'FLAG_LISTEN_ENABLED', '2': 1},
    {'1': 'FLAG_BROADCAST_ENABLED', '2': 2},
    {'1': 'FLAG_LEGACY_SPLIT', '2': 4},
  ],
};

@$core.Deprecated('Use moduleConfigDescriptor instead')
const ModuleConfig_TAKConfig$json = {
  '1': 'TAKConfig',
  '2': [
    {
      '1': 'team',
      '3': 1,
      '4': 1,
      '5': 14,
      '6': '.meshtastic.Team',
      '8': {},
      '10': 'team'
    },
    {
      '1': 'role',
      '3': 2,
      '4': 1,
      '5': 14,
      '6': '.meshtastic.MemberRole',
      '8': {},
      '10': 'role'
    },
  ],
};

/// Descriptor for `ModuleConfig`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List moduleConfigDescriptor = $convert.base64Decode(
    'CgxNb2R1bGVDb25maWcSOQoEbXF0dBgBIAEoCzIjLm1lc2h0YXN0aWMuTW9kdWxlQ29uZmlnLk'
    '1RVFRDb25maWdIAFIEbXF0dBI/CgZzZXJpYWwYAiABKAsyJS5tZXNodGFzdGljLk1vZHVsZUNv'
    'bmZpZy5TZXJpYWxDb25maWdIAFIGc2VyaWFsEmoKFWV4dGVybmFsX25vdGlmaWNhdGlvbhgDIA'
    'EoCzIzLm1lc2h0YXN0aWMuTW9kdWxlQ29uZmlnLkV4dGVybmFsTm90aWZpY2F0aW9uQ29uZmln'
    'SABSFGV4dGVybmFsTm90aWZpY2F0aW9uElIKDXN0b3JlX2ZvcndhcmQYBCABKAsyKy5tZXNodG'
    'FzdGljLk1vZHVsZUNvbmZpZy5TdG9yZUZvcndhcmRDb25maWdIAFIMc3RvcmVGb3J3YXJkElgK'
    'CnJhbmdlX3Rlc3QYBSABKAsyKC5tZXNodGFzdGljLk1vZHVsZUNvbmZpZy5SYW5nZVRlc3RDb2'
    '5maWdCDRgByvMYB1oFMi44LjBIAFIJcmFuZ2VUZXN0EkgKCXRlbGVtZXRyeRgGIAEoCzIoLm1l'
    'c2h0YXN0aWMuTW9kdWxlQ29uZmlnLlRlbGVtZXRyeUNvbmZpZ0gAUgl0ZWxlbWV0cnkSVQoOY2'
    'FubmVkX21lc3NhZ2UYByABKAsyLC5tZXNodGFzdGljLk1vZHVsZUNvbmZpZy5DYW5uZWRNZXNz'
    'YWdlQ29uZmlnSABSDWNhbm5lZE1lc3NhZ2USPAoFYXVkaW8YCCABKAsyJC5tZXNodGFzdGljLk'
    '1vZHVsZUNvbmZpZy5BdWRpb0NvbmZpZ0gAUgVhdWRpbxJYCg9yZW1vdGVfaGFyZHdhcmUYCSAB'
    'KAsyLS5tZXNodGFzdGljLk1vZHVsZUNvbmZpZy5SZW1vdGVIYXJkd2FyZUNvbmZpZ0gAUg5yZW'
    '1vdGVIYXJkd2FyZRJSCg1uZWlnaGJvcl9pbmZvGAogASgLMisubWVzaHRhc3RpYy5Nb2R1bGVD'
    'b25maWcuTmVpZ2hib3JJbmZvQ29uZmlnSABSDG5laWdoYm9ySW5mbxJbChBhbWJpZW50X2xpZ2'
    'h0aW5nGAsgASgLMi4ubWVzaHRhc3RpYy5Nb2R1bGVDb25maWcuQW1iaWVudExpZ2h0aW5nQ29u'
    'ZmlnSABSD2FtYmllbnRMaWdodGluZxJbChBkZXRlY3Rpb25fc2Vuc29yGAwgASgLMi4ubWVzaH'
    'Rhc3RpYy5Nb2R1bGVDb25maWcuRGV0ZWN0aW9uU2Vuc29yQ29uZmlnSABSD2RldGVjdGlvblNl'
    'bnNvchJLCgpwYXhjb3VudGVyGA0gASgLMikubWVzaHRhc3RpYy5Nb2R1bGVDb25maWcuUGF4Y2'
    '91bnRlckNvbmZpZ0gAUgpwYXhjb3VudGVyEmIKDXN0YXR1c21lc3NhZ2UYDiABKAsyLC5tZXNo'
    'dGFzdGljLk1vZHVsZUNvbmZpZy5TdGF0dXNNZXNzYWdlQ29uZmlnQgzK8xgIUgYyLjcuMjBIAF'
    'INc3RhdHVzbWVzc2FnZRJuChJ0cmFmZmljX21hbmFnZW1lbnQYDyABKAsyMC5tZXNodGFzdGlj'
    'Lk1vZHVsZUNvbmZpZy5UcmFmZmljTWFuYWdlbWVudENvbmZpZ0ILyvMYB1IFMi44LjBIAFIRdH'
    'JhZmZpY01hbmFnZW1lbnQSQwoDdGFrGBAgASgLMiIubWVzaHRhc3RpYy5Nb2R1bGVDb25maWcu'
    'VEFLQ29uZmlnQgvK8xgHUgUyLjguMEgAUgN0YWsSWQoLbWVzaF9iZWFjb24YESABKAsyKS5tZX'
    'NodGFzdGljLk1vZHVsZUNvbmZpZy5NZXNoQmVhY29uQ29uZmlnQgvK8xgHUgUyLjguMEgAUgpt'
    'ZXNoQmVhY29uGpQKCgpNUVRUQ29uZmlnEkEKB2VuYWJsZWQYASABKAhCJ8rzGCM6DE1RVFQgRW'
    '5hYmxlZEITRW5hYmxlIE1RVFQgZ2F0ZXdheVIHZW5hYmxlZBI8CgdhZGRyZXNzGAIgASgJQiLK'
    '8xgeOgdBZGRyZXNzQhNNUVRUIHNlcnZlciBhZGRyZXNzUgdhZGRyZXNzEjkKCHVzZXJuYW1lGA'
    'MgASgJQh3K8xgZOghVc2VybmFtZUINTVFUVCB1c2VybmFtZVIIdXNlcm5hbWUSOwoIcGFzc3dv'
    'cmQYBCABKAlCH8rzGBs6CFBhc3N3b3JkQg1NUVRUIHBhc3N3b3JkaAFSCHBhc3N3b3JkEsIBCh'
    'JlbmNyeXB0aW9uX2VuYWJsZWQYBSABKAhCkgHK8xiNAToSRW5jcnlwdGlvbiBFbmFibGVkQndT'
    'ZW5kIGVuY3J5cHRlZCBwYWNrZXRzIHRvIE1RVFQuIFdoZW4gb2ZmLCB0aGUgYnJva2VyIGFuZC'
    'BhbnlvbmUgd2hvIGNhbiBwdWJsaXNoIHRvIGl0IGFyZSB0cnVzdGVkIGxpa2UgY2hhbm5lbCBt'
    'ZW1iZXJzLlIRZW5jcnlwdGlvbkVuYWJsZWQSfwoManNvbl9lbmFibGVkGAYgASgIQlwYAcrzGF'
    'Y6E0pTT04gT3V0cHV0IEVuYWJsZWRCOFNlbmQgYW5kIHJlY2VpdmUgcGxhaW4gSlNPTiBjb3Bp'
    'ZXMgb2YgcGFja2V0cyBvdmVyIE1RVFQuWgUyLjguMFILanNvbkVuYWJsZWQSWAoLdGxzX2VuYW'
    'JsZWQYByABKAhCN8rzGDM6C1RMUyBFbmFibGVkQiRDb25uZWN0IHRvIHRoZSBNUVRUIHNlcnZl'
    'ciBvdmVyIFRMUy5SCnRsc0VuYWJsZWQSNQoEcm9vdBgIIAEoCUIhyvMYHToKUm9vdCBUb3BpY0'
    'IPTVFUVCByb290IHRvcGljUgRyb290EpEBChdwcm94eV90b19jbGllbnRfZW5hYmxlZBgJIAEo'
    'CEJayvMYVjoRTVFUVCBDbGllbnQgUHJveHlCQVV0aWxpemVzIHRoZSBuZXR3b3JrIGNvbm5lY3'
    'Rpb24gb24geW91ciBwaG9uZSB0byBjb25uZWN0IHRvIE1RVFQuUhRwcm94eVRvQ2xpZW50RW5h'
    'YmxlZBLFAgoVbWFwX3JlcG9ydGluZ19lbmFibGVkGAogASgIQpACyvMYiwI6DU1hcCBSZXBvcn'
    'RpbmdC+QFZb3VyIG5vZGUgd2lsbCBwZXJpb2RpY2FsbHkgc2VuZCBhbiB1bmVuY3J5cHRlZCBt'
    'YXAgcmVwb3J0IHBhY2tldCB0byB0aGUgY29uZmlndXJlZCBNUVRUIHNlcnZlciwgdGhpcyBpbm'
    'NsdWRlcyBpZCwgc2hvcnQgYW5kIGxvbmcgbmFtZSwgYXBwcm94aW1hdGUgbG9jYXRpb24sIGhh'
    'cmR3YXJlIG1vZGVsLCByb2xlLCBmaXJtd2FyZSB2ZXJzaW9uLCBMb1JhIHJlZ2lvbiwgbW9kZW'
    '0gcHJlc2V0IGFuZCBwcmltYXJ5IGNoYW5uZWwgbmFtZS5SE21hcFJlcG9ydGluZ0VuYWJsZWQS'
    'WgoTbWFwX3JlcG9ydF9zZXR0aW5ncxgLIAEoCzIqLm1lc2h0YXN0aWMuTW9kdWxlQ29uZmlnLk'
    '1hcFJlcG9ydFNldHRpbmdzUhFtYXBSZXBvcnRTZXR0aW5ncxqpAwoRTWFwUmVwb3J0U2V0dGlu'
    'Z3MSkAEKFXB1Ymxpc2hfaW50ZXJ2YWxfc2VjcxgBIAEoDUJcyvMYWBkAAAAAACCsQCoBczoUTW'
    'FwIFB1Ymxpc2ggSW50ZXJ2YWxCNEhvdyBvZnRlbiBhIG1hcCByZXBvcnQgaXMgcHVibGlzaGVk'
    'LiBNaW5pbXVtIDEgaG91ci5SE3B1Ymxpc2hJbnRlcnZhbFNlY3MSLQoScG9zaXRpb25fcHJlY2'
    'lzaW9uGAIgASgNUhFwb3NpdGlvblByZWNpc2lvbhLRAQoWc2hvdWxkX3JlcG9ydF9sb2NhdGlv'
    'bhgDIAEoCEKaAcrzGJUBOgxTaGFyZSBvbiBNYXBCfkNvbnNlbnQgdG8gcHVibGlzaCB0aGlzIG'
    '5vZGUncyBkZXRhaWxzIGFuZCBhcHByb3hpbWF0ZSBsb2NhdGlvbiB1bmVuY3J5cHRlZCB0byB0'
    'aGUgTVFUVCBtYXAuIE5vIG1hcCByZXBvcnQgaXMgc2VudCB3aXRob3V0IGl0LlIFMi42LjhSFH'
    'Nob3VsZFJlcG9ydExvY2F0aW9uGrMBChRSZW1vdGVIYXJkd2FyZUNvbmZpZxIYCgdlbmFibGVk'
    'GAEgASgIUgdlbmFibGVkEjsKGmFsbG93X3VuZGVmaW5lZF9waW5fYWNjZXNzGAIgASgIUhdhbG'
    'xvd1VuZGVmaW5lZFBpbkFjY2VzcxJECg5hdmFpbGFibGVfcGlucxgDIAMoCzIdLm1lc2h0YXN0'
    'aWMuUmVtb3RlSGFyZHdhcmVQaW5SDWF2YWlsYWJsZVBpbnMasAQKEk5laWdoYm9ySW5mb0Nvbm'
    'ZpZxK7AQoHZW5hYmxlZBgBIAEoCEKgAcrzGJsBOhVOZWlnaGJvciBJbmZvIEVuYWJsZWRCgQFF'
    'bmFibGUgbmVpZ2hib3IgaW5mbyBicm9hZGNhc3RpbmcuIFBlcmlvZGljYWxseSBzZW5kcyBpbm'
    'Zvcm1hdGlvbiBhYm91dCBkaXJlY3RseS1oZWFyZCBuZWlnaGJvcnMgdG8gaGVscCB2aXN1YWxp'
    'emUgbWVzaCB0b3BvbG9neS5SB2VuYWJsZWQSggEKD3VwZGF0ZV9pbnRlcnZhbBgCIAEoDUJZyv'
    'MYVRkAAAAAACDMQCoBczoPVXBkYXRlIEludGVydmFsQjZIb3cgb2Z0ZW4gdG8gYnJvYWRjYXN0'
    'IG5laWdoYm9yIGluZm8uIE1pbmltdW0gNCBob3Vycy5SDnVwZGF0ZUludGVydmFsEtYBChJ0cm'
    'Fuc21pdF9vdmVyX2xvcmEYAyABKAhCpwHK8xiiAToSVHJhbnNtaXQgb3ZlciBMb1JhQosBV2hl'
    'dGhlciB0byB0cmFuc21pdCBuZWlnaGJvciBpbmZvIG92ZXIgTG9SYSBpbiBhZGRpdGlvbiB0by'
    'BNUVRUIGFuZCB0aGUgY29ubmVjdGVkIGFwcC4gTm90IGF2YWlsYWJsZSBvbiBjaGFubmVscyB3'
    'aXRoIGRlZmF1bHQga2V5IGFuZCBuYW1lLlIQdHJhbnNtaXRPdmVyTG9yYRrcCwoVRGV0ZWN0aW'
    '9uU2Vuc29yQ29uZmlnEowCCgdlbmFibGVkGAEgASgIQvEByvMY7AE6GERldGVjdGlvbiBTZW5z'
    'b3IgRW5hYmxlZELPAUVuYWJsZXMgdGhlIGRldGVjdGlvbiBzZW5zb3IgbW9kdWxlLCBpdCBuZW'
    'VkcyB0byBiZSBlbmFibGVkIG9uIGJvdGggdGhlIG5vZGUgd2l0aCB0aGUgc2Vuc29yLCBhbmQg'
    'YW55IG5vZGVzIHRoYXQgeW91IHdhbnQgdG8gcmVjZWl2ZSBkZXRlY3Rpb24gc2Vuc29yIHRleH'
    'QgbWVzc2FnZXMgb3IgdmlldyB0aGUgZGV0ZWN0aW9uIHNlbnNvciBsb2cgYW5kIGNoYXJ0LlIH'
    'ZW5hYmxlZBKUAQoWbWluaW11bV9icm9hZGNhc3Rfc2VjcxgCIAEoDUJeyvMYWioBczopTWluaW'
    '11bSB0aW1lIGJldHdlZW4gZGV0ZWN0aW9uIGJyb2FkY2FzdHNCKk1pbmltdW0gdGltZSBiZXR3'
    'ZWVuIGRldGVjdGlvbiBicm9hZGNhc3RzLlIUbWluaW11bUJyb2FkY2FzdFNlY3MS0QEKFHN0YX'
    'RlX2Jyb2FkY2FzdF9zZWNzGAMgASgNQp4ByvMYmQEqAXM6GFN0YXRlIEJyb2FkY2FzdCBJbnRl'
    'cnZhbEJ6SG93IG9mdGVuIHRvIHNlbmQgdGhlIGRldGVjdGlvbiBzZW5zb3Igc3RhdGUgdG8gdG'
    'hlIG1lc2gsIHdoZXRoZXIgb3Igbm90IGFueXRoaW5nIHdhcyBkZXRlY3RlZC4gMCBzZW5kcyBv'
    'bmx5IG9uIGRldGVjdGlvbi5SEnN0YXRlQnJvYWRjYXN0U2VjcxKGAQoJc2VuZF9iZWxsGAQgAS'
    'gIQmnK8xhlOglTZW5kIEJlbGxCWFNlbmQgQVNDSUkgYmVsbCB3aXRoIGFsZXJ0IG1lc3NhZ2Uu'
    'IFVzZWZ1bCBmb3IgdHJpZ2dlcmluZyBleHRlcm5hbCBub3RpZmljYXRpb24gb24gYmVsbC5SCH'
    'NlbmRCZWxsEj0KBG5hbWUYBSABKAlCKcrzGCU6BE5hbWVCHVNlbnNvciBuYW1lIGZvciBtZXNo'
    'IG1lc3NhZ2VzUgRuYW1lEnYKC21vbml0b3JfcGluGAYgASgNQlXK8xhROhNHUElPIFBpbiB0by'
    'Btb25pdG9yQjpHUElPIHBpbiB3YXRjaGVkIGZvciBzdGF0ZSBjaGFuZ2VzLiAwIGRpc2FibGVz'
    'IHRoZSBtb2R1bGUuUgptb25pdG9yUGluEpsBChZkZXRlY3Rpb25fdHJpZ2dlcl90eXBlGAcgAS'
    'gOMjoubWVzaHRhc3RpYy5Nb2R1bGVDb25maWcuRGV0ZWN0aW9uU2Vuc29yQ29uZmlnLlRyaWdn'
    'ZXJUeXBlQinK8xglOgxUcmlnZ2VyIFR5cGVCFVR5cGUgb2YgdHJpZ2dlciBldmVudFIUZGV0ZW'
    'N0aW9uVHJpZ2dlclR5cGUScwoKdXNlX3B1bGx1cBgIIAEoCEJUyvMYUDoUVXNlIEludGVybmFs'
    'IFB1bGwtdXBCOEVuYWJsZSB0aGUgaW50ZXJuYWwgcHVsbC11cCByZXNpc3RvciBvbiB0aGUgbW'
    '9uaXRvciBwaW4uUgl1c2VQdWxsdXAi9QEKC1RyaWdnZXJUeXBlEhgKCUxPR0lDX0xPVxAAGgnK'
    '8xgFOgNMb3cSGgoKTE9HSUNfSElHSBABGgrK8xgGOgRIaWdoEiQKDEZBTExJTkdfRURHRRACGh'
    'LK8xgOOgxGYWxsaW5nIEVkZ2USIgoLUklTSU5HX0VER0UQAxoRyvMYDToLUmlzaW5nIEVkZ2US'
    'MQoWRUlUSEVSX0VER0VfQUNUSVZFX0xPVxAEGhXK8xgROg9FaXRoZXIgRWRnZSBMb3cSMwoXRU'
    'lUSEVSX0VER0VfQUNUSVZFX0hJR0gQBRoWyvMYEjoQRWl0aGVyIEVkZ2UgSGlnaBrsBwoLQXVk'
    'aW9Db25maWcSiQEKDmNvZGVjMl9lbmFibGVkGAEgASgIQmLK8xheOg5Db2RlYzIgRW5hYmxlZE'
    'JMRW5hYmxlIENvZGVjMiBhdWRpbyBlbmNvZGluZy9kZWNvZGluZyBmb3Igdm9pY2UgY29tbXVu'
    'aWNhdGlvbiBvdmVyIHRoZSBtZXNoLlINY29kZWMyRW5hYmxlZBJVCgdwdHRfcGluGAIgASgNQj'
    'zK8xg4OgdQVFQgUGluQi1QdXNoLXRvLXRhbGsgR1BJTyBwaW4gbnVtYmVyLiAwIHVzZXMgR1BJ'
    'TyAzOS5SBnB0dFBpbhLTAQoHYml0cmF0ZRgDIAEoDjIvLm1lc2h0YXN0aWMuTW9kdWxlQ29uZm'
    'lnLkF1ZGlvQ29uZmlnLkF1ZGlvX0JhdWRChwHK8xiCAToHQml0cmF0ZUJ3VGhlIENvZGVjMiBi'
    'aXRyYXRlIHRvIHVzZS4gVGhlIHNhbXBsZSByYXRlIGlzIGFsd2F5cyA4IGtIei4gTG93ZXIgYm'
    'l0cmF0ZXMgdXNlIGxlc3MgYmFuZHdpZHRoIGJ1dCByZWR1Y2UgYXVkaW8gcXVhbGl0eS5SB2Jp'
    'dHJhdGUSMAoGaTJzX3dzGAQgASgNQhnK8xgVOhNJMlMgV29yZCBTZWxlY3QgUGluUgVpMnNXcx'
    'IsCgZpMnNfc2QYBSABKA1CFcrzGBE6D0kyUyBEYXRhIEluIFBpblIFaTJzU2QSLwoHaTJzX2Rp'
    'bhgGIAEoDUIWyvMYEjoQSTJTIERhdGEgT3V0IFBpblIGaTJzRGluEiwKB2kyc19zY2sYByABKA'
    '1CE8rzGA86DUkyUyBDbG9jayBQaW5SBmkyc1NjayLkAgoKQXVkaW9fQmF1ZBIhCg5DT0RFQzJf'
    'REVGQVVMVBAAGg3K8xgJOgdEZWZhdWx0Eh8KC0NPREVDMl8zMjAwEAEaDsrzGAo6CDMyMDAgYn'
    'BzEh8KC0NPREVDMl8yNDAwEAIaDsrzGAo6CDI0MDAgYnBzEh8KC0NPREVDMl8xNjAwEAMaDsrz'
    'GAo6CDE2MDAgYnBzEh8KC0NPREVDMl8xNDAwEAQaDsrzGAo6CDE0MDAgYnBzEh8KC0NPREVDMl'
    '8xMzAwEAUaDsrzGAo6CDEzMDAgYnBzEh8KC0NPREVDMl8xMjAwEAYaDsrzGAo6CDEyMDAgYnBz'
    'EhIKCkNPREVDMl83MDAQBxoCCAESEwoLQ09ERUMyXzcwMEIQCBoCCAESJQoLQ09ERUMyXzcwME'
    'MQCRoUyvMYEDoONzAwIGJwcyAoNzAwQykSHQoKQ09ERUMyXzQ1MBAKGg3K8xgJOgc0NTAgYnBz'
    'Gr4EChBQYXhjb3VudGVyQ29uZmlnEsgBCgdlbmFibGVkGAEgASgIQq0ByvMYqAE6E1BBWCBDb3'
    'VudGVyIEVuYWJsZWRCkAFXaGVuIGVuYWJsZWQsIHRoZSBQQVggQ291bnRlciBtb2R1bGUgY291'
    'bnRzIG5lYXJieSBXaUZpIGFuZCBCbHVldG9vdGggZGV2aWNlcy4gQm90aCBXaUZpIGFuZCBCbH'
    'VldG9vdGggbXVzdCBiZSBkaXNhYmxlZCBmb3IgUEFYIGNvdW50ZXIgdG8gd29yay5SB2VuYWJs'
    'ZWQSiAEKGnBheGNvdW50ZXJfdXBkYXRlX2ludGVydmFsGAIgASgNQkrK8xhGKgFzOg9VcGRhdG'
    'UgSW50ZXJ2YWxCMEhvdyBvZnRlbiB0byBzZW5kIHRoZSBkZXZpY2UgY291bnRzIHRvIHRoZSBt'
    'ZXNoLlIYcGF4Y291bnRlclVwZGF0ZUludGVydmFsEmsKDndpZmlfdGhyZXNob2xkGAMgASgFQk'
    'TK8xhAKgNkQm06DldpRmkgVGhyZXNob2xkQilSU1NJIHRocmVzaG9sZCBmb3IgY291bnRpbmcg'
    'V2lGaSBkZXZpY2VzLlINd2lmaVRocmVzaG9sZBJnCg1ibGVfdGhyZXNob2xkGAQgASgFQkLK8x'
    'g+KgNkQm06DUJMRSBUaHJlc2hvbGRCKFJTU0kgdGhyZXNob2xkIGZvciBjb3VudGluZyBCTEUg'
    'ZGV2aWNlcy5SDGJsZVRocmVzaG9sZBr0CAoXVHJhZmZpY01hbmFnZW1lbnRDb25maWcSpAEKGn'
    'Bvc2l0aW9uX21pbl9pbnRlcnZhbF9zZWNzGAQgASgNQmfK8xhjKgFzOhlNaW5pbXVtIFBvc2l0'
    'aW9uIEludGVydmFsQkNQb3NpdGlvbnMgZnJvbSB0aGUgc2FtZSBub2RlIGFycml2aW5nIHNvb2'
    '5lciB0aGFuIHRoaXMgYXJlIGRyb3BwZWQuUhdwb3NpdGlvbk1pbkludGVydmFsU2VjcxKBAgoh'
    'bm9kZWluZm9fZGlyZWN0X3Jlc3BvbnNlX21heF9ob3BzGAYgASgNQrYByvMYsQEhAAAAAAAACE'
    'A6GERpcmVjdCBOb2RlSW5mbyBNYXggSG9wc0KLAUFuc3dlciBOb2RlSW5mbyByZXF1ZXN0cyBm'
    'cm9tIGNhY2hlIGZvciByZXF1ZXN0b3JzIHdpdGhpbiB0aGlzIG1hbnkgaG9wcy4gQ2FwcGVkIG'
    'F0IDMgb24gcm91dGVyczsgb3RoZXIgcm9sZXMgYW5zd2VyIGRpcmVjdCBuZWlnaGJvcnMgb25s'
    'eS5SHW5vZGVpbmZvRGlyZWN0UmVzcG9uc2VNYXhIb3BzEnoKFnJhdGVfbGltaXRfd2luZG93X3'
    'NlY3MYCCABKA1CRcrzGEEqAXM6EVJhdGUgTGltaXQgV2luZG93QilUaGUgdGltZSB3aW5kb3cg'
    'cGFja2V0cyBhcmUgY291bnRlZCBvdmVyLlITcmF0ZUxpbWl0V2luZG93U2VjcxKKAQoWcmF0ZV'
    '9saW1pdF9tYXhfcGFja2V0cxgJIAEoDUJVyvMYUSEAAAAAAABOQDoWUmF0ZSBMaW1pdCBNYXgg'
    'UGFja2V0c0IuVGhlIG1vc3QgcGFja2V0cyBvbmUgbm9kZSBtYXkgc2VuZCBwZXIgd2luZG93Ll'
    'ITcmF0ZUxpbWl0TWF4UGFja2V0cxKtAQoYdW5rbm93bl9wYWNrZXRfdGhyZXNob2xkGAsgASgN'
    'QnPK8xhvIQAAAAAAAE5AOhhVbmtub3duIFBhY2tldCBUaHJlc2hvbGRCSlVuZGVjcnlwdGFibG'
    'UgcGFja2V0cyBvbmUgbm9kZSBtYXkgc2VuZCBpbiA1IG1pbnV0ZXMgYmVmb3JlIGl0IGlzIGRy'
    'b3BwZWQuUhZ1bmtub3duUGFja2V0VGhyZXNob2xkSgQIARACSgQIAhADSgQIAxAESgQIBRAGSg'
    'QIBxAISgQIChALSgQIDBANSgQIDRAOSgQIDhAPUgdlbmFibGVkUhZwb3NpdGlvbl9kZWR1cF9l'
    'bmFibGVkUhdwb3NpdGlvbl9wcmVjaXNpb25fYml0c1IYbm9kZWluZm9fZGlyZWN0X3Jlc3Bvbn'
    'NlUhJyYXRlX2xpbWl0X2VuYWJsZWRSFGRyb3BfdW5rbm93bl9lbmFibGVkUhVleGhhdXN0X2hv'
    'cF90ZWxlbWV0cnlSFGV4aGF1c3RfaG9wX3Bvc2l0aW9uUhRyb3V0ZXJfcHJlc2VydmVfaG9wcx'
    'r7EAoMU2VyaWFsQ29uZmlnEkQKB2VuYWJsZWQYASABKAhCKsrzGCY6DlNlcmlhbCBFbmFibGVk'
    'QhRFbmFibGUgc2VyaWFsIG1vZHVsZVIHZW5hYmxlZBJmCgRlY2hvGAIgASgIQlLK8xhOOgRFY2'
    'hvQkZJZiBzZXQsIGFueSBwYWNrZXRzIHlvdSBzZW5kIHdpbGwgYmUgZWNob2VkIGJhY2sgb3Zl'
    'ciB0aGUgc2VyaWFsIHBvcnQuUgRlY2hvEkIKA3J4ZBgDIAEoDUIwyvMYLDobUmVjZWl2ZSBkYX'
    'RhIChyeGQpIEdQSU8gcGluQg1SWCBwaW4gbnVtYmVyUgNyeGQSQwoDdHhkGAQgASgNQjHK8xgt'
    'OhxUcmFuc21pdCBkYXRhICh0eGQpIEdQSU8gcGluQg1UWCBwaW4gbnVtYmVyUgN0eGQSYwoEYm'
    'F1ZBgFIAEoDjIxLm1lc2h0YXN0aWMuTW9kdWxlQ29uZmlnLlNlcmlhbENvbmZpZy5TZXJpYWxf'
    'QmF1ZEIcyvMYGDoEQmF1ZEIQU2VyaWFsIGJhdWQgcmF0ZVIEYmF1ZBKHAQoHdGltZW91dBgGIA'
    'EoDUJtyvMYaSoCbXM6B1RpbWVvdXRCWkhvdyBsb25nIHRvIHdhaXQgYmVmb3JlIHRyZWF0aW5n'
    'IHJlY2VpdmVkIHNlcmlhbCBkYXRhIGFzIGEgY29tcGxldGUgcGFja2V0LiAwIHVzZXMgMjUwIG'
    '1zLlIHdGltZW91dBJvCgRtb2RlGAcgASgOMjEubWVzaHRhc3RpYy5Nb2R1bGVDb25maWcuU2Vy'
    'aWFsQ29uZmlnLlNlcmlhbF9Nb2RlQijK8xgkOgRNb2RlQhxTZXJpYWwgbW9kdWxlIG9wZXJhdG'
    'lvbiBtb2RlUgRtb2RlEs4BChxvdmVycmlkZV9jb25zb2xlX3NlcmlhbF9wb3J0GAggASgIQowB'
    'yvMYhwE6HE92ZXJyaWRlIENvbnNvbGUgU2VyaWFsIFBvcnRCZ1VzZSB0aGUgY29uc29sZSBzZX'
    'JpYWwgcG9ydCBmb3IgdGhlIFNlcmlhbCBtb2R1bGUuIE9ubHkgd29ya3MgaW4gb3V0cHV0IG1v'
    'ZGVzIHN1Y2ggYXMgTk1FQSBhbmQgQ2FsVG9wby5SGW92ZXJyaWRlQ29uc29sZVNlcmlhbFBvcn'
    'QiogQKC1NlcmlhbF9CYXVkEh8KDEJBVURfREVGQVVMVBAAGg3K8xgJOgdEZWZhdWx0EhwKCEJB'
    'VURfMTEwEAEaDsrzGAo6CDExMCBCYXVkEhwKCEJBVURfMzAwEAIaDsrzGAo6CDMwMCBCYXVkEh'
    'wKCEJBVURfNjAwEAMaDsrzGAo6CDYwMCBCYXVkEh4KCUJBVURfMTIwMBAEGg/K8xgLOgkxMjAw'
    'IEJhdWQSHgoJQkFVRF8yNDAwEAUaD8rzGAs6CTI0MDAgQmF1ZBIeCglCQVVEXzQ4MDAQBhoPyv'
    'MYCzoJNDgwMCBCYXVkEh4KCUJBVURfOTYwMBAHGg/K8xgLOgk5NjAwIEJhdWQSIAoKQkFVRF8x'
    'OTIwMBAIGhDK8xgMOgoxOTIwMCBCYXVkEiAKCkJBVURfMzg0MDAQCRoQyvMYDDoKMzg0MDAgQm'
    'F1ZBIgCgpCQVVEXzU3NjAwEAoaEMrzGAw6CjU3NjAwIEJhdWQSIgoLQkFVRF8xMTUyMDAQCxoR'
    'yvMYDToLMTE1MjAwIEJhdWQSIgoLQkFVRF8yMzA0MDAQDBoRyvMYDToLMjMwNDAwIEJhdWQSIg'
    'oLQkFVRF80NjA4MDAQDRoRyvMYDToLNDYwODAwIEJhdWQSIgoLQkFVRF81NzYwMDAQDhoRyvMY'
    'DToLNTc2MDAwIEJhdWQSIgoLQkFVRF85MjE2MDAQDxoRyvMYDToLOTIxNjAwIEJhdWQi3QUKC1'
    'NlcmlhbF9Nb2RlEhoKB0RFRkFVTFQQABoNyvMYCToHRGVmYXVsdBIYCgZTSU1QTEUQARoMyvMY'
    'CDoGU2ltcGxlEhoKBVBST1RPEAIaD8rzGAs6CVByb3RvYnVmcxIfCgdURVhUTVNHEAMaEsrzGA'
    '46DFRleHQgTWVzc2FnZRIeCgROTUVBEAQaFMrzGBA6Dk5NRUEgUG9zaXRpb25zEhoKB0NBTFRP'
    'UE8QBRoNyvMYCToHQ2FsVG9wbxIICgRXUzg1EAYSqQEKCVZFX0RJUkVDVBAHGpkBCAHK8xiSAU'
    'KPAU5ldmVyIGltcGxlbWVudGVkIGluIGZpcm13YXJlLiBEYXRhIHJlY2VpdmVkIG9uIHRoZSBz'
    'ZXJpYWwgcG9ydCBpcyBzdGlsbCBzZW50IHRvIHRoZSBtZXNoLCBidXQgbWVzc2FnZXMgZnJvbS'
    'BvdGhlciBub2RlcyBhcmUgbm90IHdyaXR0ZW4gdG8gaXQuEg0KCU1TX0NPTkZJRxAIEqMBCgNM'
    'T0cQCRqZAQgByvMYkgFCjwFOZXZlciBpbXBsZW1lbnRlZCBpbiBmaXJtd2FyZS4gRGF0YSByZW'
    'NlaXZlZCBvbiB0aGUgc2VyaWFsIHBvcnQgaXMgc3RpbGwgc2VudCB0byB0aGUgbWVzaCwgYnV0'
    'IG1lc3NhZ2VzIGZyb20gb3RoZXIgbm9kZXMgYXJlIG5vdCB3cml0dGVuIHRvIGl0LhKnAQoHTE'
    '9HVEVYVBAKGpkBCAHK8xiSAUKPAU5ldmVyIGltcGxlbWVudGVkIGluIGZpcm13YXJlLiBEYXRh'
    'IHJlY2VpdmVkIG9uIHRoZSBzZXJpYWwgcG9ydCBpcyBzdGlsbCBzZW50IHRvIHRoZSBtZXNoLC'
    'BidXQgbWVzc2FnZXMgZnJvbSBvdGhlciBub2RlcyBhcmUgbm90IHdyaXR0ZW4gdG8gaXQuEgoK'
    'Bk1PREJVUxALGuIOChpFeHRlcm5hbE5vdGlmaWNhdGlvbkNvbmZpZxJcCgdlbmFibGVkGAEgAS'
    'gIQkLK8xg+Oh1FeHRlcm5hbCBOb3RpZmljYXRpb24gRW5hYmxlZEIdRW5hYmxlIGV4dGVybmFs'
    'IG5vdGlmaWNhdGlvbnNSB2VuYWJsZWQSagoJb3V0cHV0X21zGAIgASgNQk3K8xhJKgJtczoUR1'
    'BJTyBPdXRwdXQgRHVyYXRpb25CLUluIEdQSU8gbW9kZSwgaG93IGxvbmcgdG8ga2VlcCB0aGUg'
    'b3V0cHV0IG9uLlIIb3V0cHV0TXMSewoGb3V0cHV0GAMgASgNQmPK8xhfOg9PdXRwdXQgcGluIE'
    'dQSU9CTEdQSU8gcGluIGRyaXZlbiBvbiBub3RpZmljYXRpb24uIERlZmF1bHRzIHRvIHRoZSBi'
    'b2FyZCdzIEVYVF9OT1RJRllfT1VUIHBpbi5SBm91dHB1dBJaCgxvdXRwdXRfdmlicmEYCCABKA'
    '1CN8rzGDM6FU91dHB1dCBwaW4gdmlicmEgR1BJT0IaVmlicmF0aW9uIG1vdG9yIG91dHB1dCBw'
    'aW5SC291dHB1dFZpYnJhElQKDW91dHB1dF9idXp6ZXIYCSABKA1CL8rzGCs6Fk91dHB1dCBwaW'
    '4gYnV6emVyIEdQSU9CEUJ1enplciBvdXRwdXQgcGluUgxvdXRwdXRCdXp6ZXISeQoGYWN0aXZl'
    'GAQgASgIQmHK8xhdOgZBY3RpdmVCU0lmIGVuYWJsZWQsIHRoZSAnb3V0cHV0JyBQaW4gd2lsbC'
    'BiZSBwdWxsZWQgYWN0aXZlIGhpZ2gsIGRpc2FibGVkIG1lYW5zIGFjdGl2ZSBsb3cuUgZhY3Rp'
    'dmUSZAoNYWxlcnRfbWVzc2FnZRgFIAEoCEI/yvMYOzoeQWxlcnQgd2hlbiByZWNlaXZpbmcgYS'
    'BtZXNzYWdlQhlBbGVydCBvbiBpbmNvbWluZyBtZXNzYWdlUgxhbGVydE1lc3NhZ2USeAoTYWxl'
    'cnRfbWVzc2FnZV92aWJyYRgKIAEoCEJIyvMYRDoRVmlicmEgTW90b3IgQWxlcnRCL0FsZXJ0IE'
    'dQSU8gdmlicmEgbW90b3Igd2hlbiByZWNlaXZpbmcgYSBtZXNzYWdlUhFhbGVydE1lc3NhZ2VW'
    'aWJyYRJ8ChRhbGVydF9tZXNzYWdlX2J1enplchgLIAEoCEJKyvMYRjoqQWxlcnQgR1BJTyBidX'
    'p6ZXIgd2hlbiByZWNlaXZpbmcgYSBtZXNzYWdlQhhCdXp6IG9uIGluY29taW5nIG1lc3NhZ2VS'
    'EmFsZXJ0TWVzc2FnZUJ1enplchJZCgphbGVydF9iZWxsGAYgASgIQjrK8xg2OhtBbGVydCB3aG'
    'VuIHJlY2VpdmluZyBhIGJlbGxCF0FsZXJ0IG9uIGJlbGwgY2hhcmFjdGVyUglhbGVydEJlbGwS'
    'dwoQYWxlcnRfYmVsbF92aWJyYRgMIAEoCEJNyvMYSTosQWxlcnQgR1BJTyB2aWJyYSBtb3Rvci'
    'B3aGVuIHJlY2VpdmluZyBhIGJlbGxCGVZpYnJhdGUgb24gYmVsbCBjaGFyYWN0ZXJSDmFsZXJ0'
    'QmVsbFZpYnJhEnEKEWFsZXJ0X2JlbGxfYnV6emVyGA0gASgIQkXK8xhBOidBbGVydCBHUElPIG'
    'J1enplciB3aGVuIHJlY2VpdmluZyBhIGJlbGxCFkJ1enogb24gYmVsbCBjaGFyYWN0ZXJSD2Fs'
    'ZXJ0QmVsbEJ1enplchL2AQoHdXNlX3B3bRgHIAEoCELcAcrzGNcBOg5Vc2UgUFdNIEJ1enplck'
    'LEAVVzZSBhIFBXTSBvdXRwdXQgKGxpa2UgdGhlIFJBSyBCdXp6ZXIpIGZvciB0dW5lcyBpbnN0'
    'ZWFkIG9mIGFuIG9uL29mZiBvdXRwdXQuIFRoaXMgd2lsbCBpZ25vcmUgdGhlIG91dHB1dCwgb3'
    'V0cHV0IGR1cmF0aW9uIGFuZCBhY3RpdmUgc2V0dGluZ3MgYW5kIHVzZSB0aGUgZGV2aWNlIGNv'
    'bmZpZyBidXp6ZXIgR1BJTyBvcHRpb24gaW5zdGVhZC5SBnVzZVB3bRJXCgtuYWdfdGltZW91dB'
    'gOIAEoDUI2yvMYMioBczoLTmFnIFRpbWVvdXRCIEhvdyBsb25nIHRoZSBub3RpZmljYXRpb24g'
    'bGFzdHMuUgpuYWdUaW1lb3V0EtgBChF1c2VfaTJzX2FzX2J1enplchgPIAEoCEKsAcrzGKcBOh'
    'FVc2UgSTJTIEFzIEJ1enplckKRAUVuYWJsZXMgZGV2aWNlcyB3aXRoIG5hdGl2ZSBJMlMgYXVk'
    'aW8gb3V0cHV0IHRvIHVzZSB0aGUgUlRUVEwgb3ZlciBzcGVha2VyIGxpa2UgYSBidXp6ZXIuIF'
    'QtV2F0Y2ggUzMgYW5kIFQtRGVjayBmb3IgZXhhbXBsZSBoYXZlIHRoaXMgY2FwYWJpbGl0eS5S'
    'DnVzZUkyc0FzQnV6emVyGoYGChJTdG9yZUZvcndhcmRDb25maWcSYAoHZW5hYmxlZBgBIAEoCE'
    'JGyvMYQjoZU3RvcmUgYW5kIEZvcndhcmQgRW5hYmxlZEIlRW5hYmxlcyB0aGUgc3RvcmUgYW5k'
    'IGZvcndhcmQgbW9kdWxlLlIHZW5hYmxlZBJoCgloZWFydGJlYXQYAiABKAhCSsrzGEY6DlNlbm'
    'QgSGVhcnRiZWF0QjRTZW5kIGEgaGVhcnRiZWF0IHRvIGFkdmVydGlzZSB0aGUgc2VydmVyJ3Mg'
    'cHJlc2VuY2UuUgloZWFydGJlYXQSfAoHcmVjb3JkcxgDIAEoDUJiyvMYXjoRTnVtYmVyIG9mIH'
    'JlY29yZHNCSU1heGltdW0gbnVtYmVyIG9mIG1lc3NhZ2VzIHRvIHN0b3JlLiAwIHVzZXMgdGhy'
    'ZWUgcXVhcnRlcnMgb2YgZnJlZSBQU1JBTS5SB3JlY29yZHMSigEKEmhpc3RvcnlfcmV0dXJuX2'
    '1heBgEIAEoDUJcyvMYWDoSSGlzdG9yeSBSZXR1cm4gTWF4QkJNYXhpbXVtIG51bWJlciBvZiBz'
    'dG9yZWQgbWVzc2FnZXMgcmV0dXJuZWQgcGVyIHJlcXVlc3QuIDAgdXNlcyAyNS5SEGhpc3Rvcn'
    'lSZXR1cm5NYXgSlAEKFWhpc3RvcnlfcmV0dXJuX3dpbmRvdxgFIAEoDUJgyvMYXDoVSGlzdG9y'
    'eSBSZXR1cm4gV2luZG93QkNIb3cgZmFyIGJhY2ssIGluIG1pbnV0ZXMsIHN0b3JlZCBtZXNzYW'
    'dlcyBhcmUgcmV0dXJuZWQuIDAgdXNlcyAyNDAuUhNoaXN0b3J5UmV0dXJuV2luZG93EoEBCglp'
    'c19zZXJ2ZXIYBiABKAhCZMrzGGA6BlNlcnZlckJWRW5hYmxlIHRoaXMgZGV2aWNlIGFzIGEgU3'
    'RvcmUgYW5kIEZvcndhcmQgc2VydmVyLiBSZXF1aXJlcyBhbiBFU1AzMiBkZXZpY2Ugd2l0aCBQ'
    'U1JBTS5SCGlzU2VydmVyGrkDCg9SYW5nZVRlc3RDb25maWcSTAoHZW5hYmxlZBgBIAEoCEIyyv'
    'MYLjoSUmFuZ2UgVGVzdCBFbmFibGVkQhhFbmFibGUgcmFuZ2UgdGVzdCBtb2R1bGVSB2VuYWJs'
    'ZWQSjQEKBnNlbmRlchgCIAEoDUJ1yvMYcSoBczoPU2VuZGVyIEludGVydmFsQltUaGlzIGRldm'
    'ljZSB3aWxsIHNlbmQgb3V0IHJhbmdlIHRlc3QgbWVzc2FnZXMgb24gdGhlIHNlbGVjdGVkIGlu'
    'dGVydmFsLiAwIGRpc2FibGVzIHNlbmRpbmcuUgZzZW5kZXISjQEKBHNhdmUYAyABKAhCecrzGH'
    'U6BFNhdmVCbVNhdmVzIGEgQ1NWIHdpdGggdGhlIHJhbmdlIHRlc3QgbWVzc2FnZSBkZXRhaWxz'
    'LCBjdXJyZW50bHkgb25seSBhdmFpbGFibGUgb24gRVNQMzIgZGV2aWNlcyB3aXRoIGEgd2ViIH'
    'NlcnZlci5SBHNhdmUSNAoPY2xlYXJfb25fcmVib290GAQgASgIQgzK8xgIUgYyLjcuMTFSDWNs'
    'ZWFyT25SZWJvb3Q6AhgBGuAOCg9UZWxlbWV0cnlDb25maWcSiAEKFmRldmljZV91cGRhdGVfaW'
    '50ZXJ2YWwYASABKA1CUsrzGE4qAXM6F0RldmljZSBNZXRyaWNzIEludGVydmFsQjBIb3cgb2Z0'
    'ZW4gZGV2aWNlIG1ldHJpY3MgYXJlIHNlbnQgb3ZlciB0aGUgbWVzaC5SFGRldmljZVVwZGF0ZU'
    'ludGVydmFsEpwBChtlbnZpcm9ubWVudF91cGRhdGVfaW50ZXJ2YWwYAiABKA1CXMrzGFgqAXM6'
    'HEVudmlyb25tZW50IE1ldHJpY3MgSW50ZXJ2YWxCNUhvdyBvZnRlbiBlbnZpcm9ubWVudCBtZX'
    'RyaWNzIGFyZSBzZW50IG92ZXIgdGhlIG1lc2guUhllbnZpcm9ubWVudFVwZGF0ZUludGVydmFs'
    'EosBCh9lbnZpcm9ubWVudF9tZWFzdXJlbWVudF9lbmFibGVkGAMgASgIQkPK8xg/OhtFbnZpcm'
    '9ubWVudCBNZXRyaWNzIEVuYWJsZWRCIENvbGxlY3QgZW52aXJvbm1lbnQgbWVhc3VyZW1lbnRz'
    'Uh1lbnZpcm9ubWVudE1lYXN1cmVtZW50RW5hYmxlZBKRAQoaZW52aXJvbm1lbnRfc2NyZWVuX2'
    'VuYWJsZWQYBCABKAhCU8rzGE86IVNob3cgZW52aXJvbm1lbnQgb24gZGV2aWNlIHNjcmVlbkIq'
    'RGlzcGxheSBlbnZpcm9ubWVudCBtZWFzdXJlbWVudHMgb24gZGV2aWNlUhhlbnZpcm9ubWVudF'
    'NjcmVlbkVuYWJsZWQSgQEKHmVudmlyb25tZW50X2Rpc3BsYXlfZmFocmVuaGVpdBgFIAEoCEI7'
    'yvMYNzoSRGlzcGxheSBGYWhyZW5oZWl0QiFEaXNwbGF5IGVudmlyb25tZW50IGluIEZhaHJlbm'
    'hlaXRSHGVudmlyb25tZW50RGlzcGxheUZhaHJlbmhlaXQSbgoTYWlyX3F1YWxpdHlfZW5hYmxl'
    'ZBgGIAEoCEI+yvMYOjobQWlyIFF1YWxpdHkgTWV0cmljcyBFbmFibGVkQhtDb2xsZWN0IGFpci'
    'BxdWFsaXR5IG1ldHJpY3NSEWFpclF1YWxpdHlFbmFibGVkEo4BChRhaXJfcXVhbGl0eV9pbnRl'
    'cnZhbBgHIAEoDUJcyvMYWCoBczocQWlyIFF1YWxpdHkgTWV0cmljcyBJbnRlcnZhbEI1SG93IG'
    '9mdGVuIGFpciBxdWFsaXR5IG1ldHJpY3MgYXJlIHNlbnQgb3ZlciB0aGUgbWVzaC5SEmFpclF1'
    'YWxpdHlJbnRlcnZhbBJyChlwb3dlcl9tZWFzdXJlbWVudF9lbmFibGVkGAggASgIQjbK8xgyOh'
    'lQb3dlciBNZWFzdXJlbWVudCBFbmFibGVkQhVDb2xsZWN0IHBvd2VyIG1ldHJpY3NSF3Bvd2Vy'
    'TWVhc3VyZW1lbnRFbmFibGVkEoQBChVwb3dlcl91cGRhdGVfaW50ZXJ2YWwYCSABKA1CUMrzGE'
    'wqAXM6FlBvd2VyIE1ldHJpY3MgSW50ZXJ2YWxCL0hvdyBvZnRlbiBwb3dlciBtZXRyaWNzIGFy'
    'ZSBzZW50IG92ZXIgdGhlIG1lc2guUhNwb3dlclVwZGF0ZUludGVydmFsEmUKFHBvd2VyX3Njcm'
    'Vlbl9lbmFibGVkGAogASgIQjPK8xgvOgxQb3dlciBTY3JlZW5CH0Rpc3BsYXkgcG93ZXIgbWV0'
    'cmljcyBvbiBkZXZpY2VSEnBvd2VyU2NyZWVuRW5hYmxlZBI8ChpoZWFsdGhfbWVhc3VyZW1lbn'
    'RfZW5hYmxlZBgLIAEoCFIYaGVhbHRoTWVhc3VyZW1lbnRFbmFibGVkEjQKFmhlYWx0aF91cGRh'
    'dGVfaW50ZXJ2YWwYDCABKA1SFGhlYWx0aFVwZGF0ZUludGVydmFsEjIKFWhlYWx0aF9zY3JlZW'
    '5fZW5hYmxlZBgNIAEoCFITaGVhbHRoU2NyZWVuRW5hYmxlZBLWAQoYZGV2aWNlX3RlbGVtZXRy'
    'eV9lbmFibGVkGA4gASgIQpsByvMYlgE6GEJyb2FkY2FzdCBEZXZpY2UgTWV0cmljc0JyRW5hYm'
    'xlIGJyb2FkY2FzdGluZyBkZXZpY2UgbWV0cmljcyB0byB0aGUgbWVzaCBuZXR3b3JrLiBXaGVu'
    'IGRpc2FibGVkLCBtZXRyaWNzIGFyZSBvbmx5IHNlbnQgdG8gY29ubmVjdGVkIGNsaWVudHMuUg'
    'YyLjcuMTNSFmRldmljZVRlbGVtZXRyeUVuYWJsZWQSmAEKGmFpcl9xdWFsaXR5X3NjcmVlbl9l'
    'bmFibGVkGA8gASgIQlvK8xhXOiFTaG93IGFpciBxdWFsaXR5IG9uIGRldmljZSBzY3JlZW5CKk'
    'Rpc3BsYXkgYWlyIHF1YWxpdHkgbWVhc3VyZW1lbnRzIG9uIGRldmljZVIGMi43LjE4UhdhaXJR'
    'dWFsaXR5U2NyZWVuRW5hYmxlZBqbCwoTQ2FubmVkTWVzc2FnZUNvbmZpZxJUCg9yb3RhcnkxX2'
    'VuYWJsZWQYASABKAhCK8rzGCc6DlJvdGFyeSBFbmNvZGVyQhVFbmFibGUgcm90YXJ5IGVuY29k'
    'ZXJSDnJvdGFyeTFFbmFibGVkElwKEWlucHV0YnJva2VyX3Bpbl9hGAIgASgNQjDK8xgsOgVQaW'
    '4gQUIjR1BJTyBwaW4gZm9yIHJvdGFyeSBlbmNvZGVyIEEgcG9ydC5SD2lucHV0YnJva2VyUGlu'
    'QRJcChFpbnB1dGJyb2tlcl9waW5fYhgDIAEoDUIwyvMYLDoFUGluIEJCI0dQSU8gcGluIGZvci'
    'Byb3RhcnkgZW5jb2RlciBCIHBvcnQuUg9pbnB1dGJyb2tlclBpbkISawoVaW5wdXRicm9rZXJf'
    'cGluX3ByZXNzGAQgASgNQjfK8xgzOglQcmVzcyBQaW5CJkdQSU8gcGluIGZvciB0aGUgZW5jb2'
    'RlciBwcmVzcyBidXR0b24uUhNpbnB1dGJyb2tlclBpblByZXNzEq8BChRpbnB1dGJyb2tlcl9l'
    'dmVudF9jdxgFIAEoDjI7Lm1lc2h0YXN0aWMuTW9kdWxlQ29uZmlnLkNhbm5lZE1lc3NhZ2VDb2'
    '5maWcuSW5wdXRFdmVudENoYXJCQMrzGDw6FkNsb2Nrd2lzZSBSb3RhcnkgRXZlbnRCIklucHV0'
    'IGV2ZW50IGZvciBjbG9ja3dpc2Ugcm90YXRpb25SEmlucHV0YnJva2VyRXZlbnRDdxLAAQoVaW'
    '5wdXRicm9rZXJfZXZlbnRfY2N3GAYgASgOMjsubWVzaHRhc3RpYy5Nb2R1bGVDb25maWcuQ2Fu'
    'bmVkTWVzc2FnZUNvbmZpZy5JbnB1dEV2ZW50Q2hhckJPyvMYSzodQ291bnRlcmNsb2Nrd2lzZS'
    'BSb3RhcnkgRXZlbnRCKklucHV0IGV2ZW50IGZvciBjb3VudGVyLWNsb2Nrd2lzZSByb3RhdGlv'
    'blITaW5wdXRicm9rZXJFdmVudENjdxKtAQoXaW5wdXRicm9rZXJfZXZlbnRfcHJlc3MYByABKA'
    '4yOy5tZXNodGFzdGljLk1vZHVsZUNvbmZpZy5DYW5uZWRNZXNzYWdlQ29uZmlnLklucHV0RXZl'
    'bnRDaGFyQjjK8xg0OhNFbmNvZGVyIFByZXNzIEV2ZW50Qh1JbnB1dCBldmVudCBmb3IgZW5jb2'
    'RlciBwcmVzc1IVaW5wdXRicm9rZXJFdmVudFByZXNzEmAKD3VwZG93bjFfZW5hYmxlZBgIIAEo'
    'CEI3yvMYMzoUVXAvRG93bi9TZWxlY3QgSW5wdXRCG0VuYWJsZSB1cC9kb3duL3NlbGVjdCBpbn'
    'B1dFIOdXBkb3duMUVuYWJsZWQSJwoHZW5hYmxlZBgJIAEoCEINGAHK8xgHWgUyLjcuMFIHZW5h'
    'YmxlZBI7ChJhbGxvd19pbnB1dF9zb3VyY2UYCiABKAlCDRgByvMYB1oFMi43LjBSEGFsbG93SW'
    '5wdXRTb3VyY2USTwoJc2VuZF9iZWxsGAsgASgIQjLK8xguOglTZW5kIEJlbGxCIVNlbmQgYmVs'
    'bCBjaGFyYWN0ZXIgd2l0aCBtZXNzYWdlc1IIc2VuZEJlbGwixgEKDklucHV0RXZlbnRDaGFyEh'
    'QKBE5PTkUQABoKyvMYBjoETm9uZRIQCgJVUBARGgjK8xgEOgJVcBIUCgRET1dOEBIaCsrzGAY6'
    'BERvd24SFAoETEVGVBATGgrK8xgGOgRMZWZ0EhYKBVJJR0hUEBQaC8rzGAc6BVJpZ2h0EhgKBl'
    'NFTEVDVBAKGgzK8xgIOgZTZWxlY3QSFAoEQkFDSxAbGgrK8xgGOgRCYWNrEhgKBkNBTkNFTBAY'
    'GgzK8xgIOgZDYW5jZWwa+AQKFUFtYmllbnRMaWdodGluZ0NvbmZpZxJLCglsZWRfc3RhdGUYAS'
    'ABKAhCLsrzGCo6CUxFRCBTdGF0ZUIdVGhlIHN0YXRlIG9mIHRoZSBMRUQgKG9uL29mZilSCGxl'
    'ZFN0YXRlEn0KB2N1cnJlbnQYAiABKA1CY8rzGF8ZAAAAAAAAAAAhAAAAAAAAP0A6B0N1cnJlbn'
    'RCIURyaXZlIGN1cnJlbnQgZm9yIHRoZSBMRUQgb3V0cHV0LkofbGVkfGJyaWdodG5lc3N8YW1i'
    'aWVudHxsaWdodGluZ1IHY3VycmVudBKAAQoDcmVkGAMgASgNQm7K8xhqGQAAAAAAAAAAIQAAAA'
    'AA4G9AOgNSZWRCKlRoZSByZWQgbGV2ZWwgb2YgdGhlIGFtYmllbnQgbGlnaHRpbmcgTEVELkol'
    'Y29sb3J8Y29sb3VyfHJnYnxsZWR8YW1iaWVudHxsaWdodGluZ1IDcmVkEogBCgVncmVlbhgEIA'
    'EoDUJyyvMYbhkAAAAAAAAAACEAAAAAAOBvQDoFR3JlZW5CLFRoZSBncmVlbiBsZXZlbCBvZiB0'
    'aGUgYW1iaWVudCBsaWdodGluZyBMRUQuSiVjb2xvcnxjb2xvdXJ8cmdifGxlZHxhbWJpZW50fG'
    'xpZ2h0aW5nUgVncmVlbhKEAQoEYmx1ZRgFIAEoDUJwyvMYbBkAAAAAAAAAACEAAAAAAOBvQDoE'
    'Qmx1ZUIrVGhlIGJsdWUgbGV2ZWwgb2YgdGhlIGFtYmllbnQgbGlnaHRpbmcgTEVELkolY29sb3'
    'J8Y29sb3VyfHJnYnxsZWR8YW1iaWVudHxsaWdodGluZ1IEYmx1ZRo2ChNTdGF0dXNNZXNzYWdl'
    'Q29uZmlnEh8KC25vZGVfc3RhdHVzGAEgASgJUgpub2RlU3RhdHVzGp4KChBNZXNoQmVhY29uQ2'
    '9uZmlnEhQKBWZsYWdzGAEgASgNUgVmbGFncxJICh5icm9hZGNhc3Rfb2ZmZXJfZnJlcXVlbmN5'
    'X3Nsb3QYAiABKA1IAFIbYnJvYWRjYXN0T2ZmZXJGcmVxdWVuY3lTbG90iAEBEmoKEWJyb2FkY2'
    'FzdF9tZXNzYWdlGAQgASgJQj3K8xg5OgdNZXNzYWdlQi5NZXNzYWdlIGZvciBiZWFjb24gYnJv'
    'YWRjYXN0cywgdXAgdG8gNjAgYnl0ZXMuUhBicm9hZGNhc3RNZXNzYWdlElMKF2Jyb2FkY2FzdF'
    '9vZmZlcl9jaGFubmVsGAUgASgLMhsubWVzaHRhc3RpYy5DaGFubmVsU2V0dGluZ3NSFWJyb2Fk'
    'Y2FzdE9mZmVyQ2hhbm5lbBJeChZicm9hZGNhc3Rfb2ZmZXJfcmVnaW9uGAYgASgOMigubWVzaH'
    'Rhc3RpYy5Db25maWcuTG9SYUNvbmZpZy5SZWdpb25Db2RlUhRicm9hZGNhc3RPZmZlclJlZ2lv'
    'bhJkChZicm9hZGNhc3Rfb2ZmZXJfcHJlc2V0GAcgASgOMikubWVzaHRhc3RpYy5Db25maWcuTG'
    '9SYUNvbmZpZy5Nb2RlbVByZXNldEgBUhRicm9hZGNhc3RPZmZlclByZXNldIgBARKEAQoXYnJv'
    'YWRjYXN0X2ludGVydmFsX3NlY3MYCyABKA1CTMrzGEgZAAAAAAAgrEAqAXM6CEludGVydmFsQj'
    'BIb3cgb2Z0ZW4gYSBiZWFjb24gaXMgYnJvYWRjYXN0LiBNaW5pbXVtIDEgaG91ci5SFWJyb2Fk'
    'Y2FzdEludGVydmFsU2VjcxJmChFicm9hZGNhc3RfdGFyZ2V0cxgNIAMoCzI5Lm1lc2h0YXN0aW'
    'MuTW9kdWxlQ29uZmlnLk1lc2hCZWFjb25Db25maWcuQnJvYWRjYXN0VGFyZ2V0UhBicm9hZGNh'
    'c3RUYXJnZXRzGqECCg9Ccm9hZGNhc3RUYXJnZXQSRgoGcHJlc2V0GAEgASgOMikubWVzaHRhc3'
    'RpYy5Db25maWcuTG9SYUNvbmZpZy5Nb2RlbVByZXNldEgAUgZwcmVzZXSIAQESQAoGcmVnaW9u'
    'GAIgASgOMigubWVzaHRhc3RpYy5Db25maWcuTG9SYUNvbmZpZy5SZWdpb25Db2RlUgZyZWdpb2'
    '4SKAoNY2hhbm5lbF9pbmRleBgEIAEoDUgBUgxjaGFubmVsSW5kZXiIAQESKgoOZnJlcXVlbmN5'
    'X3Nsb3QYBSABKA1IAlINZnJlcXVlbmN5U2xvdIgBAUIJCgdfcHJlc2V0QhAKDl9jaGFubmVsX2'
    'luZGV4QhEKD19mcmVxdWVuY3lfc2xvdCJiCgVGbGFncxINCglGTEFHX05PTkUQABIXChNGTEFH'
    'X0xJU1RFTl9FTkFCTEVEEAESGgoWRkxBR19CUk9BRENBU1RfRU5BQkxFRBACEhUKEUZMQUdfTE'
    'VHQUNZX1NQTElUEARCIQofX2Jyb2FkY2FzdF9vZmZlcl9mcmVxdWVuY3lfc2xvdEIZChdfYnJv'
    'YWRjYXN0X29mZmVyX3ByZXNldEoECAMQBEoECAgQCUoECAkQCkoECAoQC1IWYnJvYWRjYXN0X3'
    'NlbmRfYXNfbm9kZVIUYnJvYWRjYXN0X29uX2NoYW5uZWxSE2Jyb2FkY2FzdF9vbl9yZWdpb25S'
    'E2Jyb2FkY2FzdF9vbl9wcmVzZXQalgEKCVRBS0NvbmZpZxJACgR0ZWFtGAEgASgOMhAubWVzaH'
    'Rhc3RpYy5UZWFtQhrK8xgWOgRUZWFtQg5UQUsgdGVhbSBjb2xvclIEdGVhbRJHCgRyb2xlGAIg'
    'ASgOMhYubWVzaHRhc3RpYy5NZW1iZXJSb2xlQhvK8xgXOgRSb2xlQg9UQUsgbWVtYmVyIHJvbG'
    'VSBHJvbGVCEQoPcGF5bG9hZF92YXJpYW50');

@$core.Deprecated('Use remoteHardwarePinDescriptor instead')
const RemoteHardwarePin$json = {
  '1': 'RemoteHardwarePin',
  '2': [
    {'1': 'gpio_pin', '3': 1, '4': 1, '5': 13, '10': 'gpioPin'},
    {'1': 'name', '3': 2, '4': 1, '5': 9, '10': 'name'},
    {
      '1': 'type',
      '3': 3,
      '4': 1,
      '5': 14,
      '6': '.meshtastic.RemoteHardwarePinType',
      '10': 'type'
    },
  ],
};

/// Descriptor for `RemoteHardwarePin`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List remoteHardwarePinDescriptor = $convert.base64Decode(
    'ChFSZW1vdGVIYXJkd2FyZVBpbhIZCghncGlvX3BpbhgBIAEoDVIHZ3Bpb1BpbhISCgRuYW1lGA'
    'IgASgJUgRuYW1lEjUKBHR5cGUYAyABKA4yIS5tZXNodGFzdGljLlJlbW90ZUhhcmR3YXJlUGlu'
    'VHlwZVIEdHlwZQ==');
