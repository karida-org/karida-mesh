// This is a generated file - do not edit.
//
// Generated from meshtastic/config.proto.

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

@$core.Deprecated('Use configDescriptor instead')
const Config$json = {
  '1': 'Config',
  '2': [
    {
      '1': 'device',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.meshtastic.Config.DeviceConfig',
      '9': 0,
      '10': 'device'
    },
    {
      '1': 'position',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.meshtastic.Config.PositionConfig',
      '9': 0,
      '10': 'position'
    },
    {
      '1': 'power',
      '3': 3,
      '4': 1,
      '5': 11,
      '6': '.meshtastic.Config.PowerConfig',
      '9': 0,
      '10': 'power'
    },
    {
      '1': 'network',
      '3': 4,
      '4': 1,
      '5': 11,
      '6': '.meshtastic.Config.NetworkConfig',
      '9': 0,
      '10': 'network'
    },
    {
      '1': 'display',
      '3': 5,
      '4': 1,
      '5': 11,
      '6': '.meshtastic.Config.DisplayConfig',
      '9': 0,
      '10': 'display'
    },
    {
      '1': 'lora',
      '3': 6,
      '4': 1,
      '5': 11,
      '6': '.meshtastic.Config.LoRaConfig',
      '9': 0,
      '10': 'lora'
    },
    {
      '1': 'bluetooth',
      '3': 7,
      '4': 1,
      '5': 11,
      '6': '.meshtastic.Config.BluetoothConfig',
      '9': 0,
      '10': 'bluetooth'
    },
    {
      '1': 'security',
      '3': 8,
      '4': 1,
      '5': 11,
      '6': '.meshtastic.Config.SecurityConfig',
      '9': 0,
      '10': 'security'
    },
    {
      '1': 'sessionkey',
      '3': 9,
      '4': 1,
      '5': 11,
      '6': '.meshtastic.Config.SessionkeyConfig',
      '9': 0,
      '10': 'sessionkey'
    },
    {
      '1': 'device_ui',
      '3': 10,
      '4': 1,
      '5': 11,
      '6': '.meshtastic.DeviceUIConfig',
      '9': 0,
      '10': 'deviceUi'
    },
  ],
  '3': [
    Config_DeviceConfig$json,
    Config_PositionConfig$json,
    Config_PowerConfig$json,
    Config_NetworkConfig$json,
    Config_DisplayConfig$json,
    Config_LoRaConfig$json,
    Config_BluetoothConfig$json,
    Config_SecurityConfig$json,
    Config_SessionkeyConfig$json
  ],
  '8': [
    {'1': 'payload_variant'},
  ],
};

@$core.Deprecated('Use configDescriptor instead')
const Config_DeviceConfig$json = {
  '1': 'DeviceConfig',
  '2': [
    {
      '1': 'role',
      '3': 1,
      '4': 1,
      '5': 14,
      '6': '.meshtastic.Config.DeviceConfig.Role',
      '8': {},
      '10': 'role'
    },
    {
      '1': 'serial_enabled',
      '3': 2,
      '4': 1,
      '5': 8,
      '8': {'3': true},
      '10': 'serialEnabled',
    },
    {'1': 'button_gpio', '3': 4, '4': 1, '5': 13, '8': {}, '10': 'buttonGpio'},
    {'1': 'buzzer_gpio', '3': 5, '4': 1, '5': 13, '8': {}, '10': 'buzzerGpio'},
    {
      '1': 'rebroadcast_mode',
      '3': 6,
      '4': 1,
      '5': 14,
      '6': '.meshtastic.Config.DeviceConfig.RebroadcastMode',
      '8': {},
      '10': 'rebroadcastMode'
    },
    {
      '1': 'node_info_broadcast_secs',
      '3': 7,
      '4': 1,
      '5': 13,
      '8': {},
      '10': 'nodeInfoBroadcastSecs'
    },
    {
      '1': 'double_tap_as_button_press',
      '3': 8,
      '4': 1,
      '5': 8,
      '8': {},
      '10': 'doubleTapAsButtonPress'
    },
    {
      '1': 'is_managed',
      '3': 9,
      '4': 1,
      '5': 8,
      '8': {'3': true},
      '10': 'isManaged',
    },
    {
      '1': 'disable_triple_click',
      '3': 10,
      '4': 1,
      '5': 8,
      '8': {},
      '10': 'disableTripleClick'
    },
    {'1': 'tzdef', '3': 11, '4': 1, '5': 9, '8': {}, '10': 'tzdef'},
    {
      '1': 'led_heartbeat_disabled',
      '3': 12,
      '4': 1,
      '5': 8,
      '8': {},
      '10': 'ledHeartbeatDisabled'
    },
    {
      '1': 'buzzer_mode',
      '3': 13,
      '4': 1,
      '5': 14,
      '6': '.meshtastic.Config.DeviceConfig.BuzzerMode',
      '8': {},
      '10': 'buzzerMode'
    },
  ],
  '4': [
    Config_DeviceConfig_Role$json,
    Config_DeviceConfig_RebroadcastMode$json,
    Config_DeviceConfig_BuzzerMode$json
  ],
};

@$core.Deprecated('Use configDescriptor instead')
const Config_DeviceConfig_Role$json = {
  '1': 'Role',
  '2': [
    {'1': 'CLIENT', '2': 0, '3': {}},
    {'1': 'CLIENT_MUTE', '2': 1, '3': {}},
    {'1': 'ROUTER', '2': 2, '3': {}},
    {
      '1': 'ROUTER_CLIENT',
      '2': 3,
      '3': {'1': true},
    },
    {
      '1': 'REPEATER',
      '2': 4,
      '3': {'1': true},
    },
    {'1': 'TRACKER', '2': 5, '3': {}},
    {'1': 'SENSOR', '2': 6, '3': {}},
    {'1': 'TAK', '2': 7, '3': {}},
    {'1': 'CLIENT_HIDDEN', '2': 8, '3': {}},
    {'1': 'LOST_AND_FOUND', '2': 9, '3': {}},
    {'1': 'TAK_TRACKER', '2': 10, '3': {}},
    {'1': 'ROUTER_LATE', '2': 11, '3': {}},
    {'1': 'CLIENT_BASE', '2': 12, '3': {}},
  ],
};

@$core.Deprecated('Use configDescriptor instead')
const Config_DeviceConfig_RebroadcastMode$json = {
  '1': 'RebroadcastMode',
  '2': [
    {'1': 'ALL', '2': 0, '3': {}},
    {'1': 'ALL_SKIP_DECODING', '2': 1, '3': {}},
    {'1': 'LOCAL_ONLY', '2': 2, '3': {}},
    {'1': 'KNOWN_ONLY', '2': 3, '3': {}},
    {'1': 'NONE', '2': 4, '3': {}},
    {'1': 'CORE_PORTNUMS_ONLY', '2': 5, '3': {}},
  ],
};

@$core.Deprecated('Use configDescriptor instead')
const Config_DeviceConfig_BuzzerMode$json = {
  '1': 'BuzzerMode',
  '2': [
    {'1': 'ALL_ENABLED', '2': 0},
    {'1': 'DISABLED', '2': 1},
    {'1': 'NOTIFICATIONS_ONLY', '2': 2},
    {'1': 'SYSTEM_ONLY', '2': 3},
    {'1': 'DIRECT_MSG_ONLY', '2': 4},
  ],
};

@$core.Deprecated('Use configDescriptor instead')
const Config_PositionConfig$json = {
  '1': 'PositionConfig',
  '2': [
    {
      '1': 'position_broadcast_secs',
      '3': 1,
      '4': 1,
      '5': 13,
      '8': {},
      '10': 'positionBroadcastSecs'
    },
    {
      '1': 'position_broadcast_smart_enabled',
      '3': 2,
      '4': 1,
      '5': 8,
      '8': {},
      '10': 'positionBroadcastSmartEnabled'
    },
    {
      '1': 'fixed_position',
      '3': 3,
      '4': 1,
      '5': 8,
      '8': {},
      '10': 'fixedPosition'
    },
    {
      '1': 'gps_enabled',
      '3': 4,
      '4': 1,
      '5': 8,
      '8': {'3': true},
      '10': 'gpsEnabled',
    },
    {
      '1': 'gps_update_interval',
      '3': 5,
      '4': 1,
      '5': 13,
      '8': {},
      '10': 'gpsUpdateInterval'
    },
    {
      '1': 'gps_attempt_time',
      '3': 6,
      '4': 1,
      '5': 13,
      '8': {'3': true},
      '10': 'gpsAttemptTime',
    },
    {
      '1': 'position_flags',
      '3': 7,
      '4': 1,
      '5': 13,
      '8': {},
      '10': 'positionFlags'
    },
    {'1': 'rx_gpio', '3': 8, '4': 1, '5': 13, '8': {}, '10': 'rxGpio'},
    {'1': 'tx_gpio', '3': 9, '4': 1, '5': 13, '8': {}, '10': 'txGpio'},
    {
      '1': 'broadcast_smart_minimum_distance',
      '3': 10,
      '4': 1,
      '5': 13,
      '8': {},
      '10': 'broadcastSmartMinimumDistance'
    },
    {
      '1': 'broadcast_smart_minimum_interval_secs',
      '3': 11,
      '4': 1,
      '5': 13,
      '8': {},
      '10': 'broadcastSmartMinimumIntervalSecs'
    },
    {'1': 'gps_en_gpio', '3': 12, '4': 1, '5': 13, '8': {}, '10': 'gpsEnGpio'},
    {
      '1': 'gps_mode',
      '3': 13,
      '4': 1,
      '5': 14,
      '6': '.meshtastic.Config.PositionConfig.GpsMode',
      '8': {},
      '10': 'gpsMode'
    },
  ],
  '4': [
    Config_PositionConfig_PositionFlags$json,
    Config_PositionConfig_GpsMode$json
  ],
};

@$core.Deprecated('Use configDescriptor instead')
const Config_PositionConfig_PositionFlags$json = {
  '1': 'PositionFlags',
  '2': [
    {'1': 'UNSET', '2': 0},
    {'1': 'ALTITUDE', '2': 1, '3': {}},
    {'1': 'ALTITUDE_MSL', '2': 2, '3': {}},
    {'1': 'GEOIDAL_SEPARATION', '2': 4, '3': {}},
    {'1': 'DOP', '2': 8, '3': {}},
    {'1': 'HVDOP', '2': 16, '3': {}},
    {'1': 'SATINVIEW', '2': 32, '3': {}},
    {'1': 'SEQ_NO', '2': 64, '3': {}},
    {'1': 'TIMESTAMP', '2': 128, '3': {}},
    {'1': 'HEADING', '2': 256, '3': {}},
    {'1': 'SPEED', '2': 512, '3': {}},
  ],
};

@$core.Deprecated('Use configDescriptor instead')
const Config_PositionConfig_GpsMode$json = {
  '1': 'GpsMode',
  '2': [
    {'1': 'DISABLED', '2': 0, '3': {}},
    {'1': 'ENABLED', '2': 1, '3': {}},
    {'1': 'NOT_PRESENT', '2': 2, '3': {}},
  ],
};

@$core.Deprecated('Use configDescriptor instead')
const Config_PowerConfig$json = {
  '1': 'PowerConfig',
  '2': [
    {
      '1': 'is_power_saving',
      '3': 1,
      '4': 1,
      '5': 8,
      '8': {},
      '10': 'isPowerSaving'
    },
    {
      '1': 'on_battery_shutdown_after_secs',
      '3': 2,
      '4': 1,
      '5': 13,
      '8': {},
      '10': 'onBatteryShutdownAfterSecs'
    },
    {
      '1': 'adc_multiplier_override',
      '3': 3,
      '4': 1,
      '5': 2,
      '8': {},
      '10': 'adcMultiplierOverride'
    },
    {
      '1': 'wait_bluetooth_secs',
      '3': 4,
      '4': 1,
      '5': 13,
      '8': {},
      '10': 'waitBluetoothSecs'
    },
    {'1': 'sds_secs', '3': 6, '4': 1, '5': 13, '8': {}, '10': 'sdsSecs'},
    {'1': 'ls_secs', '3': 7, '4': 1, '5': 13, '10': 'lsSecs'},
    {
      '1': 'min_wake_secs',
      '3': 8,
      '4': 1,
      '5': 13,
      '8': {},
      '10': 'minWakeSecs'
    },
    {
      '1': 'device_battery_ina_address',
      '3': 9,
      '4': 1,
      '5': 13,
      '8': {},
      '10': 'deviceBatteryInaAddress'
    },
    {'1': 'ocv', '3': 10, '4': 3, '5': 13, '8': {}, '10': 'ocv'},
    {'1': 'powermon_enables', '3': 32, '4': 1, '5': 4, '10': 'powermonEnables'},
  ],
};

@$core.Deprecated('Use configDescriptor instead')
const Config_NetworkConfig$json = {
  '1': 'NetworkConfig',
  '2': [
    {'1': 'wifi_enabled', '3': 1, '4': 1, '5': 8, '8': {}, '10': 'wifiEnabled'},
    {'1': 'wifi_ssid', '3': 3, '4': 1, '5': 9, '8': {}, '10': 'wifiSsid'},
    {'1': 'wifi_psk', '3': 4, '4': 1, '5': 9, '8': {}, '10': 'wifiPsk'},
    {'1': 'ntp_server', '3': 5, '4': 1, '5': 9, '8': {}, '10': 'ntpServer'},
    {'1': 'eth_enabled', '3': 6, '4': 1, '5': 8, '8': {}, '10': 'ethEnabled'},
    {
      '1': 'address_mode',
      '3': 7,
      '4': 1,
      '5': 14,
      '6': '.meshtastic.Config.NetworkConfig.AddressMode',
      '8': {},
      '10': 'addressMode'
    },
    {
      '1': 'ipv4_config',
      '3': 8,
      '4': 1,
      '5': 11,
      '6': '.meshtastic.Config.NetworkConfig.IpV4Config',
      '10': 'ipv4Config'
    },
    {
      '1': 'rsyslog_server',
      '3': 9,
      '4': 1,
      '5': 9,
      '8': {},
      '10': 'rsyslogServer'
    },
    {
      '1': 'enabled_protocols',
      '3': 10,
      '4': 1,
      '5': 13,
      '8': {},
      '10': 'enabledProtocols'
    },
    {
      '1': 'ipv6_enabled',
      '3': 11,
      '4': 1,
      '5': 8,
      '8': {},
      '10': 'ipv6Enabled'
    },
    {
      '1': 'web_allowed_origin',
      '3': 12,
      '4': 1,
      '5': 9,
      '8': {},
      '10': 'webAllowedOrigin'
    },
  ],
  '3': [Config_NetworkConfig_IpV4Config$json],
  '4': [
    Config_NetworkConfig_AddressMode$json,
    Config_NetworkConfig_ProtocolFlags$json
  ],
};

@$core.Deprecated('Use configDescriptor instead')
const Config_NetworkConfig_IpV4Config$json = {
  '1': 'IpV4Config',
  '2': [
    {'1': 'ip', '3': 1, '4': 1, '5': 7, '8': {}, '10': 'ip'},
    {'1': 'gateway', '3': 2, '4': 1, '5': 7, '8': {}, '10': 'gateway'},
    {'1': 'subnet', '3': 3, '4': 1, '5': 7, '8': {}, '10': 'subnet'},
    {'1': 'dns', '3': 4, '4': 1, '5': 7, '8': {}, '10': 'dns'},
  ],
};

@$core.Deprecated('Use configDescriptor instead')
const Config_NetworkConfig_AddressMode$json = {
  '1': 'AddressMode',
  '2': [
    {'1': 'DHCP', '2': 0, '3': {}},
    {'1': 'STATIC', '2': 1, '3': {}},
  ],
};

@$core.Deprecated('Use configDescriptor instead')
const Config_NetworkConfig_ProtocolFlags$json = {
  '1': 'ProtocolFlags',
  '2': [
    {'1': 'NO_BROADCAST', '2': 0, '3': {}},
    {'1': 'UDP_BROADCAST', '2': 1, '3': {}},
  ],
};

@$core.Deprecated('Use configDescriptor instead')
const Config_DisplayConfig$json = {
  '1': 'DisplayConfig',
  '2': [
    {
      '1': 'screen_on_secs',
      '3': 1,
      '4': 1,
      '5': 13,
      '8': {},
      '10': 'screenOnSecs'
    },
    {
      '1': 'gps_format',
      '3': 2,
      '4': 1,
      '5': 14,
      '6': '.meshtastic.Config.DisplayConfig.DeprecatedGpsCoordinateFormat',
      '8': {'3': true},
      '10': 'gpsFormat',
    },
    {
      '1': 'auto_screen_carousel_secs',
      '3': 3,
      '4': 1,
      '5': 13,
      '8': {},
      '10': 'autoScreenCarouselSecs'
    },
    {
      '1': 'compass_north_top',
      '3': 4,
      '4': 1,
      '5': 8,
      '8': {'3': true},
      '10': 'compassNorthTop',
    },
    {
      '1': 'bearings_view_radar',
      '3': 15,
      '4': 1,
      '5': 8,
      '8': {},
      '10': 'bearingsViewRadar'
    },
    {
      '1': 'radar_favorites_only',
      '3': 16,
      '4': 1,
      '5': 8,
      '8': {},
      '10': 'radarFavoritesOnly'
    },
    {'1': 'flip_screen', '3': 5, '4': 1, '5': 8, '8': {}, '10': 'flipScreen'},
    {
      '1': 'units',
      '3': 6,
      '4': 1,
      '5': 14,
      '6': '.meshtastic.Config.DisplayConfig.DisplayUnits',
      '8': {},
      '10': 'units'
    },
    {
      '1': 'oled',
      '3': 7,
      '4': 1,
      '5': 14,
      '6': '.meshtastic.Config.DisplayConfig.OledType',
      '8': {},
      '10': 'oled'
    },
    {
      '1': 'displaymode',
      '3': 8,
      '4': 1,
      '5': 14,
      '6': '.meshtastic.Config.DisplayConfig.DisplayMode',
      '8': {},
      '10': 'displaymode'
    },
    {'1': 'heading_bold', '3': 9, '4': 1, '5': 8, '8': {}, '10': 'headingBold'},
    {
      '1': 'wake_on_tap_or_motion',
      '3': 10,
      '4': 1,
      '5': 8,
      '8': {},
      '10': 'wakeOnTapOrMotion'
    },
    {
      '1': 'compass_orientation',
      '3': 11,
      '4': 1,
      '5': 14,
      '6': '.meshtastic.Config.DisplayConfig.CompassOrientation',
      '8': {},
      '10': 'compassOrientation'
    },
    {
      '1': 'use_12h_clock',
      '3': 12,
      '4': 1,
      '5': 8,
      '8': {},
      '10': 'use12hClock'
    },
    {
      '1': 'use_long_node_name',
      '3': 13,
      '4': 1,
      '5': 8,
      '8': {},
      '10': 'useLongNodeName'
    },
    {
      '1': 'enable_message_bubbles',
      '3': 14,
      '4': 1,
      '5': 8,
      '8': {},
      '10': 'enableMessageBubbles'
    },
  ],
  '4': [
    Config_DisplayConfig_DeprecatedGpsCoordinateFormat$json,
    Config_DisplayConfig_DisplayUnits$json,
    Config_DisplayConfig_OledType$json,
    Config_DisplayConfig_DisplayMode$json,
    Config_DisplayConfig_CompassOrientation$json
  ],
};

@$core.Deprecated('Use configDescriptor instead')
const Config_DisplayConfig_DeprecatedGpsCoordinateFormat$json = {
  '1': 'DeprecatedGpsCoordinateFormat',
  '2': [
    {'1': 'UNUSED', '2': 0},
  ],
};

@$core.Deprecated('Use configDescriptor instead')
const Config_DisplayConfig_DisplayUnits$json = {
  '1': 'DisplayUnits',
  '2': [
    {'1': 'METRIC', '2': 0, '3': {}},
    {'1': 'IMPERIAL', '2': 1, '3': {}},
  ],
};

@$core.Deprecated('Use configDescriptor instead')
const Config_DisplayConfig_OledType$json = {
  '1': 'OledType',
  '2': [
    {'1': 'OLED_AUTO', '2': 0, '3': {}},
    {'1': 'OLED_SSD1306', '2': 1, '3': {}},
    {'1': 'OLED_SH1106', '2': 2, '3': {}},
    {'1': 'OLED_SH1107', '2': 3, '3': {}},
    {'1': 'OLED_SH1107_128_128', '2': 4, '3': {}},
    {'1': 'OLED_SH1107_ROTATED', '2': 5, '3': {}},
  ],
};

@$core.Deprecated('Use configDescriptor instead')
const Config_DisplayConfig_DisplayMode$json = {
  '1': 'DisplayMode',
  '2': [
    {'1': 'DEFAULT', '2': 0, '3': {}},
    {'1': 'TWOCOLOR', '2': 1, '3': {}},
    {'1': 'INVERTED', '2': 2, '3': {}},
    {'1': 'COLOR', '2': 3, '3': {}},
  ],
};

@$core.Deprecated('Use configDescriptor instead')
const Config_DisplayConfig_CompassOrientation$json = {
  '1': 'CompassOrientation',
  '2': [
    {'1': 'DEGREES_0', '2': 0, '3': {}},
    {'1': 'DEGREES_90', '2': 1, '3': {}},
    {'1': 'DEGREES_180', '2': 2, '3': {}},
    {'1': 'DEGREES_270', '2': 3, '3': {}},
    {'1': 'DEGREES_0_INVERTED', '2': 4, '3': {}},
    {'1': 'DEGREES_90_INVERTED', '2': 5, '3': {}},
    {'1': 'DEGREES_180_INVERTED', '2': 6, '3': {}},
    {'1': 'DEGREES_270_INVERTED', '2': 7, '3': {}},
  ],
};

@$core.Deprecated('Use configDescriptor instead')
const Config_LoRaConfig$json = {
  '1': 'LoRaConfig',
  '2': [
    {'1': 'use_preset', '3': 1, '4': 1, '5': 8, '8': {}, '10': 'usePreset'},
    {
      '1': 'modem_preset',
      '3': 2,
      '4': 1,
      '5': 14,
      '6': '.meshtastic.Config.LoRaConfig.ModemPreset',
      '8': {},
      '10': 'modemPreset'
    },
    {'1': 'bandwidth', '3': 3, '4': 1, '5': 13, '8': {}, '10': 'bandwidth'},
    {
      '1': 'spread_factor',
      '3': 4,
      '4': 1,
      '5': 13,
      '8': {},
      '10': 'spreadFactor'
    },
    {'1': 'coding_rate', '3': 5, '4': 1, '5': 13, '8': {}, '10': 'codingRate'},
    {'1': 'frequency_offset', '3': 6, '4': 1, '5': 2, '10': 'frequencyOffset'},
    {
      '1': 'region',
      '3': 7,
      '4': 1,
      '5': 14,
      '6': '.meshtastic.Config.LoRaConfig.RegionCode',
      '8': {},
      '10': 'region'
    },
    {'1': 'hop_limit', '3': 8, '4': 1, '5': 13, '8': {}, '10': 'hopLimit'},
    {'1': 'tx_enabled', '3': 9, '4': 1, '5': 8, '8': {}, '10': 'txEnabled'},
    {'1': 'tx_power', '3': 10, '4': 1, '5': 5, '8': {}, '10': 'txPower'},
    {'1': 'channel_num', '3': 11, '4': 1, '5': 13, '8': {}, '10': 'channelNum'},
    {
      '1': 'override_duty_cycle',
      '3': 12,
      '4': 1,
      '5': 8,
      '8': {},
      '10': 'overrideDutyCycle'
    },
    {
      '1': 'sx126x_rx_boosted_gain',
      '3': 13,
      '4': 1,
      '5': 8,
      '8': {},
      '10': 'sx126xRxBoostedGain'
    },
    {
      '1': 'override_frequency',
      '3': 14,
      '4': 1,
      '5': 2,
      '8': {},
      '10': 'overrideFrequency'
    },
    {
      '1': 'pa_fan_disabled',
      '3': 15,
      '4': 1,
      '5': 8,
      '8': {},
      '10': 'paFanDisabled'
    },
    {
      '1': 'ignore_incoming',
      '3': 103,
      '4': 3,
      '5': 13,
      '8': {},
      '10': 'ignoreIncoming'
    },
    {'1': 'ignore_mqtt', '3': 104, '4': 1, '5': 8, '8': {}, '10': 'ignoreMqtt'},
    {
      '1': 'config_ok_to_mqtt',
      '3': 105,
      '4': 1,
      '5': 8,
      '8': {},
      '10': 'configOkToMqtt'
    },
    {
      '1': 'fem_lna_mode',
      '3': 106,
      '4': 1,
      '5': 14,
      '6': '.meshtastic.Config.LoRaConfig.FEM_LNA_Mode',
      '8': {},
      '10': 'femLnaMode'
    },
    {'1': 'serial_hal_only', '3': 107, '4': 1, '5': 8, '10': 'serialHalOnly'},
    {
      '1': 'transparent_mode',
      '3': 108,
      '4': 1,
      '5': 8,
      '10': 'transparentMode'
    },
  ],
  '4': [
    Config_LoRaConfig_RegionCode$json,
    Config_LoRaConfig_ModemPreset$json,
    Config_LoRaConfig_FEM_LNA_Mode$json
  ],
};

@$core.Deprecated('Use configDescriptor instead')
const Config_LoRaConfig_RegionCode$json = {
  '1': 'RegionCode',
  '2': [
    {'1': 'UNSET', '2': 0, '3': {}},
    {'1': 'US', '2': 1, '3': {}},
    {'1': 'EU_433', '2': 2, '3': {}},
    {'1': 'EU_868', '2': 3, '3': {}},
    {'1': 'CN', '2': 4, '3': {}},
    {'1': 'JP', '2': 5, '3': {}},
    {'1': 'ANZ', '2': 6, '3': {}},
    {'1': 'KR', '2': 7, '3': {}},
    {'1': 'TW', '2': 8, '3': {}},
    {'1': 'RU', '2': 9, '3': {}},
    {'1': 'IN', '2': 10, '3': {}},
    {'1': 'NZ_865', '2': 11, '3': {}},
    {'1': 'TH', '2': 12, '3': {}},
    {'1': 'LORA_24', '2': 13, '3': {}},
    {'1': 'UA_433', '2': 14, '3': {}},
    {
      '1': 'UA_868',
      '2': 15,
      '3': {'1': true},
    },
    {'1': 'MY_433', '2': 16, '3': {}},
    {'1': 'MY_919', '2': 17, '3': {}},
    {'1': 'SG_923', '2': 18, '3': {}},
    {'1': 'PH_433', '2': 19, '3': {}},
    {'1': 'PH_868', '2': 20, '3': {}},
    {'1': 'PH_915', '2': 21, '3': {}},
    {'1': 'ANZ_433', '2': 22, '3': {}},
    {'1': 'KZ_433', '2': 23, '3': {}},
    {'1': 'KZ_863', '2': 24, '3': {}},
    {'1': 'NP_865', '2': 25, '3': {}},
    {'1': 'BR_902', '2': 26, '3': {}},
    {'1': 'ITU1_2M', '2': 27, '3': {}},
    {'1': 'ITU2_2M', '2': 28, '3': {}},
    {'1': 'EU_866', '2': 29, '3': {}},
    {'1': 'EU_874', '2': 30, '3': {}},
    {'1': 'EU_917', '2': 31, '3': {}},
    {'1': 'EU_N_868', '2': 32, '3': {}},
    {'1': 'ITU3_2M', '2': 33, '3': {}},
    {'1': 'ITU1_70CM', '2': 34, '3': {}},
    {'1': 'ITU2_70CM', '2': 35, '3': {}},
    {'1': 'ITU3_70CM', '2': 36, '3': {}},
    {'1': 'ITU2_125CM', '2': 37, '3': {}},
  ],
};

@$core.Deprecated('Use configDescriptor instead')
const Config_LoRaConfig_ModemPreset$json = {
  '1': 'ModemPreset',
  '2': [
    {'1': 'LONG_FAST', '2': 0, '3': {}},
    {
      '1': 'LONG_SLOW',
      '2': 1,
      '3': {'1': true},
    },
    {
      '1': 'VERY_LONG_SLOW',
      '2': 2,
      '3': {'1': true},
    },
    {'1': 'MEDIUM_SLOW', '2': 3, '3': {}},
    {'1': 'MEDIUM_FAST', '2': 4, '3': {}},
    {'1': 'SHORT_SLOW', '2': 5, '3': {}},
    {'1': 'SHORT_FAST', '2': 6, '3': {}},
    {'1': 'LONG_MODERATE', '2': 7, '3': {}},
    {'1': 'SHORT_TURBO', '2': 8, '3': {}},
    {'1': 'LONG_TURBO', '2': 9, '3': {}},
    {'1': 'LITE_FAST', '2': 10, '3': {}},
    {'1': 'LITE_SLOW', '2': 11, '3': {}},
    {'1': 'NARROW_FAST', '2': 12, '3': {}},
    {'1': 'NARROW_SLOW', '2': 13, '3': {}},
    {'1': 'TINY_FAST', '2': 14, '3': {}},
    {'1': 'TINY_SLOW', '2': 15, '3': {}},
    {'1': 'MEDIUM_TURBO', '2': 16, '3': {}},
  ],
};

@$core.Deprecated('Use configDescriptor instead')
const Config_LoRaConfig_FEM_LNA_Mode$json = {
  '1': 'FEM_LNA_Mode',
  '2': [
    {'1': 'DISABLED', '2': 0},
    {'1': 'ENABLED', '2': 1},
    {'1': 'NOT_PRESENT', '2': 2},
    {'1': 'AUTO', '2': 3},
  ],
};

@$core.Deprecated('Use configDescriptor instead')
const Config_BluetoothConfig$json = {
  '1': 'BluetoothConfig',
  '2': [
    {'1': 'enabled', '3': 1, '4': 1, '5': 8, '8': {}, '10': 'enabled'},
    {
      '1': 'mode',
      '3': 2,
      '4': 1,
      '5': 14,
      '6': '.meshtastic.Config.BluetoothConfig.PairingMode',
      '8': {},
      '10': 'mode'
    },
    {'1': 'fixed_pin', '3': 3, '4': 1, '5': 13, '8': {}, '10': 'fixedPin'},
  ],
  '4': [Config_BluetoothConfig_PairingMode$json],
};

@$core.Deprecated('Use configDescriptor instead')
const Config_BluetoothConfig_PairingMode$json = {
  '1': 'PairingMode',
  '2': [
    {'1': 'RANDOM_PIN', '2': 0, '3': {}},
    {'1': 'FIXED_PIN', '2': 1, '3': {}},
    {'1': 'NO_PIN', '2': 2, '3': {}},
  ],
};

@$core.Deprecated('Use configDescriptor instead')
const Config_SecurityConfig$json = {
  '1': 'SecurityConfig',
  '2': [
    {'1': 'public_key', '3': 1, '4': 1, '5': 12, '8': {}, '10': 'publicKey'},
    {'1': 'private_key', '3': 2, '4': 1, '5': 12, '8': {}, '10': 'privateKey'},
    {'1': 'admin_key', '3': 3, '4': 3, '5': 12, '8': {}, '10': 'adminKey'},
    {'1': 'is_managed', '3': 4, '4': 1, '5': 8, '8': {}, '10': 'isManaged'},
    {
      '1': 'serial_enabled',
      '3': 5,
      '4': 1,
      '5': 8,
      '8': {},
      '10': 'serialEnabled'
    },
    {
      '1': 'debug_log_api_enabled',
      '3': 6,
      '4': 1,
      '5': 8,
      '8': {},
      '10': 'debugLogApiEnabled'
    },
    {
      '1': 'admin_channel_enabled',
      '3': 8,
      '4': 1,
      '5': 8,
      '10': 'adminChannelEnabled'
    },
    {
      '1': 'packet_signature_policy',
      '3': 9,
      '4': 1,
      '5': 14,
      '6': '.meshtastic.Config.SecurityConfig.PacketSignaturePolicy',
      '8': {},
      '10': 'packetSignaturePolicy'
    },
  ],
  '4': [Config_SecurityConfig_PacketSignaturePolicy$json],
};

@$core.Deprecated('Use configDescriptor instead')
const Config_SecurityConfig_PacketSignaturePolicy$json = {
  '1': 'PacketSignaturePolicy',
  '2': [
    {'1': 'PACKET_SIGNATURE_POLICY_COMPATIBLE', '2': 0, '3': {}},
    {'1': 'PACKET_SIGNATURE_POLICY_BALANCED', '2': 1, '3': {}},
    {'1': 'PACKET_SIGNATURE_POLICY_STRICT', '2': 2, '3': {}},
  ],
};

@$core.Deprecated('Use configDescriptor instead')
const Config_SessionkeyConfig$json = {
  '1': 'SessionkeyConfig',
};

/// Descriptor for `Config`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List configDescriptor = $convert.base64Decode(
    'CgZDb25maWcSOQoGZGV2aWNlGAEgASgLMh8ubWVzaHRhc3RpYy5Db25maWcuRGV2aWNlQ29uZm'
    'lnSABSBmRldmljZRI/Cghwb3NpdGlvbhgCIAEoCzIhLm1lc2h0YXN0aWMuQ29uZmlnLlBvc2l0'
    'aW9uQ29uZmlnSABSCHBvc2l0aW9uEjYKBXBvd2VyGAMgASgLMh4ubWVzaHRhc3RpYy5Db25maW'
    'cuUG93ZXJDb25maWdIAFIFcG93ZXISPAoHbmV0d29yaxgEIAEoCzIgLm1lc2h0YXN0aWMuQ29u'
    'ZmlnLk5ldHdvcmtDb25maWdIAFIHbmV0d29yaxI8CgdkaXNwbGF5GAUgASgLMiAubWVzaHRhc3'
    'RpYy5Db25maWcuRGlzcGxheUNvbmZpZ0gAUgdkaXNwbGF5EjMKBGxvcmEYBiABKAsyHS5tZXNo'
    'dGFzdGljLkNvbmZpZy5Mb1JhQ29uZmlnSABSBGxvcmESQgoJYmx1ZXRvb3RoGAcgASgLMiIubW'
    'VzaHRhc3RpYy5Db25maWcuQmx1ZXRvb3RoQ29uZmlnSABSCWJsdWV0b290aBI/CghzZWN1cml0'
    'eRgIIAEoCzIhLm1lc2h0YXN0aWMuQ29uZmlnLlNlY3VyaXR5Q29uZmlnSABSCHNlY3VyaXR5Ek'
    'UKCnNlc3Npb25rZXkYCSABKAsyIy5tZXNodGFzdGljLkNvbmZpZy5TZXNzaW9ua2V5Q29uZmln'
    'SABSCnNlc3Npb25rZXkSOQoJZGV2aWNlX3VpGAogASgLMhoubWVzaHRhc3RpYy5EZXZpY2VVSU'
    'NvbmZpZ0gAUghkZXZpY2VVaRrBIAoMRGV2aWNlQ29uZmlnEksKBHJvbGUYASABKA4yJC5tZXNo'
    'dGFzdGljLkNvbmZpZy5EZXZpY2VDb25maWcuUm9sZUIRyvMYDToLRGV2aWNlIFJvbGVSBHJvbG'
    'USNAoOc2VyaWFsX2VuYWJsZWQYAiABKAhCDRgByvMYB1oFMi41LjBSDXNlcmlhbEVuYWJsZWQS'
    'gQEKC2J1dHRvbl9ncGlvGAQgASgNQmDK8xhcOgtCdXR0b24gR1BJT0JNR1BJTyBwaW4gZm9yIH'
    'RoZSB1c2VyIGJ1dHRvbiwgY2FuIGJlIHJlbWFwcGVkIG9uIGJvYXJkcyB3aXRoIG11bHRpcGxl'
    'IGJ1dHRvbnNSCmJ1dHRvbkdwaW8STwoLYnV6emVyX2dwaW8YBSABKA1CLsrzGCo6C0J1enplci'
    'BHUElPQhtHUElPIHBpbiBmb3IgdGhlIFBXTSBidXp6ZXJSCmJ1enplckdwaW8ScgoQcmVicm9h'
    'ZGNhc3RfbW9kZRgGIAEoDjIvLm1lc2h0YXN0aWMuQ29uZmlnLkRldmljZUNvbmZpZy5SZWJyb2'
    'FkY2FzdE1vZGVCFsrzGBI6EFJlYnJvYWRjYXN0IE1vZGVSD3JlYnJvYWRjYXN0TW9kZRKxAQoY'
    'bm9kZV9pbmZvX2Jyb2FkY2FzdF9zZWNzGAcgASgNQnjK8xh0GQAAAAAAIKxAKgFzOhxOb2RlIE'
    'luZm8gQnJvYWRjYXN0IEludGVydmFsQkhIb3cgb2Z0ZW4gbm9kZSBpbmZvcm1hdGlvbiBpcyBz'
    'ZW50LiBEZWZhdWx0cyB0byAzIGhvdXJzLCBtaW5pbXVtIDEgaG91ci5SFW5vZGVJbmZvQnJvYW'
    'RjYXN0U2VjcxKcAQoaZG91YmxlX3RhcF9hc19idXR0b25fcHJlc3MYCCABKAhCYMrzGFw6FERv'
    'dWJsZSBUYXAgYXMgQnV0dG9uQkRUcmVhdCBkb3VibGUgdGFwIG9uIHN1cHBvcnRlZCBhY2NlbG'
    'Vyb21ldGVycyBhcyBhIHVzZXIgYnV0dG9uIHByZXNzLlIWZG91YmxlVGFwQXNCdXR0b25QcmVz'
    'cxIsCgppc19tYW5hZ2VkGAkgASgIQg0YAcrzGAdaBTIuNS4wUglpc01hbmFnZWQSfQoUZGlzYW'
    'JsZV90cmlwbGVfY2xpY2sYCiABKAhCS8rzGEc6FERpc2FibGUgVHJpcGxlIENsaWNrQi9EaXNh'
    'YmxlcyB0aGUgdXNlciBidXR0b24gdHJpcGxlLXByZXNzIHNob3J0Y3V0LlISZGlzYWJsZVRyaX'
    'BsZUNsaWNrEkcKBXR6ZGVmGAsgASgJQjHK8xgtOglUaW1lIFpvbmVCIFBPU0lYIHRpbWV6b25l'
    'IGRlZmluaXRpb24gc3RyaW5nUgV0emRlZhLbAQoWbGVkX2hlYXJ0YmVhdF9kaXNhYmxlZBgMIA'
    'EoCEKkAcrzGJ8BOhVEaXNhYmxlIExFRCBIZWFydGJlYXRChQFUdXJucyBvZmYgdGhlIGJsaW5r'
    'aW5nIExFRCBvbiB0aGUgZGV2aWNlLiBPbiBtb3N0IGRldmljZXMgdGhpcyBpcyBvbmUgb2YgdX'
    'AgdG8gNCBMRURzOyB0aGUgY2hhcmdlciBhbmQgR1BTIExFRHMgYXJlIG5vdCBjb250cm9sbGFi'
    'bGUuUhRsZWRIZWFydGJlYXREaXNhYmxlZBJYCgtidXp6ZXJfbW9kZRgNIAEoDjIqLm1lc2h0YX'
    'N0aWMuQ29uZmlnLkRldmljZUNvbmZpZy5CdXp6ZXJNb2RlQgvK8xgHUgUyLjcuMFIKYnV6emVy'
    'TW9kZSL/CwoEUm9sZRJHCgZDTElFTlQQABo7yvMYNzoGQ2xpZW50Qi1BcHAgY29ubmVjdGVkIG'
    '9yIHN0YW5kYWxvbmUgbWVzc2FnaW5nIGRldmljZS4SXAoLQ0xJRU5UX01VVEUQARpLyvMYRzoL'
    'Q2xpZW50IE11dGVCOERldmljZSB0aGF0IGRvZXMgbm90IGZvcndhcmQgcGFja2V0cyBmcm9tIG'
    '90aGVyIGRldmljZXMuEq4BCgZST1VURVIQAhqhAcrzGJwBOgZSb3V0ZXJCkQFJbmZyYXN0cnVj'
    'dHVyZSBub2RlIG9uIGEgdG93ZXIgb3IgbW91bnRhaW4gdG9wIG9ubHkuIE5vdCB0byBiZSB1c2'
    'VkIGZvciByb29mcyBvciBtb2JpbGUgbm9kZXMuIE5lZWRzIGV4Y2VwdGlvbmFsIGNvdmVyYWdl'
    'LiBWaXNpYmxlIGluIE5vZGVzIGxpc3QuEjAKDVJPVVRFUl9DTElFTlQQAxodCAHK8xgXOg1Sb3'
    'V0ZXIgQ2xpZW50WgYyLjMuMTUSuwEKCFJFUEVBVEVSEAQarAEIAcrzGKUBOghSZXBlYXRlckKQ'
    'AURlcHJlY2F0ZWQgaW5mcmFzdHJ1Y3R1cmUgcm9sZSB0aGF0IGNyZWF0ZXMgZ2FwcyBpbiB0aG'
    'UgbWVzaCByZWJyb2FkY2FzdCBjaGFpbi4gU3dpdGNoIHRoaXMgbm9kZSB0byBhIFJvdXRlci1i'
    'YXNlZCByb2xlIChSb3V0ZXIgb3IgUm91dGVyIExhdGUpLloGMi43LjExEkgKB1RSQUNLRVIQBR'
    'o7yvMYNzoHVHJhY2tlckIsQnJvYWRjYXN0cyBHUFMgcG9zaXRpb24gcGFja2V0cyBhcyBwcmlv'
    'cml0eS4SQwoGU0VOU09SEAYaN8rzGDM6BlNlbnNvckIpQnJvYWRjYXN0cyB0ZWxlbWV0cnkgcG'
    'Fja2V0cyBhcyBwcmlvcml0eS4SWAoDVEFLEAcaT8rzGEs6A1RBS0JET3B0aW1pemVkIGZvciBB'
    'VEFLIHN5c3RlbSBjb21tdW5pY2F0aW9uLCByZWR1Y2VzIHJvdXRpbmUgYnJvYWRjYXN0cy4Saw'
    'oNQ0xJRU5UX0hJRERFThAIGljK8xhUOg1DbGllbnQgSGlkZGVuQkNEZXZpY2UgdGhhdCBvbmx5'
    'IGJyb2FkY2FzdHMgYXMgbmVlZGVkIGZvciBzdGVhbHRoIG9yIHBvd2VyIHNhdmluZ3MuEoUBCg'
    '5MT1NUX0FORF9GT1VORBAJGnHK8xhtOg5Mb3N0IGFuZCBGb3VuZEJbQnJvYWRjYXN0cyBsb2Nh'
    'dGlvbiBhcyBtZXNzYWdlIHRvIGRlZmF1bHQgY2hhbm5lbCByZWd1bGFybHkgdG8gYXNzaXN0IH'
    'dpdGggZGV2aWNlIHJlY292ZXJ5LhJoCgtUQUtfVFJBQ0tFUhAKGlfK8xhTOgtUQUsgVHJhY2tl'
    'ckJERW5hYmxlcyBhdXRvbWF0aWMgVEFLIFBMSSBicm9hZGNhc3RzIGFuZCByZWR1Y2VzIHJvdX'
    'RpbmUgYnJvYWRjYXN0cy4SvAEKC1JPVVRFUl9MQVRFEAsaqgHK8xilAToLUm91dGVyIExhdGVC'
    'lQFJbmZyYXN0cnVjdHVyZSBub2RlIHRoYXQgYWx3YXlzIHJlYnJvYWRjYXN0cyBwYWNrZXRzIG'
    '9uY2UgYnV0IG9ubHkgYWZ0ZXIgYWxsIG90aGVyIG1vZGVzLiBWaXNpYmxlIGluIE5vZGVzIGxp'
    'c3QuIE5vdCBhIGdvb2QgY2hvaWNlIGZvciByb29mdG9wIG5vZGVzLhKnAQoLQ0xJRU5UX0JBU0'
    'UQDBqVAcrzGJABOgtDbGllbnQgQmFzZUKAAVJvb2Z0b3Agb3IgYXR0aWMgbm9kZSB0aGF0IHJl'
    'YnJvYWRjYXN0cyBsaWtlIFJvdXRlciBMYXRlIGZvciBwYWNrZXRzIGZyb20gb3IgdG8gZmF2b3'
    'JpdGVkIG5vZGVzLCBhbmQgbGlrZSBDbGllbnQgZm9yIGFsbCBvdGhlcnMuIvYICg9SZWJyb2Fk'
    'Y2FzdE1vZGUSjAEKA0FMTBAAGoIByvMYfjoDQWxsQndSZWJyb2FkY2FzdCBhbnkgb2JzZXJ2ZW'
    'QgbWVzc2FnZSwgaWYgaXQgd2FzIG9uIG91ciBwcml2YXRlIGNoYW5uZWwgb3IgZnJvbSBhbm90'
    'aGVyIGNoYW5uZWwgd2l0aCB0aGUgc2FtZSBMb1JhIHNldHRpbmdzLhKaAQoRQUxMX1NLSVBfRE'
    'VDT0RJTkcQARqCAcrzGH46EUFsbCBTa2lwIERlY29kaW5nQmlCZWhhdmVzIGFzIEFsbC4gU2tp'
    'cHBpbmcgcGFja2V0IGRlY29kaW5nIGFwcGxpZWQgb25seSB0byB0aGUgUmVwZWF0ZXIgcm9sZS'
    'wgd2hpY2ggaXMgbm8gbG9uZ2VyIHN1cHBvcnRlZC4SzwEKCkxPQ0FMX09OTFkQAhq+AcrzGLkB'
    'OgpMb2NhbCBPbmx5QqoBSWdub3JlcyBvYnNlcnZlZCBtZXNzYWdlcyBmcm9tIGZvcmVpZ24gbW'
    'VzaGVzIHRoYXQgYXJlIG9wZW4gb3IgdGhvc2Ugd2hpY2ggaXQgY2Fubm90IGRlY3J5cHQuIE9u'
    'bHkgcmVicm9hZGNhc3RzIG1lc3NhZ2VzIG9uIHRoZSBub2RlJ3MgbG9jYWwgcHJpbWFyeSAvIH'
    'NlY29uZGFyeSBjaGFubmVscy4SygEKCktOT1dOX09OTFkQAxq5AcrzGLQBOgpLbm93biBPbmx5'
    'QqUBSWdub3JlcyBvYnNlcnZlZCBtZXNzYWdlcyBmcm9tIGZvcmVpZ24gbWVzaGVzIGxpa2UgTG'
    '9jYWwgT25seSwgYnV0IHRha2VzIGl0IGEgc3RlcCBmdXJ0aGVyIGJ5IGFsc28gaWdub3Jpbmcg'
    'bWVzc2FnZXMgZnJvbSBub2RlcyBub3QgYWxyZWFkeSBpbiB0aGUgbm9kZSdzIGtub3duIGxpc3'
    'QuEnwKBE5PTkUQBBpyyvMYbjoETm9uZUJmSW5oaWJpdHMgYWxsIHJlYnJvYWRjYXN0cywgbGlr'
    'ZSB0aGUgQ2xpZW50IE11dGUgcm9sZS4gTm90IGFsbG93ZWQgb24gdGhlIFJvdXRlciBhbmQgUm'
    '91dGVyIExhdGUgcm9sZXMuEpkCChJDT1JFX1BPUlROVU1TX09OTFkQBRqAAsrzGPsBOhJDb3Jl'
    'IFBvcnRudW1zIE9ubHlC5AFJZ25vcmVzIHBhY2tldHMgb24gbm9uLWNvcmUgcG9ydG51bXMgc3'
    'VjaCBhcyBSYW5nZSBUZXN0LCBQQVggQ291bnRlciBhbmQgQVRBSywgYW5kIGRvZXMgbm90IHJl'
    'YnJvYWRjYXN0IHRoZW0uIENvcmUgcG9ydG51bXMgaW5jbHVkZSBUZXh0LCBQb3NpdGlvbiwgTm'
    '9kZUluZm8sIFRlbGVtZXRyeSwgUm91dGluZywgQWRtaW4sIFdheXBvaW50LCBUcmFjZXJvdXRl'
    'IGFuZCBTdG9yZSBhbmQgRm9yd2FyZC4iaQoKQnV6emVyTW9kZRIPCgtBTExfRU5BQkxFRBAAEg'
    'wKCERJU0FCTEVEEAESFgoSTk9USUZJQ0FUSU9OU19PTkxZEAISDwoLU1lTVEVNX09OTFkQAxIT'
    'Cg9ESVJFQ1RfTVNHX09OTFkQBBqcEQoOUG9zaXRpb25Db25maWcSkAEKF3Bvc2l0aW9uX2Jyb2'
    'FkY2FzdF9zZWNzGAEgASgNQljK8xhUKgFzOhJCcm9hZGNhc3QgSW50ZXJ2YWxCO1RoZSBsb25n'
    'ZXN0IGEgbm9kZSB3aWxsIGdvIHdpdGhvdXQgYnJvYWRjYXN0aW5nIGEgcG9zaXRpb24uUhVwb3'
    'NpdGlvbkJyb2FkY2FzdFNlY3MSXQogcG9zaXRpb25fYnJvYWRjYXN0X3NtYXJ0X2VuYWJsZWQY'
    'AiABKAhCFMrzGBA6DlNtYXJ0IFBvc2l0aW9uUh1wb3NpdGlvbkJyb2FkY2FzdFNtYXJ0RW5hYm'
    'xlZBLBAQoOZml4ZWRfcG9zaXRpb24YAyABKAhCmQHK8xiUAToORml4ZWQgUG9zaXRpb25CgQFU'
    'aGUgbGFzdCBrbm93biBsYXRpdHVkZSwgbG9uZ2l0dWRlIGFuZCBhbHRpdHVkZSBhcmUgYnJvYW'
    'RjYXN0IG92ZXIgdGhlIG1lc2ggb24gdGhlIHBvc2l0aW9uIGludGVydmFsLCByYXRoZXIgdGhh'
    'biBhIGxpdmUgR1BTIGZpeC5SDWZpeGVkUG9zaXRpb24SLwoLZ3BzX2VuYWJsZWQYBCABKAhCDh'
    'gByvMYCFoGMi4yLjIxUgpncHNFbmFibGVkEnEKE2dwc191cGRhdGVfaW50ZXJ2YWwYBSABKA1C'
    'QcrzGD0qAXM6D1VwZGF0ZSBJbnRlcnZhbEInSG93IG9mdGVuIHRvIHRyeSB0byBnZXQgYSBHUF'
    'MgcG9zaXRpb24uUhFncHNVcGRhdGVJbnRlcnZhbBI4ChBncHNfYXR0ZW1wdF90aW1lGAYgASgN'
    'Qg4YAcrzGAhaBjIuMi4xOFIOZ3BzQXR0ZW1wdFRpbWUSeQoOcG9zaXRpb25fZmxhZ3MYByABKA'
    '1CUsrzGE46DlBvc2l0aW9uIEZsYWdzQjxPcHRpb25hbCBmaWVsZHMgdG8gaW5jbHVkZSB3aGVu'
    'IGFzc2VtYmxpbmcgcG9zaXRpb24gbWVzc2FnZXNSDXBvc2l0aW9uRmxhZ3MSRgoHcnhfZ3Bpbx'
    'gIIAEoDUItyvMYKQgBOhBHUFMgUmVjZWl2ZSBHUElPQhNHUElPIHBpbiBmb3IgR1BTIFJYUgZy'
    'eEdwaW8SRwoHdHhfZ3BpbxgJIAEoDUIuyvMYKggBOhFHUFMgVHJhbnNtaXQgR1BJT0ITR1BJTy'
    'BwaW4gZm9yIEdQUyBUWFIGdHhHcGlvErMBCiBicm9hZGNhc3Rfc21hcnRfbWluaW11bV9kaXN0'
    'YW5jZRgKIAEoDUJqyvMYZioBbToQTWluaW11bSBEaXN0YW5jZUJPVGhlIG1pbmltdW0gY2hhbm'
    'dlIGluIGRpc3RhbmNlIGJlZm9yZSBhIHNtYXJ0IHBvc2l0aW9uIGJyb2FkY2FzdCBpcyBjb25z'
    'aWRlcmVkLlIdYnJvYWRjYXN0U21hcnRNaW5pbXVtRGlzdGFuY2USwwEKJWJyb2FkY2FzdF9zbW'
    'FydF9taW5pbXVtX2ludGVydmFsX3NlY3MYCyABKA1CccrzGG0qAXM6EE1pbmltdW0gSW50ZXJ2'
    'YWxCVlRoZSBzaG9ydGVzdCBpbnRlcnZhbCBiZXR3ZWVuIHBvc2l0aW9uIHVwZGF0ZXMgb25jZS'
    'B0aGUgbWluaW11bSBkaXN0YW5jZSBoYXMgYmVlbiBtZXQuUiFicm9hZGNhc3RTbWFydE1pbmlt'
    'dW1JbnRlcnZhbFNlY3MSUAoLZ3BzX2VuX2dwaW8YDCABKA1CMMrzGCwIAToPR1BTIEVuYWJsZS'
    'BHUElPQhdHUElPIHBpbiBmb3IgR1BTIGVuYWJsZVIJZ3BzRW5HcGlvElQKCGdwc19tb2RlGA0g'
    'ASgOMikubWVzaHRhc3RpYy5Db25maWcuUG9zaXRpb25Db25maWcuR3BzTW9kZUIOyvMYCjoIR1'
    'BTIE1vZGVSB2dwc01vZGUi3AQKDVBvc2l0aW9uRmxhZ3MSCQoFVU5TRVQQABJjCghBTFRJVFVE'
    'RRABGlXK8xhROghBbHRpdHVkZUJFSW5jbHVkZSBhbiBhbHRpdHVkZSB2YWx1ZSBpbiBwb3NpdG'
    'lvbiByZXBvcnRzLCB3aGVuIG9uZSBpcyBhdmFpbGFibGUuEjIKDEFMVElUVURFX01TTBACGiDK'
    '8xgcOhpBbHRpdHVkZSBpcyBNZWFuIFNlYSBMZXZlbBI5ChJHRU9JREFMX1NFUEFSQVRJT04QBB'
    'ohyvMYHTobQWx0aXR1ZGUgR2VvaWRhbCBTZXBhcmF0aW9uElUKA0RPUBAIGkzK8xhIOgNET1BC'
    'QUluY2x1ZGUgdGhlIGRpbHV0aW9uIG9mIHByZWNpc2lvbiB2YWx1ZS4gUERPUCBpcyB1c2VkIG'
    'J5IGRlZmF1bHQuEmAKBUhWRE9QEBAaVcrzGFE6C0hET1AgLyBWRE9QQkJJZiBET1AgaXMgc2V0'
    'LCBzZW5kIHNlcGFyYXRlIEhET1AgYW5kIFZET1AgdmFsdWVzIGluc3RlYWQgb2YgUERPUC4SKQ'
    'oJU0FUSU5WSUVXECAaGsrzGBY6FE51bWJlciBvZiBzYXRlbGxpdGVzEiEKBlNFUV9OTxBAGhXK'
    '8xgROg9TZXF1ZW5jZSBudW1iZXISHwoJVElNRVNUQU1QEIABGg/K8xgLOglUaW1lc3RhbXASIw'
    'oHSEVBRElORxCAAhoVyvMYEToPVmVoaWNsZSBoZWFkaW5nEh8KBVNQRUVEEIAEGhPK8xgPOg1W'
    'ZWhpY2xlIHNwZWVkImcKB0dwc01vZGUSHAoIRElTQUJMRUQQABoOyvMYCjoIRGlzYWJsZWQSGg'
    'oHRU5BQkxFRBABGg3K8xgJOgdFbmFibGVkEiIKC05PVF9QUkVTRU5UEAIaEcrzGA06C05vdCBQ'
    'cmVzZW50GrgMCgtQb3dlckNvbmZpZxKkAgoPaXNfcG93ZXJfc2F2aW5nGAEgASgIQvsByvMY9g'
    'E6DFBvd2VyIFNhdmluZ0LlAVdpbGwgc2xlZXAgZXZlcnl0aGluZyBhcyBtdWNoIGFzIHBvc3Np'
    'YmxlLCBmb3IgdGhlIFRyYWNrZXIgYW5kIFNlbnNvciByb2xlcyB0aGlzIGFsc28gaW5jbHVkZX'
    'MgdGhlIExvUmEgcmFkaW8uIERvbid0IHVzZSB0aGlzIHNldHRpbmcgaWYgeW91IHdhbnQgdG8g'
    'dXNlIHlvdXIgZGV2aWNlIHdpdGggdGhlIHBob25lIGFwcHMgb3IgYXJlIHVzaW5nIGEgZGV2aW'
    'NlIHdpdGhvdXQgYSB1c2VyIGJ1dHRvbi5SDWlzUG93ZXJTYXZpbmcS6QEKHm9uX2JhdHRlcnlf'
    'c2h1dGRvd25fYWZ0ZXJfc2VjcxgCIAEoDUKkAcrzGJ8BKgFzOhZTaHV0ZG93biBvbiBQb3dlci'
    'BMb3NzQoEBSG93IGxvbmcgYWZ0ZXIgZXh0ZXJuYWwgcG93ZXIgaXMgcmVtb3ZlZCBiZWZvcmUg'
    'dGhlIGRldmljZSBwb3dlcnMgb2ZmLiBaZXJvIHRvIGRpc2FibGU7IHZhbHVlcyB1bmRlciAzMC'
    'BzZWNvbmRzIGFyZSByYWlzZWQgdG8gMzAuUhpvbkJhdHRlcnlTaHV0ZG93bkFmdGVyU2VjcxJK'
    'ChdhZGNfbXVsdGlwbGllcl9vdmVycmlkZRgDIAEoAkISyvMYDjoMQURDIE92ZXJyaWRlUhVhZG'
    'NNdWx0aXBsaWVyT3ZlcnJpZGUSVAoTd2FpdF9ibHVldG9vdGhfc2VjcxgEIAEoDUIkyvMYICoB'
    'czobV2FpdCBmb3IgQmx1ZXRvb3RoIER1cmF0aW9uUhF3YWl0Qmx1ZXRvb3RoU2VjcxLJAQoIc2'
    'RzX3NlY3MYBiABKA1CrQHK8xioASoBczoZU3VwZXIgRGVlcCBTbGVlcCBEdXJhdGlvbkKHAUhv'
    'dyBsb25nIHRoZSByYWRpbyBzdGF5cyBpbiBzdXBlciBkZWVwIHNsZWVwIGJlZm9yZSB3YWtpbm'
    'csIHVubGVzcyB0aGUgYnV0dG9uIGlzIHByZXNzZWQuIFplcm8gbGVhdmVzIHRoZSBmaXJtd2Fy'
    'ZSBkZWZhdWx0IG9mIG9uZSB5ZWFyLlIHc2RzU2VjcxIXCgdsc19zZWNzGAcgASgNUgZsc1NlY3'
    'MSxwEKDW1pbl93YWtlX3NlY3MYCCABKA1CogHK8xidASoBczoRTWluaW11bSBXYWtlIFRpbWVC'
    'hAFIb3cgbG9uZyB0aGUgcmFkaW8gc3RheXMgYXdha2UgYWZ0ZXIgaGFuZGxpbmcgYSBwYWNrZX'
    'QgcmVjZWl2ZWQgZHVyaW5nIGxpZ2h0IHNsZWVwLiBaZXJvIGxlYXZlcyB0aGUgZmlybXdhcmUg'
    'ZGVmYXVsdCBvZiB0ZW4gc2Vjb25kcy5SC21pbldha2VTZWNzEp8BChpkZXZpY2VfYmF0dGVyeV'
    '9pbmFfYWRkcmVzcxgJIAEoDUJiyvMYXjobQmF0dGVyeSBJTkFfMlhYIEkyQyBBZGRyZXNzQj9J'
    'MkMgYWRkcmVzcyBvZiB0aGUgSU5BXzJYWCBzZW5zb3IgdXNlZCB0byByZWFkIGJhdHRlcnkgdm'
    '9sdGFnZS5SF2RldmljZUJhdHRlcnlJbmFBZGRyZXNzEvcBCgNvY3YYCiADKA1C5AHK8xjfARAB'
    'KgJtVjoVQmF0dGVyeSBWb2x0YWdlIEN1cnZlQowBUGVyLWNlbGwgYmF0dGVyeSB2b2x0YWdlcy'
    'BhdCAxMDAlLCA5MCUsIGFuZCBzbyBvbiBkb3duIHRvIDAlLCB1c2VkIHRvIGVzdGltYXRlIHRo'
    'ZSBjaGFyZ2UgbGV2ZWwuIExlYXZlIGVtcHR5IGZvciB0aGUgYm9hcmQncyBidWlsdC1pbiBjdX'
    'J2ZS5KMW9jdnxvcGVuIGNpcmN1aXQgdm9sdGFnZXxiYXR0ZXJ5fGNhbGlicmF0aW9ufGNlbGxS'
    'A29jdhIpChBwb3dlcm1vbl9lbmFibGVzGCAgASgEUg9wb3dlcm1vbkVuYWJsZXMaywsKDU5ldH'
    'dvcmtDb25maWcSdgoMd2lmaV9lbmFibGVkGAEgASgIQlPK8xhPOgxXaUZpIEVuYWJsZWRCP0Vu'
    'YWJsaW5nIFdpRmkgd2lsbCBkaXNhYmxlIHRoZSBCbHVldG9vdGggY29ubmVjdGlvbiB0byB0aG'
    'UgYXBwLlILd2lmaUVuYWJsZWQSSAoJd2lmaV9zc2lkGAMgASgJQivK8xgnOgRTU0lEQh9XaUZp'
    'IG5ldHdvcmsgbmFtZSB0byBjb25uZWN0IHRvUgh3aWZpU3NpZBJNCgh3aWZpX3BzaxgEIAEoCU'
    'IyyvMYLjoIUGFzc3dvcmRCIFdpRmkgcGFzc3dvcmQgZm9yIGF1dGhlbnRpY2F0aW9uaAFSB3dp'
    'ZmlQc2sSaAoKbnRwX3NlcnZlchgFIAEoCUJJyvMYRToKTlRQIFNlcnZlckI3TlRQIHNlcnZlci'
    'BhZGRyZXNzLiBEZWZhdWx0cyB0byBtZXNodGFzdGljLnBvb2wubnRwLm9yZ1IJbnRwU2VydmVy'
    'Eo0BCgtldGhfZW5hYmxlZBgGIAEoCEJsyvMYaDoQRXRoZXJuZXQgRW5hYmxlZEJUT24gRVNQMz'
    'IgYm9hcmRzLCBlbmFibGluZyBFdGhlcm5ldCB3aWxsIGRpc2FibGUgdGhlIEJsdWV0b290aCBj'
    'b25uZWN0aW9uIHRvIHRoZSBhcHAuUgpldGhFbmFibGVkEmMKDGFkZHJlc3NfbW9kZRgHIAEoDj'
    'IsLm1lc2h0YXN0aWMuQ29uZmlnLk5ldHdvcmtDb25maWcuQWRkcmVzc01vZGVCEsrzGA46DEFk'
    'ZHJlc3MgTW9kZVILYWRkcmVzc01vZGUSTAoLaXB2NF9jb25maWcYCCABKAsyKy5tZXNodGFzdG'
    'ljLkNvbmZpZy5OZXR3b3JrQ29uZmlnLklwVjRDb25maWdSCmlwdjRDb25maWcSOwoOcnN5c2xv'
    'Z19zZXJ2ZXIYCSABKAlCFMrzGBA6DlJzeXNsb2cgU2VydmVyUg1yc3lzbG9nU2VydmVyEogBCh'
    'FlbmFibGVkX3Byb3RvY29scxgKIAEoDUJbyvMYVzoRRW5hYmxlZCBQcm90b2NvbHNCO0VuYWJs'
    'ZSBicm9hZGNhc3RpbmcgcGFja2V0cyB2aWEgVURQIG92ZXIgdGhlIGxvY2FsIG5ldHdvcmsuUg'
    'UyLjYuMFIQZW5hYmxlZFByb3RvY29scxIvCgxpcHY2X2VuYWJsZWQYCyABKAhCDMrzGAhSBjIu'
    'Ny4xNlILaXB2NkVuYWJsZWQS1wEKEndlYl9hbGxvd2VkX29yaWdpbhgMIAEoCUKoAcrzGKMBOh'
    'VBZGRpdGlvbmFsIHdlYiBvcmlnaW5CggFBbm90aGVyIHdlYnNpdGUgYWxsb3dlZCB0byBjb250'
    'cm9sIHRoaXMgbm9kZSBmcm9tIGEgYnJvd3NlciwgYmVzaWRlcyB0aGUgbWVzaHRhc3RpYy5vcm'
    'cgd2ViIGNsaWVudHMsIGUuZy4gaHR0cDovLzE5Mi4xNjguMS4xMDo4MDgwUgUyLjguNFIQd2Vi'
    'QWxsb3dlZE9yaWdpbhqSAQoKSXBWNENvbmZpZxIYCgJpcBgBIAEoB0IIyvMYBDoCSVBSAmlwEi'
    'cKB2dhdGV3YXkYAiABKAdCDcrzGAk6B0dhdGV3YXlSB2dhdGV3YXkSJAoGc3VibmV0GAMgASgH'
    'QgzK8xgIOgZTdWJuZXRSBnN1Ym5ldBIbCgNkbnMYBCABKAdCCcrzGAU6A0ROU1IDZG5zIj0KC0'
    'FkZHJlc3NNb2RlEhQKBERIQ1AQABoKyvMYBjoEREhDUBIYCgZTVEFUSUMQARoMyvMYCDoGU3Rh'
    'dGljIlUKDVByb3RvY29sRmxhZ3MSHAoMTk9fQlJPQURDQVNUEAAaCsrzGAY6BE5vbmUSJgoNVU'
    'RQX0JST0FEQ0FTVBABGhPK8xgPOg1VRFAgQnJvYWRjYXN0Gv4XCg1EaXNwbGF5Q29uZmlnEpcB'
    'Cg5zY3JlZW5fb25fc2VjcxgBIAEoDUJxyvMYbSoBczoNU2NyZWVuIG9uIGZvckJZSG93IGxvbm'
    'cgdGhlIHNjcmVlbiByZW1haW5zIG9uIGFmdGVyIHRoZSB1c2VyIGJ1dHRvbiBpcyBwcmVzc2Vk'
    'IG9yIG1lc3NhZ2VzIGFyZSByZWNlaXZlZC5SDHNjcmVlbk9uU2VjcxJtCgpncHNfZm9ybWF0GA'
    'IgASgOMj4ubWVzaHRhc3RpYy5Db25maWcuRGlzcGxheUNvbmZpZy5EZXByZWNhdGVkR3BzQ29v'
    'cmRpbmF0ZUZvcm1hdEIOGAHK8xgIWgYyLjcuMTBSCWdwc0Zvcm1hdBKmAQoZYXV0b19zY3JlZW'
    '5fY2Fyb3VzZWxfc2VjcxgDIAEoDUJryvMYZyoBczoRQ2Fyb3VzZWwgSW50ZXJ2YWxCT0F1dG9t'
    'YXRpY2FsbHkgbW92ZXMgdG8gdGhlIG5leHQgc2NyZWVuIHBhZ2UsIGxpa2UgYSBjYXJvdXNlbC'
    'wgb24gdGhpcyBpbnRlcnZhbC5SFmF1dG9TY3JlZW5DYXJvdXNlbFNlY3MSnwEKEWNvbXBhc3Nf'
    'bm9ydGhfdG9wGAQgASgIQnMYAcrzGG06EkFsd2F5cyBwb2ludCBub3J0aEJQVGhlIGNvbXBhc3'
    'MgaGVhZGluZyBvbiB0aGUgc2NyZWVuIG91dHNpZGUgb2YgdGhlIGNpcmNsZSB3aWxsIGFsd2F5'
    'cyBwb2ludCBub3J0aC5aBTIuNy4xUg9jb21wYXNzTm9ydGhUb3ASkQEKE2JlYXJpbmdzX3ZpZX'
    'dfcmFkYXIYDyABKAhCYcrzGF06ClJhZGFyIFZpZXdCT1Nob3cgbmVhcmJ5IG5vZGVzIG9uIGEg'
    'cmFkYXIgbWluaW1hcCBpbnN0ZWFkIG9mIHRoZSBiZWFyaW5ncyBhbmQgZGlzdGFuY2UgbGlzdC'
    '5SEWJlYXJpbmdzVmlld1JhZGFyEngKFHJhZGFyX2Zhdm9yaXRlc19vbmx5GBAgASgIQkbK8xhC'
    'OhRSYWRhciBGYXZvcml0ZXMgT25seUIqTGltaXQgdGhlIHJhZGFyIG1pbmltYXAgdG8gZmF2b3'
    'JpdGUgbm9kZXMuUhJyYWRhckZhdm9yaXRlc09ubHkSSgoLZmxpcF9zY3JlZW4YBSABKAhCKcrz'
    'GCU6C0ZsaXAgU2NyZWVuQhZGbGlwIHNjcmVlbiB2ZXJ0aWNhbGx5UgpmbGlwU2NyZWVuEnsKBX'
    'VuaXRzGAYgASgOMi0ubWVzaHRhc3RpYy5Db25maWcuRGlzcGxheUNvbmZpZy5EaXNwbGF5VW5p'
    'dHNCNsrzGDI6DURpc3BsYXkgVW5pdHNCIVVuaXRzIHNob3duIG9uIHRoZSBkZXZpY2Ugc2NyZW'
    'VuLlIFdW5pdHMSeQoEb2xlZBgHIAEoDjIpLm1lc2h0YXN0aWMuQ29uZmlnLkRpc3BsYXlDb25m'
    'aWcuT2xlZFR5cGVCOsrzGDY6CU9MRUQgVHlwZUIpT3ZlcnJpZGUgYXV0b21hdGljIE9MRUQgc2'
    'NyZWVuIGRldGVjdGlvbi5SBG9sZWQSgwEKC2Rpc3BsYXltb2RlGAggASgOMiwubWVzaHRhc3Rp'
    'Yy5Db25maWcuRGlzcGxheUNvbmZpZy5EaXNwbGF5TW9kZUIzyvMYLzoMRGlzcGxheSBNb2RlQh'
    '9PdmVycmlkZSBkZWZhdWx0IHNjcmVlbiBsYXlvdXQuUgtkaXNwbGF5bW9kZRJbCgxoZWFkaW5n'
    'X2JvbGQYCSABKAhCOMrzGDQ6DEJvbGQgSGVhZGluZ0IkQm9sZCB0aGUgaGVhZGluZyB0ZXh0IG'
    '9uIHRoZSBzY3JlZW4uUgtoZWFkaW5nQm9sZBKNAQoVd2FrZV9vbl90YXBfb3JfbW90aW9uGAog'
    'ASgIQlvK8xhXOhxXYWtlIFNjcmVlbiBvbiB0YXAgb3IgbW90aW9uQjdSZXF1aXJlcyB0aGF0IH'
    'RoZXJlIGJlIGFuIGFjY2VsZXJvbWV0ZXIgb24geW91ciBkZXZpY2UuUhF3YWtlT25UYXBPck1v'
    'dGlvbhLLAQoTY29tcGFzc19vcmllbnRhdGlvbhgLIAEoDjIzLm1lc2h0YXN0aWMuQ29uZmlnLk'
    'Rpc3BsYXlDb25maWcuQ29tcGFzc09yaWVudGF0aW9uQmXK8xhhOhNDb21wYXNzIE9yaWVudGF0'
    'aW9uQkpJbmRpY2F0ZXMgaG93IHRvIHJvdGF0ZSBvciBpbnZlcnQgdGhlIGNvbXBhc3Mgb3V0cH'
    'V0IGZvciBhY2N1cmF0ZSBkaXNwbGF5LlISY29tcGFzc09yaWVudGF0aW9uEmkKDXVzZV8xMmhf'
    'Y2xvY2sYDCABKAhCRcrzGEE6DTEyIEhvdXIgQ2xvY2tCKFNldHMgdGhlIHNjcmVlbiBjbG9jay'
    'Bmb3JtYXQgdG8gMTItaG91ci5SBjIuNS4yMlILdXNlMTJoQ2xvY2sSjQEKEnVzZV9sb25nX25v'
    'ZGVfbmFtZRgNIAEoCEJgyvMYXDoPTG9uZyBOb2RlIE5hbWVzQkFTaG93IGZ1bGwgbm9kZSBuYW'
    '1lcyBvbiB0aGUgZGV2aWNlIHNjcmVlbiBpbnN0ZWFkIG9mIHNob3J0IG5hbWVzLlIGMi43LjEz'
    'Ug91c2VMb25nTm9kZU5hbWUSgwEKFmVuYWJsZV9tZXNzYWdlX2J1YmJsZXMYDiABKAhCTcrzGE'
    'k6D01lc3NhZ2UgQnViYmxlc0IuRHJhdyBtZXNzYWdlcyBvbiB0aGUgZGV2aWNlIHNjcmVlbiBh'
    'cyBidWJibGVzLlIGMi43LjE5UhRlbmFibGVNZXNzYWdlQnViYmxlcyIrCh1EZXByZWNhdGVkR3'
    'BzQ29vcmRpbmF0ZUZvcm1hdBIKCgZVTlVTRUQQACJGCgxEaXNwbGF5VW5pdHMSGAoGTUVUUklD'
    'EAAaDMrzGAg6Bk1ldHJpYxIcCghJTVBFUklBTBABGg7K8xgKOghJbXBlcmlhbCLyAQoIT2xlZF'
    'R5cGUSKQoJT0xFRF9BVVRPEAAaGsrzGBY6FERldGVjdCBBdXRvbWF0aWNhbGx5Eh8KDE9MRURf'
    'U1NEMTMwNhABGg3K8xgJOgdTU0QxMzA2Eh0KC09MRURfU0gxMTA2EAIaDMrzGAg6BlNIMTEwNh'
    'IdCgtPTEVEX1NIMTEwNxADGgzK8xgIOgZTSDExMDcSLQoTT0xFRF9TSDExMDdfMTI4XzEyOBAE'
    'GhTK8xgQOg5TSDExMDcgMTI4eDEyOBItChNPTEVEX1NIMTEwN19ST1RBVEVEEAUaFMrzGBA6Dl'
    'NIMTEwNyBSb3RhdGVkItcBCgtEaXNwbGF5TW9kZRIvCgdERUZBVUxUEAAaIsrzGB46HERlZmF1'
    'bHQgMTI4eDY0IHNjcmVlbiBsYXlvdXQSMgoIVFdPQ09MT1IQARokyvMYIDoeT3B0aW1pemVkIG'
    'ZvciAyIGNvbG9yIGRpc3BsYXlzEjkKCElOVkVSVEVEEAIaK8rzGCc6JUludmVydGVkIHRvcCBi'
    'YXIgZm9yIDIgY29sb3IgZGlzcGxheXMSKAoFQ09MT1IQAxodyvMYGToXVEZUIEZ1bGwgQ29sb3'
    'IgRGlzcGxheXMiwAIKEkNvbXBhc3NPcmllbnRhdGlvbhIYCglERUdSRUVTXzAQABoJyvMYBToD'
    'MMKwEhoKCkRFR1JFRVNfOTAQARoKyvMYBjoEOTDCsBIcCgtERUdSRUVTXzE4MBACGgvK8xgHOg'
    'UxODDCsBIcCgtERUdSRUVTXzI3MBADGgvK8xgHOgUyNzDCsBIqChJERUdSRUVTXzBfSU5WRVJU'
    'RUQQBBoSyvMYDjoMMMKwIEludmVydGVkEiwKE0RFR1JFRVNfOTBfSU5WRVJURUQQBRoTyvMYDz'
    'oNOTDCsCBJbnZlcnRlZBIuChRERUdSRUVTXzE4MF9JTlZFUlRFRBAGGhTK8xgQOg4xODDCsCBJ'
    'bnZlcnRlZBIuChRERUdSRUVTXzI3MF9JTlZFUlRFRBAHGhTK8xgQOg4yNzDCsCBJbnZlcnRlZB'
    'rbIwoKTG9SYUNvbmZpZxKLAQoKdXNlX3ByZXNldBgBIAEoCEJsyvMYaDoKVXNlIFByZXNldEJa'
    'VXNlIHRoZSBtb2RlbSBwcmVzZXQgc2V0dGluZ3MgaW5zdGVhZCBvZiBhIG1hbnVhbCBiYW5kd2'
    'lkdGgsIHNwcmVhZCBmYWN0b3IgYW5kIGNvZGluZyByYXRlUgl1c2VQcmVzZXQSWwoMbW9kZW1f'
    'cHJlc2V0GAIgASgOMikubWVzaHRhc3RpYy5Db25maWcuTG9SYUNvbmZpZy5Nb2RlbVByZXNldE'
    'INyvMYCToHUHJlc2V0c1ILbW9kZW1QcmVzZXQSMgoJYmFuZHdpZHRoGAMgASgNQhTK8xgQKgNr'
    'SHo6CUJhbmR3aWR0aFIJYmFuZHdpZHRoEoMBCg1zcHJlYWRfZmFjdG9yGAQgASgNQl7K8xhaGQ'
    'AAAAAAABRAIQAAAAAAAChAOg1TcHJlYWQgRmFjdG9yQjdOdW1iZXIgb2YgY2hpcnBzIHBlciBz'
    'eW1ib2wsIGFzIDIgcmFpc2VkIHRvIHRoaXMgdmFsdWUuUgxzcHJlYWRGYWN0b3ISrwEKC2NvZG'
    'luZ19yYXRlGAUgASgNQo0ByvMYiAE6C0NvZGluZyBSYXRlQnlFcnJvci1jb3JyZWN0aW9uIHJl'
    'ZHVuZGFuY3ksIGFzIHRoZSBkZW5vbWluYXRvciBvZiA0L24uIEhpZ2hlciB2YWx1ZXMgc3Vydm'
    'l2ZSBub2lzaWVyIGxpbmtzIGJ1dCBtYWtlIGV2ZXJ5IHBhY2tldCBsb25nZXIuUgpjb2RpbmdS'
    'YXRlEikKEGZyZXF1ZW5jeV9vZmZzZXQYBiABKAJSD2ZyZXF1ZW5jeU9mZnNldBJ/CgZyZWdpb2'
    '4YByABKA4yKC5tZXNodGFzdGljLkNvbmZpZy5Mb1JhQ29uZmlnLlJlZ2lvbkNvZGVCPcrzGDk6'
    'BlJlZ2lvbkIvVGhlIHJlZ2lvbiB3aGVyZSB5b3Ugd2lsbCBiZSB1c2luZyB5b3VyIHJhZGlvcy'
    '5SBnJlZ2lvbhKnAQoJaG9wX2xpbWl0GAggASgNQokByvMYhAEZAAAAAAAAAAAhAAAAAAAAHEA6'
    'CUhvcCBMaW1pdEJJSG93IG1hbnkgdGltZXMgYSBtZXNzYWdlIG1heSBiZSByZXBlYXRlZCBiZW'
    'ZvcmUgaXQgc3RvcHMgYmVpbmcgZm9yd2FyZGVkLkoaaG9wc3x0dGx8cmFuZ2V8cmVicm9hZGNh'
    'c3RSCGhvcExpbWl0Eo8BCgp0eF9lbmFibGVkGAkgASgIQnDK8xhsOhBUcmFuc21pdCBFbmFibG'
    'VkQlhBbGxvdyB0aGUgTG9SYSByYWRpbyB0byB0cmFuc21pdC4gVHVybiBvZmYgd2hpbGUgaG90'
    'LXN3YXBwaW5nIGFudGVubmFzIG9yIGJlbmNoIHRlc3RpbmcuUgl0eEVuYWJsZWQS1wEKCHR4X3'
    'Bvd2VyGAogASgFQrsByvMYtgEZAAAAAAAAAAAhAAAAAAAAQkAqA2RCbToOVHJhbnNtaXQgUG93'
    'ZXJCeFJhZGlvIHRyYW5zbWl0IHBvd2VyLiBMZWF2ZSBhdCB6ZXJvIHRvIHVzZSB0aGUgaGlnaG'
    'VzdCBsZXZlbCBsZWdhbCBmb3IgdGhlIHJlZ2lvbiwgd2hpY2ggaXMgd2hhdCBtb3N0IHJhZGlv'
    'cyBzaG91bGQgdXNlLkoTdHh8cG93ZXJ8ZGJtfG91dHB1dFIHdHhQb3dlchLkAQoLY2hhbm5lbF'
    '9udW0YCyABKA1CwgHK8xi9AToORnJlcXVlbmN5IFNsb3RCqgFZb3VyIG5vZGUncyBvcGVyYXRp'
    'bmcgZnJlcXVlbmN5IGlzIGNhbGN1bGF0ZWQgYmFzZWQgb24gdGhlIHJlZ2lvbiwgbW9kZW0gcH'
    'Jlc2V0LCBhbmQgdGhpcyBmaWVsZC4gV2hlbiAwLCB0aGUgcmVnaW9uIHBpY2tzIHRoZSBzbG90'
    'LCB1c3VhbGx5IGZyb20gdGhlIHByaW1hcnkgY2hhbm5lbCBuYW1lLlIKY2hhbm5lbE51bRJJCh'
    'NvdmVycmlkZV9kdXR5X2N5Y2xlGAwgASgIQhnK8xgVOhNPdmVycmlkZSBEdXR5IEN5Y2xlUhFv'
    'dmVycmlkZUR1dHlDeWNsZRJ/ChZzeDEyNnhfcnhfYm9vc3RlZF9nYWluGA0gASgIQkrK8xhGOg'
    '9SWCBCb29zdGVkIEdhaW5CM0VuYWJsZSBSWCBib29zdGVkIGdhaW4gbW9kZSBvbiBTWDEyNngt'
    'YmFzZWQgcmFkaW9zLlITc3gxMjZ4UnhCb29zdGVkR2FpbhJMChJvdmVycmlkZV9mcmVxdWVuY3'
    'kYDiABKAJCHcrzGBkqA01IejoSRnJlcXVlbmN5IE92ZXJyaWRlUhFvdmVycmlkZUZyZXF1ZW5j'
    'eRI9Cg9wYV9mYW5fZGlzYWJsZWQYDyABKAhCFcrzGBE6D1BBIEZhbiBEaXNhYmxlZFINcGFGYW'
    '5EaXNhYmxlZBI+Cg9pZ25vcmVfaW5jb21pbmcYZyADKA1CFcrzGBE6D0lnbm9yZSBJbmNvbWlu'
    'Z1IOaWdub3JlSW5jb21pbmcShQEKC2lnbm9yZV9tcXR0GGggASgIQmTK8xhgOgtJZ25vcmUgTV'
    'FUVEJRSWdub3JlIHBhY2tldHMgcmVjZWl2ZWQgb3ZlciBMb1JhIHRoYXQgdHJhdmVsbGVkIHZp'
    'YSBNUVRUIGFueXdoZXJlIG9uIHRoZWlyIHBhdGguUgppZ25vcmVNcXR0EjsKEWNvbmZpZ19va1'
    '90b19tcXR0GGkgASgIQhDK8xgMOgpPSyB0byBNUVRUUg5jb25maWdPa1RvTXF0dBJaCgxmZW1f'
    'bG5hX21vZGUYaiABKA4yKi5tZXNodGFzdGljLkNvbmZpZy5Mb1JhQ29uZmlnLkZFTV9MTkFfTW'
    '9kZUIMyvMYCFIGMi43LjIwUgpmZW1MbmFNb2RlEiYKD3NlcmlhbF9oYWxfb25seRhrIAEoCFIN'
    'c2VyaWFsSGFsT25seRIpChB0cmFuc3BhcmVudF9tb2RlGGwgASgIUg90cmFuc3BhcmVudE1vZG'
    'UilgsKClJlZ2lvbkNvZGUSJAoFVU5TRVQQABoZyvMYFToTUGxlYXNlIHNldCBhIHJlZ2lvbhIb'
    'CgJVUxABGhPK8xgPOg1Vbml0ZWQgU3RhdGVzEicKBkVVXzQzMxACGhvK8xgXOhVFdXJvcGVhbi'
    'BVbmlvbiA0MzNNSHoSJwoGRVVfODY4EAMaG8rzGBc6FUV1cm9wZWFuIFVuaW9uIDg2OE1IehIT'
    'CgJDThAEGgvK8xgHOgVDaGluYRITCgJKUBAFGgvK8xgHOgVKYXBhbhIvCgNBTloQBhomyvMYIj'
    'ogQXVzdHJhbGlhIC8gQnJhemlsIC8gTmV3IFplYWxhbmQSEwoCS1IQBxoLyvMYBzoFS29yZWES'
    'FAoCVFcQCBoMyvMYCDoGVGFpd2FuEhQKAlJVEAkaDMrzGAg6BlJ1c3NpYRITCgJJThAKGgvK8x'
    'gHOgVJbmRpYRIkCgZOWl84NjUQCxoYyvMYFDoSTmV3IFplYWxhbmQgODY1TUh6EhYKAlRIEAwa'
    'DsrzGAo6CFRoYWlsYW5kEhoKB0xPUkFfMjQQDRoNyvMYCToHMi40IEdIehIgCgZVQV80MzMQDh'
    'oUyvMYEDoOVWtyYWluZSA0MzNNSHoSKQoGVUFfODY4EA8aHQgByvMYFzoOVWtyYWluZSA4NjhN'
    'SHpaBTIuOC4wEiEKBk1ZXzQzMxAQGhXK8xgROg9NYWxheXNpYSA0MzNNSHoSIQoGTVlfOTE5EB'
    'EaFcrzGBE6D01hbGF5c2lhIDkxOU1IehIiCgZTR185MjMQEhoWyvMYEjoQU2luZ2Fwb3JlIDky'
    'M01IehIkCgZQSF80MzMQExoYyvMYFDoSUGhpbGlwcGluZXMgNDMzTUh6EiQKBlBIXzg2OBAUGh'
    'jK8xgUOhJQaGlsaXBwaW5lcyA4NjhNSHoSJAoGUEhfOTE1EBUaGMrzGBQ6ElBoaWxpcHBpbmVz'
    'IDkxNU1IehIxCgdBTlpfNDMzEBYaJMrzGCA6HkF1c3RyYWxpYSAvIE5ldyBaZWFsYW5kIDQzM0'
    '1IehIjCgZLWl80MzMQFxoXyvMYEzoRS2F6YWtoc3RhbiA0MzNNSHoSIwoGS1pfODYzEBgaF8rz'
    'GBM6EUthemFraHN0YW4gODYzTUh6Eh4KBk5QXzg2NRAZGhLK8xgOOgxOZXBhbCA4NjVNSHoSHw'
    'oGQlJfOTAyEBoaE8rzGA86DUJyYXppbCA5MDJNSHoSLAoHSVRVMV8yTRAbGh/K8xgbOhlJVFUg'
    'UmVnaW9uIDEgLyBBbWF0ZXVyIDJtEiwKB0lUVTJfMk0QHBofyvMYGzoZSVRVIFJlZ2lvbiAyIC'
    '8gQW1hdGV1ciAybRInCgZFVV84NjYQHRobyvMYFzoVRXVyb3BlYW4gVW5pb24gODY2TUh6EicK'
    'BkVVXzg3NBAeGhvK8xgXOhVFdXJvcGVhbiBVbmlvbiA4NzRNSHoSJwoGRVVfOTE3EB8aG8rzGB'
    'c6FUV1cm9wZWFuIFVuaW9uIDkxN01IehIyCghFVV9OXzg2OBAgGiTK8xggOh5FdXJvcGVhbiBV'
    'bmlvbiA4NjhNSHogKE5hcnJvdykSLAoHSVRVM18yTRAhGh/K8xgbOhlJVFUgUmVnaW9uIDMgLy'
    'BBbWF0ZXVyIDJtEjAKCUlUVTFfNzBDTRAiGiHK8xgdOhtJVFUgUmVnaW9uIDEgLyBBbWF0ZXVy'
    'IDcwY20SMAoJSVRVMl83MENNECMaIcrzGB06G0lUVSBSZWdpb24gMiAvIEFtYXRldXIgNzBjbR'
    'IwCglJVFUzXzcwQ00QJBohyvMYHTobSVRVIFJlZ2lvbiAzIC8gQW1hdGV1ciA3MGNtEjIKCklU'
    'VTJfMTI1Q00QJRoiyvMYHjocSVRVIFJlZ2lvbiAyIC8gQW1hdGV1ciAxLjI1bSLgBQoLTW9kZW'
    '1QcmVzZXQSOAoJTE9OR19GQVNUEAAaKcrzGCU6EUxvbmcgUmFuZ2UgLSBGYXN0ShBsb25nZmFz'
    'dHxkZWZhdWx0EigKCUxPTkdfU0xPVxABGhkIAcrzGBM6EUxvbmcgUmFuZ2UgLSBTbG93EjkKDl'
    'ZFUllfTE9OR19TTE9XEAIaJQgByvMYHzoWVmVyeSBMb25nIFJhbmdlIC0gU2xvd1oFMi42LjUS'
    'KgoLTUVESVVNX1NMT1cQAxoZyvMYFToTTWVkaXVtIFJhbmdlIC0gU2xvdxIqCgtNRURJVU1fRk'
    'FTVBAEGhnK8xgVOhNNZWRpdW0gUmFuZ2UgLSBGYXN0EigKClNIT1JUX1NMT1cQBRoYyvMYFDoS'
    'U2hvcnQgUmFuZ2UgLSBTbG93EigKClNIT1JUX0ZBU1QQBhoYyvMYFDoSU2hvcnQgUmFuZ2UgLS'
    'BGYXN0Ei4KDUxPTkdfTU9ERVJBVEUQBxobyvMYFzoVTG9uZyBSYW5nZSAtIE1vZGVyYXRlEioK'
    'C1NIT1JUX1RVUkJPEAgaGcrzGBU6E1Nob3J0IFJhbmdlIC0gVHVyYm8SKAoKTE9OR19UVVJCTx'
    'AJGhjK8xgUOhJMb25nIFJhbmdlIC0gVHVyYm8SIAoJTElURV9GQVNUEAoaEcrzGA06C0xpdGUg'
    'LSBGYXN0EiAKCUxJVEVfU0xPVxALGhHK8xgNOgtMaXRlIC0gU2xvdxIkCgtOQVJST1dfRkFTVB'
    'AMGhPK8xgPOg1OYXJyb3cgLSBGYXN0EiQKC05BUlJPV19TTE9XEA0aE8rzGA86DU5hcnJvdyAt'
    'IFNsb3cSIAoJVElOWV9GQVNUEA4aEcrzGA06C1RpbnkgLSBGYXN0EiAKCVRJTllfU0xPVxAPGh'
    'HK8xgNOgtUaW55IC0gU2xvdxIsCgxNRURJVU1fVFVSQk8QEBoayvMYFjoUTWVkaXVtIFJhbmdl'
    'IC0gVHVyYm8iRAoMRkVNX0xOQV9Nb2RlEgwKCERJU0FCTEVEEAASCwoHRU5BQkxFRBABEg8KC0'
    '5PVF9QUkVTRU5UEAISCAoEQVVUTxADGs0DCg9CbHVldG9vdGhDb25maWcSUQoHZW5hYmxlZBgB'
    'IAEoCEI3yvMYMzoRQmx1ZXRvb3RoIEVuYWJsZWRCHkVuYWJsZSBCbHVldG9vdGggb24gdGhlIG'
    'RldmljZVIHZW5hYmxlZBJyCgRtb2RlGAIgASgOMi4ubWVzaHRhc3RpYy5Db25maWcuQmx1ZXRv'
    'b3RoQ29uZmlnLlBhaXJpbmdNb2RlQi7K8xgqOgxQYWlyaW5nIE1vZGVCGkJsdWV0b290aCBwYW'
    'lyaW5nIHN0cmF0ZWd5UgRtb2RlEnsKCWZpeGVkX3BpbhgDIAEoDUJeyvMYWjoJRml4ZWQgUGlu'
    'QktGaXhlZCBQSU4gZm9yIEJsdWV0b290aCBwYWlyaW5nLiBVc2VkIHdoZW4gcGFpcmluZyBtb2'
    'RlIGlzIHNldCB0byBmaXhlZCBQSU5oAVIIZml4ZWRQaW4idgoLUGFpcmluZ01vZGUSIAoKUkFO'
    'RE9NX1BJThAAGhDK8xgMOgpSYW5kb20gUElOEh4KCUZJWEVEX1BJThABGg/K8xgLOglGaXhlZC'
    'BQSU4SJQoGTk9fUElOEAIaGcrzGBU6E05vIFBJTiAoSnVzdCBXb3Jrcyka1AwKDlNlY3VyaXR5'
    'Q29uZmlnEqcBCgpwdWJsaWNfa2V5GAEgASgMQocByvMYggE6ClB1YmxpYyBLZXlCdEdlbmVyYX'
    'RlZCBmcm9tIHlvdXIgcHJpdmF0ZSBrZXkgYW5kIHNlbnQgb3V0IHRvIG90aGVyIG5vZGVzIG9u'
    'IHRoZSBtZXNoIHRvIGFsbG93IHRoZW0gdG8gY29tcHV0ZSBhIHNoYXJlZCBzZWNyZXQga2V5Ug'
    'lwdWJsaWNLZXkSZgoLcHJpdmF0ZV9rZXkYAiABKAxCRcrzGEE6C1ByaXZhdGUgS2V5QjBVc2Vk'
    'IHRvIGNyZWF0ZSBhIHNoYXJlZCBrZXkgd2l0aCBhIHJlbW90ZSBkZXZpY2VoAVIKcHJpdmF0ZU'
    'tleRJ3CglhZG1pbl9rZXkYAyADKAxCWsrzGFY6CUFkbWluIEtleUJJUHVibGljIGtleXMgKHVw'
    'IHRvIHRocmVlKSBhdXRob3JpemVkIHRvIHNlbmQgYWRtaW4gbWVzc2FnZXMgdG8gdGhpcyBub2'
    'RlLlIIYWRtaW5LZXkSrQEKCmlzX21hbmFnZWQYBCABKAhCjQHK8xiIAToOTWFuYWdlZCBEZXZp'
    'Y2VCdlNldHRpbmdzIGFyZSBjaGFuZ2VkIGJ5IGEgbWVzaCBhZG1pbmlzdHJhdG9yIHVzaW5nIG'
    'FuIGFkbWluIGtleSwgbm90IGZyb20gdGhlIGxvY2FsIGFwcC4gTmVlZHMgYXQgbGVhc3Qgb25l'
    'IGFkbWluIGtleS5SCWlzTWFuYWdlZBJgCg5zZXJpYWxfZW5hYmxlZBgFIAEoCEI5yvMYNToOU2'
    'VyaWFsIENvbnNvbGVCI1NlcmlhbCBDb25zb2xlIG92ZXIgdGhlIFN0cmVhbSBBUEkuUg1zZXJp'
    'YWxFbmFibGVkEqkBChVkZWJ1Z19sb2dfYXBpX2VuYWJsZWQYBiABKAhCdsrzGHI6CkRlYnVnIE'
    'xvZ3NCZE91dHB1dCBsaXZlIGRlYnVnIGxvZ2dpbmcgb3ZlciBzZXJpYWwsIHZpZXcgYW5kIGV4'
    'cG9ydCBwb3NpdGlvbi1yZWRhY3RlZCBkZXZpY2UgbG9ncyBvdmVyIEJsdWV0b290aC5SEmRlYn'
    'VnTG9nQXBpRW5hYmxlZBIyChVhZG1pbl9jaGFubmVsX2VuYWJsZWQYCCABKAhSE2FkbWluQ2hh'
    'bm5lbEVuYWJsZWQSfAoXcGFja2V0X3NpZ25hdHVyZV9wb2xpY3kYCSABKA4yNy5tZXNodGFzdG'
    'ljLkNvbmZpZy5TZWN1cml0eUNvbmZpZy5QYWNrZXRTaWduYXR1cmVQb2xpY3lCC8rzGAdSBTIu'
    'OC4wUhVwYWNrZXRTaWduYXR1cmVQb2xpY3kixgQKFVBhY2tldFNpZ25hdHVyZVBvbGljeRJ3Ci'
    'JQQUNLRVRfU0lHTkFUVVJFX1BPTElDWV9DT01QQVRJQkxFEAAaT8rzGEs6F0NvbXBhdGlibGUg'
    'LSBObyBTaWduaW5nQjBEb24ndCBzaWduIHBhY2tldHMsIGFuZCBhY2NlcHQgdW5zaWduZWQgcG'
    'Fja2V0cy4S4QEKIFBBQ0tFVF9TSUdOQVRVUkVfUE9MSUNZX0JBTEFOQ0VEEAEaugHK8xi1ATog'
    'QmFsYW5jZWQgLSBTaWduLCBBY2NlcHQgVW5zaWduZWRCkAFTaWduIGJyb2FkY2FzdHMsIGFuZC'
    'BhY2NlcHQgdW5zaWduZWQgcGFja2V0cy4gQXBwcyBzaG93IHdoaWNoIHBhY2tldHMgd2VyZSBz'
    'aWduZWQuIFJlY29tbWVuZGVkIG9ubHkgd2hlcmUgbm8gcmVsYXlzIHJ1biBmaXJtd2FyZSBvbG'
    'RlciB0aGFuIDIuOC4SzwEKHlBBQ0tFVF9TSUdOQVRVUkVfUE9MSUNZX1NUUklDVBACGqoByvMY'
    'pQE6G1N0cmljdCAtIFJlcXVpcmUgU2lnbmF0dXJlc0KFAVNpZ24gYnJvYWRjYXN0cywgYW5kIG'
    'Ryb3AgdW5zaWduZWQgcGFja2V0cy4gUEtJIGRpcmVjdCBtZXNzYWdlcywgQUVTLUNDTSBjaGFu'
    'bmVscywgYWNrcywgdHJhY2Vyb3V0ZXMgYW5kIGtleSB2ZXJpZmljYXRpb24gYXJlIGV4ZW1wdC'
    '4aEgoQU2Vzc2lvbmtleUNvbmZpZ0IRCg9wYXlsb2FkX3ZhcmlhbnQ=');
