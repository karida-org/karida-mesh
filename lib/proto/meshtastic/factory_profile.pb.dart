// This is a generated file - do not edit.
//
// Generated from meshtastic/factory_profile.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

import 'channel.pb.dart' as $0;
import 'config.pbenum.dart' as $1;
import 'factory_profile.pbenum.dart';
import 'mesh.pbenum.dart' as $2;

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

export 'factory_profile.pbenum.dart';

///
///  Device settings.
class FactoryProfile_ConfigDefaults_Device extends $pb.GeneratedMessage {
  factory FactoryProfile_ConfigDefaults_Device({
    $1.Config_DeviceConfig_Role? role,
    $1.Config_DeviceConfig_RebroadcastMode? rebroadcastMode,
    $core.int? nodeInfoBroadcastSecs,
    $core.String? tzdef,
  }) {
    final result = FactoryProfile_ConfigDefaults_Device._();
    if (role != null) result.role = role;
    if (rebroadcastMode != null) result.rebroadcastMode = rebroadcastMode;
    if (nodeInfoBroadcastSecs != null)
      result.nodeInfoBroadcastSecs = nodeInfoBroadcastSecs;
    if (tzdef != null) result.tzdef = tzdef;
    return result;
  }

  FactoryProfile_ConfigDefaults_Device._();

  factory FactoryProfile_ConfigDefaults_Device.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FactoryProfile_ConfigDefaults_Device()..mergeFromBuffer(data, registry);
  factory FactoryProfile_ConfigDefaults_Device.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FactoryProfile_ConfigDefaults_Device()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FactoryProfile.ConfigDefaults.Device',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'meshtastic'),
      createEmptyInstance: FactoryProfile_ConfigDefaults_Device.$_createMessage)
    ..aE<$1.Config_DeviceConfig_Role>(1, _omitFieldNames ? '' : 'role',
        enumValues: $1.Config_DeviceConfig_Role.values)
    ..aE<$1.Config_DeviceConfig_RebroadcastMode>(
        6, _omitFieldNames ? '' : 'rebroadcastMode',
        enumValues: $1.Config_DeviceConfig_RebroadcastMode.values)
    ..aI(7, _omitFieldNames ? '' : 'nodeInfoBroadcastSecs',
        fieldType: $pb.PbFieldType.OU3)
    ..aOS(11, _omitFieldNames ? '' : 'tzdef')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FactoryProfile_ConfigDefaults_Device clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FactoryProfile_ConfigDefaults_Device copyWith(
          void Function(FactoryProfile_ConfigDefaults_Device) updates) =>
      super.copyWith((message) =>
              updates(message as FactoryProfile_ConfigDefaults_Device))
          as FactoryProfile_ConfigDefaults_Device;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use FactoryProfile_ConfigDefaults_Device() / FactoryProfile_ConfigDefaults_Device.new instead')
  static FactoryProfile_ConfigDefaults_Device create() =>
      FactoryProfile_ConfigDefaults_Device._();
  static $pb.GeneratedMessage $_createMessage() =>
      FactoryProfile_ConfigDefaults_Device._();
  @$core.override
  FactoryProfile_ConfigDefaults_Device createEmptyInstance() =>
      FactoryProfile_ConfigDefaults_Device._();
  @$core.pragma('dart2js:noInline')
  static FactoryProfile_ConfigDefaults_Device getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<
              FactoryProfile_ConfigDefaults_Device>(
          FactoryProfile_ConfigDefaults_Device.$_createMessage);
  static FactoryProfile_ConfigDefaults_Device? _defaultInstance;

  ///
  ///  Role. ROUTER, ROUTER_LATE, LOST_AND_FOUND and the deprecated ROUTER_CLIENT and REPEATER
  ///  are refused.
  @$pb.TagNumber(1)
  $1.Config_DeviceConfig_Role get role => $_getN(0);
  @$pb.TagNumber(1)
  set role($1.Config_DeviceConfig_Role value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasRole() => $_has(0);
  @$pb.TagNumber(1)
  void clearRole() => $_clearField(1);

  ///
  ///  Rebroadcast mode. KNOWN_ONLY is refused: it drops messages from nodes the device hasn't
  ///  met, including those from its own app, and a newly flashed device has met nobody.
  @$pb.TagNumber(6)
  $1.Config_DeviceConfig_RebroadcastMode get rebroadcastMode => $_getN(1);
  @$pb.TagNumber(6)
  set rebroadcastMode($1.Config_DeviceConfig_RebroadcastMode value) =>
      $_setField(6, value);
  @$pb.TagNumber(6)
  $core.bool hasRebroadcastMode() => $_has(1);
  @$pb.TagNumber(6)
  void clearRebroadcastMode() => $_clearField(6);

  ///
  ///  NodeInfo broadcast interval in seconds: at least 3600, or 0 for the default.
  @$pb.TagNumber(7)
  $core.int get nodeInfoBroadcastSecs => $_getIZ(2);
  @$pb.TagNumber(7)
  set nodeInfoBroadcastSecs($core.int value) => $_setUnsignedInt32(2, value);
  @$pb.TagNumber(7)
  $core.bool hasNodeInfoBroadcastSecs() => $_has(2);
  @$pb.TagNumber(7)
  void clearNodeInfoBroadcastSecs() => $_clearField(7);

  ///
  ///  POSIX time zone string.
  @$pb.TagNumber(11)
  $core.String get tzdef => $_getSZ(3);
  @$pb.TagNumber(11)
  set tzdef($core.String value) => $_setString(3, value);
  @$pb.TagNumber(11)
  $core.bool hasTzdef() => $_has(3);
  @$pb.TagNumber(11)
  void clearTzdef() => $_clearField(11);
}

///
///  Position settings.
class FactoryProfile_ConfigDefaults_Position extends $pb.GeneratedMessage {
  factory FactoryProfile_ConfigDefaults_Position({
    $core.int? positionBroadcastSecs,
    $core.bool? positionBroadcastSmartEnabled,
    $1.Config_PositionConfig_GpsMode? gpsMode,
  }) {
    final result = FactoryProfile_ConfigDefaults_Position._();
    if (positionBroadcastSecs != null)
      result.positionBroadcastSecs = positionBroadcastSecs;
    if (positionBroadcastSmartEnabled != null)
      result.positionBroadcastSmartEnabled = positionBroadcastSmartEnabled;
    if (gpsMode != null) result.gpsMode = gpsMode;
    return result;
  }

  FactoryProfile_ConfigDefaults_Position._();

  factory FactoryProfile_ConfigDefaults_Position.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FactoryProfile_ConfigDefaults_Position()..mergeFromBuffer(data, registry);
  factory FactoryProfile_ConfigDefaults_Position.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FactoryProfile_ConfigDefaults_Position()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FactoryProfile.ConfigDefaults.Position',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'meshtastic'),
      createEmptyInstance:
          FactoryProfile_ConfigDefaults_Position.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'positionBroadcastSecs',
        fieldType: $pb.PbFieldType.OU3)
    ..aOB(2, _omitFieldNames ? '' : 'positionBroadcastSmartEnabled')
    ..aE<$1.Config_PositionConfig_GpsMode>(13, _omitFieldNames ? '' : 'gpsMode',
        enumValues: $1.Config_PositionConfig_GpsMode.values)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FactoryProfile_ConfigDefaults_Position clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FactoryProfile_ConfigDefaults_Position copyWith(
          void Function(FactoryProfile_ConfigDefaults_Position) updates) =>
      super.copyWith((message) =>
              updates(message as FactoryProfile_ConfigDefaults_Position))
          as FactoryProfile_ConfigDefaults_Position;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use FactoryProfile_ConfigDefaults_Position() / FactoryProfile_ConfigDefaults_Position.new instead')
  static FactoryProfile_ConfigDefaults_Position create() =>
      FactoryProfile_ConfigDefaults_Position._();
  static $pb.GeneratedMessage $_createMessage() =>
      FactoryProfile_ConfigDefaults_Position._();
  @$core.override
  FactoryProfile_ConfigDefaults_Position createEmptyInstance() =>
      FactoryProfile_ConfigDefaults_Position._();
  @$core.pragma('dart2js:noInline')
  static FactoryProfile_ConfigDefaults_Position getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<
              FactoryProfile_ConfigDefaults_Position>(
          FactoryProfile_ConfigDefaults_Position.$_createMessage);
  static FactoryProfile_ConfigDefaults_Position? _defaultInstance;

  ///
  ///  Position broadcast interval in seconds.
  @$pb.TagNumber(1)
  $core.int get positionBroadcastSecs => $_getIZ(0);
  @$pb.TagNumber(1)
  set positionBroadcastSecs($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPositionBroadcastSecs() => $_has(0);
  @$pb.TagNumber(1)
  void clearPositionBroadcastSecs() => $_clearField(1);

  ///
  ///  Smart position broadcasts.
  @$pb.TagNumber(2)
  $core.bool get positionBroadcastSmartEnabled => $_getBF(1);
  @$pb.TagNumber(2)
  set positionBroadcastSmartEnabled($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPositionBroadcastSmartEnabled() => $_has(1);
  @$pb.TagNumber(2)
  void clearPositionBroadcastSmartEnabled() => $_clearField(2);

  ///
  ///  GPS mode.
  @$pb.TagNumber(13)
  $1.Config_PositionConfig_GpsMode get gpsMode => $_getN(2);
  @$pb.TagNumber(13)
  set gpsMode($1.Config_PositionConfig_GpsMode value) => $_setField(13, value);
  @$pb.TagNumber(13)
  $core.bool hasGpsMode() => $_has(2);
  @$pb.TagNumber(13)
  void clearGpsMode() => $_clearField(13);
}

///
///  Network settings.
class FactoryProfile_ConfigDefaults_Network extends $pb.GeneratedMessage {
  factory FactoryProfile_ConfigDefaults_Network({
    $core.bool? wifiEnabled,
    $core.String? wifiSsid,
    $core.String? wifiPsk,
  }) {
    final result = FactoryProfile_ConfigDefaults_Network._();
    if (wifiEnabled != null) result.wifiEnabled = wifiEnabled;
    if (wifiSsid != null) result.wifiSsid = wifiSsid;
    if (wifiPsk != null) result.wifiPsk = wifiPsk;
    return result;
  }

  FactoryProfile_ConfigDefaults_Network._();

  factory FactoryProfile_ConfigDefaults_Network.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FactoryProfile_ConfigDefaults_Network()..mergeFromBuffer(data, registry);
  factory FactoryProfile_ConfigDefaults_Network.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FactoryProfile_ConfigDefaults_Network()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FactoryProfile.ConfigDefaults.Network',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'meshtastic'),
      createEmptyInstance:
          FactoryProfile_ConfigDefaults_Network.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'wifiEnabled')
    ..aOS(3, _omitFieldNames ? '' : 'wifiSsid')
    ..aOS(4, _omitFieldNames ? '' : 'wifiPsk')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FactoryProfile_ConfigDefaults_Network clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FactoryProfile_ConfigDefaults_Network copyWith(
          void Function(FactoryProfile_ConfigDefaults_Network) updates) =>
      super.copyWith((message) =>
              updates(message as FactoryProfile_ConfigDefaults_Network))
          as FactoryProfile_ConfigDefaults_Network;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use FactoryProfile_ConfigDefaults_Network() / FactoryProfile_ConfigDefaults_Network.new instead')
  static FactoryProfile_ConfigDefaults_Network create() =>
      FactoryProfile_ConfigDefaults_Network._();
  static $pb.GeneratedMessage $_createMessage() =>
      FactoryProfile_ConfigDefaults_Network._();
  @$core.override
  FactoryProfile_ConfigDefaults_Network createEmptyInstance() =>
      FactoryProfile_ConfigDefaults_Network._();
  @$core.pragma('dart2js:noInline')
  static FactoryProfile_ConfigDefaults_Network getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<
              FactoryProfile_ConfigDefaults_Network>(
          FactoryProfile_ConfigDefaults_Network.$_createMessage);
  static FactoryProfile_ConfigDefaults_Network? _defaultInstance;

  ///
  ///  Wi-Fi on.
  @$pb.TagNumber(1)
  $core.bool get wifiEnabled => $_getBF(0);
  @$pb.TagNumber(1)
  set wifiEnabled($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasWifiEnabled() => $_has(0);
  @$pb.TagNumber(1)
  void clearWifiEnabled() => $_clearField(1);

  ///
  ///  Wi-Fi network name.
  @$pb.TagNumber(3)
  $core.String get wifiSsid => $_getSZ(1);
  @$pb.TagNumber(3)
  set wifiSsid($core.String value) => $_setString(1, value);
  @$pb.TagNumber(3)
  $core.bool hasWifiSsid() => $_has(1);
  @$pb.TagNumber(3)
  void clearWifiSsid() => $_clearField(3);

  ///
  ///  Wi-Fi password.
  @$pb.TagNumber(4)
  $core.String get wifiPsk => $_getSZ(2);
  @$pb.TagNumber(4)
  set wifiPsk($core.String value) => $_setString(2, value);
  @$pb.TagNumber(4)
  $core.bool hasWifiPsk() => $_has(2);
  @$pb.TagNumber(4)
  void clearWifiPsk() => $_clearField(4);
}

///
///  LoRa settings.
class FactoryProfile_ConfigDefaults_LoRa extends $pb.GeneratedMessage {
  factory FactoryProfile_ConfigDefaults_LoRa({
    $1.Config_LoRaConfig_ModemPreset? modemPreset,
    $1.Config_LoRaConfig_RegionCode? region,
    $core.int? hopLimit,
    $core.bool? txEnabled,
    $core.int? txPower,
    $core.int? channelNum,
    $core.bool? ignoreMqtt,
    $core.bool? configOkToMqtt,
  }) {
    final result = FactoryProfile_ConfigDefaults_LoRa._();
    if (modemPreset != null) result.modemPreset = modemPreset;
    if (region != null) result.region = region;
    if (hopLimit != null) result.hopLimit = hopLimit;
    if (txEnabled != null) result.txEnabled = txEnabled;
    if (txPower != null) result.txPower = txPower;
    if (channelNum != null) result.channelNum = channelNum;
    if (ignoreMqtt != null) result.ignoreMqtt = ignoreMqtt;
    if (configOkToMqtt != null) result.configOkToMqtt = configOkToMqtt;
    return result;
  }

  FactoryProfile_ConfigDefaults_LoRa._();

  factory FactoryProfile_ConfigDefaults_LoRa.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FactoryProfile_ConfigDefaults_LoRa()..mergeFromBuffer(data, registry);
  factory FactoryProfile_ConfigDefaults_LoRa.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FactoryProfile_ConfigDefaults_LoRa()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FactoryProfile.ConfigDefaults.LoRa',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'meshtastic'),
      createEmptyInstance: FactoryProfile_ConfigDefaults_LoRa.$_createMessage)
    ..aE<$1.Config_LoRaConfig_ModemPreset>(
        2, _omitFieldNames ? '' : 'modemPreset',
        enumValues: $1.Config_LoRaConfig_ModemPreset.values)
    ..aE<$1.Config_LoRaConfig_RegionCode>(7, _omitFieldNames ? '' : 'region',
        enumValues: $1.Config_LoRaConfig_RegionCode.values)
    ..aI(8, _omitFieldNames ? '' : 'hopLimit', fieldType: $pb.PbFieldType.OU3)
    ..aOB(9, _omitFieldNames ? '' : 'txEnabled')
    ..aI(10, _omitFieldNames ? '' : 'txPower')
    ..aI(11, _omitFieldNames ? '' : 'channelNum',
        fieldType: $pb.PbFieldType.OU3)
    ..aOB(104, _omitFieldNames ? '' : 'ignoreMqtt')
    ..aOB(105, _omitFieldNames ? '' : 'configOkToMqtt')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FactoryProfile_ConfigDefaults_LoRa clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FactoryProfile_ConfigDefaults_LoRa copyWith(
          void Function(FactoryProfile_ConfigDefaults_LoRa) updates) =>
      super.copyWith((message) =>
              updates(message as FactoryProfile_ConfigDefaults_LoRa))
          as FactoryProfile_ConfigDefaults_LoRa;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use FactoryProfile_ConfigDefaults_LoRa() / FactoryProfile_ConfigDefaults_LoRa.new instead')
  static FactoryProfile_ConfigDefaults_LoRa create() =>
      FactoryProfile_ConfigDefaults_LoRa._();
  static $pb.GeneratedMessage $_createMessage() =>
      FactoryProfile_ConfigDefaults_LoRa._();
  @$core.override
  FactoryProfile_ConfigDefaults_LoRa createEmptyInstance() =>
      FactoryProfile_ConfigDefaults_LoRa._();
  @$core.pragma('dart2js:noInline')
  static FactoryProfile_ConfigDefaults_LoRa getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FactoryProfile_ConfigDefaults_LoRa>(
          FactoryProfile_ConfigDefaults_LoRa.$_createMessage);
  static FactoryProfile_ConfigDefaults_LoRa? _defaultInstance;

  ///
  ///  Modem preset. Setting it also turns on LoRaConfig.use_preset.
  @$pb.TagNumber(2)
  $1.Config_LoRaConfig_ModemPreset get modemPreset => $_getN(0);
  @$pb.TagNumber(2)
  set modemPreset($1.Config_LoRaConfig_ModemPreset value) =>
      $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasModemPreset() => $_has(0);
  @$pb.TagNumber(2)
  void clearModemPreset() => $_clearField(2);

  ///
  ///  Region. Without modem_preset the default LONG_FAST must be one of the region's presets.
  @$pb.TagNumber(7)
  $1.Config_LoRaConfig_RegionCode get region => $_getN(1);
  @$pb.TagNumber(7)
  set region($1.Config_LoRaConfig_RegionCode value) => $_setField(7, value);
  @$pb.TagNumber(7)
  $core.bool hasRegion() => $_has(1);
  @$pb.TagNumber(7)
  void clearRegion() => $_clearField(7);

  ///
  ///  Hop limit, 0 to 7.
  @$pb.TagNumber(8)
  $core.int get hopLimit => $_getIZ(2);
  @$pb.TagNumber(8)
  set hopLimit($core.int value) => $_setUnsignedInt32(2, value);
  @$pb.TagNumber(8)
  $core.bool hasHopLimit() => $_has(2);
  @$pb.TagNumber(8)
  void clearHopLimit() => $_clearField(8);

  ///
  ///  Transmit on.
  @$pb.TagNumber(9)
  $core.bool get txEnabled => $_getBF(3);
  @$pb.TagNumber(9)
  set txEnabled($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(9)
  $core.bool hasTxEnabled() => $_has(3);
  @$pb.TagNumber(9)
  void clearTxEnabled() => $_clearField(9);

  ///
  ///  Transmit power in dBm. 0 uses the board's default.
  @$pb.TagNumber(10)
  $core.int get txPower => $_getIZ(4);
  @$pb.TagNumber(10)
  set txPower($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(10)
  $core.bool hasTxPower() => $_has(4);
  @$pb.TagNumber(10)
  void clearTxPower() => $_clearField(10);

  ///
  ///  Frequency slot, 1-based. 0 uses the slot derived from the primary channel name.
  @$pb.TagNumber(11)
  $core.int get channelNum => $_getIZ(5);
  @$pb.TagNumber(11)
  set channelNum($core.int value) => $_setUnsignedInt32(5, value);
  @$pb.TagNumber(11)
  $core.bool hasChannelNum() => $_has(5);
  @$pb.TagNumber(11)
  void clearChannelNum() => $_clearField(11);

  ///
  ///  Ignore packets that came in over MQTT.
  @$pb.TagNumber(104)
  $core.bool get ignoreMqtt => $_getBF(6);
  @$pb.TagNumber(104)
  set ignoreMqtt($core.bool value) => $_setBool(6, value);
  @$pb.TagNumber(104)
  $core.bool hasIgnoreMqtt() => $_has(6);
  @$pb.TagNumber(104)
  void clearIgnoreMqtt() => $_clearField(104);

  ///
  ///  Let other nodes send this node's packets to MQTT.
  @$pb.TagNumber(105)
  $core.bool get configOkToMqtt => $_getBF(7);
  @$pb.TagNumber(105)
  set configOkToMqtt($core.bool value) => $_setBool(7, value);
  @$pb.TagNumber(105)
  $core.bool hasConfigOkToMqtt() => $_has(7);
  @$pb.TagNumber(105)
  void clearConfigOkToMqtt() => $_clearField(105);
}

///
///  Bluetooth settings.
class FactoryProfile_ConfigDefaults_Bluetooth extends $pb.GeneratedMessage {
  factory FactoryProfile_ConfigDefaults_Bluetooth({
    $1.Config_BluetoothConfig_PairingMode? mode,
    $core.int? fixedPin,
  }) {
    final result = FactoryProfile_ConfigDefaults_Bluetooth._();
    if (mode != null) result.mode = mode;
    if (fixedPin != null) result.fixedPin = fixedPin;
    return result;
  }

  FactoryProfile_ConfigDefaults_Bluetooth._();

  factory FactoryProfile_ConfigDefaults_Bluetooth.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FactoryProfile_ConfigDefaults_Bluetooth()
        ..mergeFromBuffer(data, registry);
  factory FactoryProfile_ConfigDefaults_Bluetooth.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FactoryProfile_ConfigDefaults_Bluetooth()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FactoryProfile.ConfigDefaults.Bluetooth',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'meshtastic'),
      createEmptyInstance:
          FactoryProfile_ConfigDefaults_Bluetooth.$_createMessage)
    ..aE<$1.Config_BluetoothConfig_PairingMode>(
        2, _omitFieldNames ? '' : 'mode',
        enumValues: $1.Config_BluetoothConfig_PairingMode.values)
    ..aI(3, _omitFieldNames ? '' : 'fixedPin', fieldType: $pb.PbFieldType.OU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FactoryProfile_ConfigDefaults_Bluetooth clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FactoryProfile_ConfigDefaults_Bluetooth copyWith(
          void Function(FactoryProfile_ConfigDefaults_Bluetooth) updates) =>
      super.copyWith((message) =>
              updates(message as FactoryProfile_ConfigDefaults_Bluetooth))
          as FactoryProfile_ConfigDefaults_Bluetooth;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use FactoryProfile_ConfigDefaults_Bluetooth() / FactoryProfile_ConfigDefaults_Bluetooth.new instead')
  static FactoryProfile_ConfigDefaults_Bluetooth create() =>
      FactoryProfile_ConfigDefaults_Bluetooth._();
  static $pb.GeneratedMessage $_createMessage() =>
      FactoryProfile_ConfigDefaults_Bluetooth._();
  @$core.override
  FactoryProfile_ConfigDefaults_Bluetooth createEmptyInstance() =>
      FactoryProfile_ConfigDefaults_Bluetooth._();
  @$core.pragma('dart2js:noInline')
  static FactoryProfile_ConfigDefaults_Bluetooth getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<
              FactoryProfile_ConfigDefaults_Bluetooth>(
          FactoryProfile_ConfigDefaults_Bluetooth.$_createMessage);
  static FactoryProfile_ConfigDefaults_Bluetooth? _defaultInstance;

  ///
  ///  Pairing mode.
  @$pb.TagNumber(2)
  $1.Config_BluetoothConfig_PairingMode get mode => $_getN(0);
  @$pb.TagNumber(2)
  set mode($1.Config_BluetoothConfig_PairingMode value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasMode() => $_has(0);
  @$pb.TagNumber(2)
  void clearMode() => $_clearField(2);

  ///
  ///  Pairing PIN for the FIXED_PIN mode, at most 999999.
  @$pb.TagNumber(3)
  $core.int get fixedPin => $_getIZ(1);
  @$pb.TagNumber(3)
  set fixedPin($core.int value) => $_setUnsignedInt32(1, value);
  @$pb.TagNumber(3)
  $core.bool hasFixedPin() => $_has(1);
  @$pb.TagNumber(3)
  void clearFixedPin() => $_clearField(3);
}

///
///  Security settings.
class FactoryProfile_ConfigDefaults_Security extends $pb.GeneratedMessage {
  factory FactoryProfile_ConfigDefaults_Security({
    $core.Iterable<$core.List<$core.int>>? adminKey,
    $core.bool? isManaged,
  }) {
    final result = FactoryProfile_ConfigDefaults_Security._();
    if (adminKey != null) result.adminKey.addAll(adminKey);
    if (isManaged != null) result.isManaged = isManaged;
    return result;
  }

  FactoryProfile_ConfigDefaults_Security._();

  factory FactoryProfile_ConfigDefaults_Security.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FactoryProfile_ConfigDefaults_Security()..mergeFromBuffer(data, registry);
  factory FactoryProfile_ConfigDefaults_Security.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FactoryProfile_ConfigDefaults_Security()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FactoryProfile.ConfigDefaults.Security',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'meshtastic'),
      createEmptyInstance:
          FactoryProfile_ConfigDefaults_Security.$_createMessage)
    ..p<$core.List<$core.int>>(
        3, _omitFieldNames ? '' : 'adminKey', $pb.PbFieldType.PY)
    ..aOB(4, _omitFieldNames ? '' : 'isManaged')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FactoryProfile_ConfigDefaults_Security clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FactoryProfile_ConfigDefaults_Security copyWith(
          void Function(FactoryProfile_ConfigDefaults_Security) updates) =>
      super.copyWith((message) =>
              updates(message as FactoryProfile_ConfigDefaults_Security))
          as FactoryProfile_ConfigDefaults_Security;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use FactoryProfile_ConfigDefaults_Security() / FactoryProfile_ConfigDefaults_Security.new instead')
  static FactoryProfile_ConfigDefaults_Security create() =>
      FactoryProfile_ConfigDefaults_Security._();
  static $pb.GeneratedMessage $_createMessage() =>
      FactoryProfile_ConfigDefaults_Security._();
  @$core.override
  FactoryProfile_ConfigDefaults_Security createEmptyInstance() =>
      FactoryProfile_ConfigDefaults_Security._();
  @$core.pragma('dart2js:noInline')
  static FactoryProfile_ConfigDefaults_Security getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<
              FactoryProfile_ConfigDefaults_Security>(
          FactoryProfile_ConfigDefaults_Security.$_createMessage);
  static FactoryProfile_ConfigDefaults_Security? _defaultInstance;

  ///
  ///  Admin public keys, up to 3. A list with at least one key replaces the default list.
  @$pb.TagNumber(3)
  $pb.PbList<$core.List<$core.int>> get adminKey => $_getList(0);

  ///
  ///  Managed mode: only an admin key holder can change settings.
  @$pb.TagNumber(4)
  $core.bool get isManaged => $_getBF(1);
  @$pb.TagNumber(4)
  set isManaged($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(4)
  $core.bool hasIsManaged() => $_has(1);
  @$pb.TagNumber(4)
  void clearIsManaged() => $_clearField(4);
}

///
///  The device settings a profile can set: a subset of LocalConfig with the same field names,
///  numbers and types, so LocalConfig bytes decode as a ConfigDefaults. Every scalar has explicit
///  presence, which LocalConfig lacks: decoding a profile's config as a LocalConfig and encoding it
///  again drops an explicit 0 or false. To let profiles set another LocalConfig field, add it here
///  with its LocalConfig number and teach the firmware to apply it.
class FactoryProfile_ConfigDefaults extends $pb.GeneratedMessage {
  factory FactoryProfile_ConfigDefaults({
    FactoryProfile_ConfigDefaults_Device? device,
    FactoryProfile_ConfigDefaults_Position? position,
    FactoryProfile_ConfigDefaults_Network? network,
    FactoryProfile_ConfigDefaults_LoRa? lora,
    FactoryProfile_ConfigDefaults_Bluetooth? bluetooth,
    FactoryProfile_ConfigDefaults_Security? security,
  }) {
    final result = FactoryProfile_ConfigDefaults._();
    if (device != null) result.device = device;
    if (position != null) result.position = position;
    if (network != null) result.network = network;
    if (lora != null) result.lora = lora;
    if (bluetooth != null) result.bluetooth = bluetooth;
    if (security != null) result.security = security;
    return result;
  }

  FactoryProfile_ConfigDefaults._();

  factory FactoryProfile_ConfigDefaults.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FactoryProfile_ConfigDefaults()..mergeFromBuffer(data, registry);
  factory FactoryProfile_ConfigDefaults.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FactoryProfile_ConfigDefaults()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FactoryProfile.ConfigDefaults',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'meshtastic'),
      createEmptyInstance: FactoryProfile_ConfigDefaults.$_createMessage)
    ..aOM<FactoryProfile_ConfigDefaults_Device>(
        1, _omitFieldNames ? '' : 'device',
        subBuilder: FactoryProfile_ConfigDefaults_Device.$_createMessage)
    ..aOM<FactoryProfile_ConfigDefaults_Position>(
        2, _omitFieldNames ? '' : 'position',
        subBuilder: FactoryProfile_ConfigDefaults_Position.$_createMessage)
    ..aOM<FactoryProfile_ConfigDefaults_Network>(
        4, _omitFieldNames ? '' : 'network',
        subBuilder: FactoryProfile_ConfigDefaults_Network.$_createMessage)
    ..aOM<FactoryProfile_ConfigDefaults_LoRa>(6, _omitFieldNames ? '' : 'lora',
        subBuilder: FactoryProfile_ConfigDefaults_LoRa.$_createMessage)
    ..aOM<FactoryProfile_ConfigDefaults_Bluetooth>(
        7, _omitFieldNames ? '' : 'bluetooth',
        subBuilder: FactoryProfile_ConfigDefaults_Bluetooth.$_createMessage)
    ..aOM<FactoryProfile_ConfigDefaults_Security>(
        9, _omitFieldNames ? '' : 'security',
        subBuilder: FactoryProfile_ConfigDefaults_Security.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FactoryProfile_ConfigDefaults clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FactoryProfile_ConfigDefaults copyWith(
          void Function(FactoryProfile_ConfigDefaults) updates) =>
      super.copyWith(
              (message) => updates(message as FactoryProfile_ConfigDefaults))
          as FactoryProfile_ConfigDefaults;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use FactoryProfile_ConfigDefaults() / FactoryProfile_ConfigDefaults.new instead')
  static FactoryProfile_ConfigDefaults create() =>
      FactoryProfile_ConfigDefaults._();
  static $pb.GeneratedMessage $_createMessage() =>
      FactoryProfile_ConfigDefaults._();
  @$core.override
  FactoryProfile_ConfigDefaults createEmptyInstance() =>
      FactoryProfile_ConfigDefaults._();
  @$core.pragma('dart2js:noInline')
  static FactoryProfile_ConfigDefaults getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FactoryProfile_ConfigDefaults>(
          FactoryProfile_ConfigDefaults.$_createMessage);
  static FactoryProfile_ConfigDefaults? _defaultInstance;

  ///
  ///  Subset of Config.DeviceConfig.
  @$pb.TagNumber(1)
  FactoryProfile_ConfigDefaults_Device get device => $_getN(0);
  @$pb.TagNumber(1)
  set device(FactoryProfile_ConfigDefaults_Device value) =>
      $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasDevice() => $_has(0);
  @$pb.TagNumber(1)
  void clearDevice() => $_clearField(1);
  @$pb.TagNumber(1)
  FactoryProfile_ConfigDefaults_Device ensureDevice() => $_ensure(0);

  ///
  ///  Subset of Config.PositionConfig.
  @$pb.TagNumber(2)
  FactoryProfile_ConfigDefaults_Position get position => $_getN(1);
  @$pb.TagNumber(2)
  set position(FactoryProfile_ConfigDefaults_Position value) =>
      $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasPosition() => $_has(1);
  @$pb.TagNumber(2)
  void clearPosition() => $_clearField(2);
  @$pb.TagNumber(2)
  FactoryProfile_ConfigDefaults_Position ensurePosition() => $_ensure(1);

  ///
  ///  Subset of Config.NetworkConfig.
  @$pb.TagNumber(4)
  FactoryProfile_ConfigDefaults_Network get network => $_getN(2);
  @$pb.TagNumber(4)
  set network(FactoryProfile_ConfigDefaults_Network value) =>
      $_setField(4, value);
  @$pb.TagNumber(4)
  $core.bool hasNetwork() => $_has(2);
  @$pb.TagNumber(4)
  void clearNetwork() => $_clearField(4);
  @$pb.TagNumber(4)
  FactoryProfile_ConfigDefaults_Network ensureNetwork() => $_ensure(2);

  ///
  ///  Subset of Config.LoRaConfig.
  @$pb.TagNumber(6)
  FactoryProfile_ConfigDefaults_LoRa get lora => $_getN(3);
  @$pb.TagNumber(6)
  set lora(FactoryProfile_ConfigDefaults_LoRa value) => $_setField(6, value);
  @$pb.TagNumber(6)
  $core.bool hasLora() => $_has(3);
  @$pb.TagNumber(6)
  void clearLora() => $_clearField(6);
  @$pb.TagNumber(6)
  FactoryProfile_ConfigDefaults_LoRa ensureLora() => $_ensure(3);

  ///
  ///  Subset of Config.BluetoothConfig.
  @$pb.TagNumber(7)
  FactoryProfile_ConfigDefaults_Bluetooth get bluetooth => $_getN(4);
  @$pb.TagNumber(7)
  set bluetooth(FactoryProfile_ConfigDefaults_Bluetooth value) =>
      $_setField(7, value);
  @$pb.TagNumber(7)
  $core.bool hasBluetooth() => $_has(4);
  @$pb.TagNumber(7)
  void clearBluetooth() => $_clearField(7);
  @$pb.TagNumber(7)
  FactoryProfile_ConfigDefaults_Bluetooth ensureBluetooth() => $_ensure(4);

  ///
  ///  Subset of Config.SecurityConfig.
  @$pb.TagNumber(9)
  FactoryProfile_ConfigDefaults_Security get security => $_getN(5);
  @$pb.TagNumber(9)
  set security(FactoryProfile_ConfigDefaults_Security value) =>
      $_setField(9, value);
  @$pb.TagNumber(9)
  $core.bool hasSecurity() => $_has(5);
  @$pb.TagNumber(9)
  void clearSecurity() => $_clearField(9);
  @$pb.TagNumber(9)
  FactoryProfile_ConfigDefaults_Security ensureSecurity() => $_ensure(5);
}

///
///  MQTT settings.
class FactoryProfile_ModuleConfigDefaults_Mqtt extends $pb.GeneratedMessage {
  factory FactoryProfile_ModuleConfigDefaults_Mqtt({
    $core.bool? enabled,
    $core.String? address,
    $core.String? username,
    $core.String? password,
    $core.bool? encryptionEnabled,
    $core.bool? tlsEnabled,
    $core.String? root,
  }) {
    final result = FactoryProfile_ModuleConfigDefaults_Mqtt._();
    if (enabled != null) result.enabled = enabled;
    if (address != null) result.address = address;
    if (username != null) result.username = username;
    if (password != null) result.password = password;
    if (encryptionEnabled != null) result.encryptionEnabled = encryptionEnabled;
    if (tlsEnabled != null) result.tlsEnabled = tlsEnabled;
    if (root != null) result.root = root;
    return result;
  }

  FactoryProfile_ModuleConfigDefaults_Mqtt._();

  factory FactoryProfile_ModuleConfigDefaults_Mqtt.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FactoryProfile_ModuleConfigDefaults_Mqtt()
        ..mergeFromBuffer(data, registry);
  factory FactoryProfile_ModuleConfigDefaults_Mqtt.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FactoryProfile_ModuleConfigDefaults_Mqtt()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FactoryProfile.ModuleConfigDefaults.Mqtt',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'meshtastic'),
      createEmptyInstance:
          FactoryProfile_ModuleConfigDefaults_Mqtt.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'enabled')
    ..aOS(2, _omitFieldNames ? '' : 'address')
    ..aOS(3, _omitFieldNames ? '' : 'username')
    ..aOS(4, _omitFieldNames ? '' : 'password')
    ..aOB(5, _omitFieldNames ? '' : 'encryptionEnabled')
    ..aOB(7, _omitFieldNames ? '' : 'tlsEnabled')
    ..aOS(8, _omitFieldNames ? '' : 'root')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FactoryProfile_ModuleConfigDefaults_Mqtt clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FactoryProfile_ModuleConfigDefaults_Mqtt copyWith(
          void Function(FactoryProfile_ModuleConfigDefaults_Mqtt) updates) =>
      super.copyWith((message) =>
              updates(message as FactoryProfile_ModuleConfigDefaults_Mqtt))
          as FactoryProfile_ModuleConfigDefaults_Mqtt;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use FactoryProfile_ModuleConfigDefaults_Mqtt() / FactoryProfile_ModuleConfigDefaults_Mqtt.new instead')
  static FactoryProfile_ModuleConfigDefaults_Mqtt create() =>
      FactoryProfile_ModuleConfigDefaults_Mqtt._();
  static $pb.GeneratedMessage $_createMessage() =>
      FactoryProfile_ModuleConfigDefaults_Mqtt._();
  @$core.override
  FactoryProfile_ModuleConfigDefaults_Mqtt createEmptyInstance() =>
      FactoryProfile_ModuleConfigDefaults_Mqtt._();
  @$core.pragma('dart2js:noInline')
  static FactoryProfile_ModuleConfigDefaults_Mqtt getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<
              FactoryProfile_ModuleConfigDefaults_Mqtt>(
          FactoryProfile_ModuleConfigDefaults_Mqtt.$_createMessage);
  static FactoryProfile_ModuleConfigDefaults_Mqtt? _defaultInstance;

  ///
  ///  MQTT on.
  @$pb.TagNumber(1)
  $core.bool get enabled => $_getBF(0);
  @$pb.TagNumber(1)
  set enabled($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEnabled() => $_has(0);
  @$pb.TagNumber(1)
  void clearEnabled() => $_clearField(1);

  ///
  ///  Server address.
  @$pb.TagNumber(2)
  $core.String get address => $_getSZ(1);
  @$pb.TagNumber(2)
  set address($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasAddress() => $_has(1);
  @$pb.TagNumber(2)
  void clearAddress() => $_clearField(2);

  ///
  ///  User name.
  @$pb.TagNumber(3)
  $core.String get username => $_getSZ(2);
  @$pb.TagNumber(3)
  set username($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasUsername() => $_has(2);
  @$pb.TagNumber(3)
  void clearUsername() => $_clearField(3);

  ///
  ///  Password.
  @$pb.TagNumber(4)
  $core.String get password => $_getSZ(3);
  @$pb.TagNumber(4)
  set password($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasPassword() => $_has(3);
  @$pb.TagNumber(4)
  void clearPassword() => $_clearField(4);

  ///
  ///  Encrypt packets sent to MQTT.
  @$pb.TagNumber(5)
  $core.bool get encryptionEnabled => $_getBF(4);
  @$pb.TagNumber(5)
  set encryptionEnabled($core.bool value) => $_setBool(4, value);
  @$pb.TagNumber(5)
  $core.bool hasEncryptionEnabled() => $_has(4);
  @$pb.TagNumber(5)
  void clearEncryptionEnabled() => $_clearField(5);

  ///
  ///  Connect with TLS.
  @$pb.TagNumber(7)
  $core.bool get tlsEnabled => $_getBF(5);
  @$pb.TagNumber(7)
  set tlsEnabled($core.bool value) => $_setBool(5, value);
  @$pb.TagNumber(7)
  $core.bool hasTlsEnabled() => $_has(5);
  @$pb.TagNumber(7)
  void clearTlsEnabled() => $_clearField(7);

  ///
  ///  Root topic.
  @$pb.TagNumber(8)
  $core.String get root => $_getSZ(6);
  @$pb.TagNumber(8)
  set root($core.String value) => $_setString(6, value);
  @$pb.TagNumber(8)
  $core.bool hasRoot() => $_has(6);
  @$pb.TagNumber(8)
  void clearRoot() => $_clearField(8);
}

///
///  The module settings a profile can set: a subset of LocalModuleConfig with the same field names,
///  numbers and types, and explicit presence on every scalar, as in ConfigDefaults.
class FactoryProfile_ModuleConfigDefaults extends $pb.GeneratedMessage {
  factory FactoryProfile_ModuleConfigDefaults({
    FactoryProfile_ModuleConfigDefaults_Mqtt? mqtt,
  }) {
    final result = FactoryProfile_ModuleConfigDefaults._();
    if (mqtt != null) result.mqtt = mqtt;
    return result;
  }

  FactoryProfile_ModuleConfigDefaults._();

  factory FactoryProfile_ModuleConfigDefaults.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FactoryProfile_ModuleConfigDefaults()..mergeFromBuffer(data, registry);
  factory FactoryProfile_ModuleConfigDefaults.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FactoryProfile_ModuleConfigDefaults()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FactoryProfile.ModuleConfigDefaults',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'meshtastic'),
      createEmptyInstance: FactoryProfile_ModuleConfigDefaults.$_createMessage)
    ..aOM<FactoryProfile_ModuleConfigDefaults_Mqtt>(
        1, _omitFieldNames ? '' : 'mqtt',
        subBuilder: FactoryProfile_ModuleConfigDefaults_Mqtt.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FactoryProfile_ModuleConfigDefaults clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FactoryProfile_ModuleConfigDefaults copyWith(
          void Function(FactoryProfile_ModuleConfigDefaults) updates) =>
      super.copyWith((message) =>
              updates(message as FactoryProfile_ModuleConfigDefaults))
          as FactoryProfile_ModuleConfigDefaults;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use FactoryProfile_ModuleConfigDefaults() / FactoryProfile_ModuleConfigDefaults.new instead')
  static FactoryProfile_ModuleConfigDefaults create() =>
      FactoryProfile_ModuleConfigDefaults._();
  static $pb.GeneratedMessage $_createMessage() =>
      FactoryProfile_ModuleConfigDefaults._();
  @$core.override
  FactoryProfile_ModuleConfigDefaults createEmptyInstance() =>
      FactoryProfile_ModuleConfigDefaults._();
  @$core.pragma('dart2js:noInline')
  static FactoryProfile_ModuleConfigDefaults getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<
              FactoryProfile_ModuleConfigDefaults>(
          FactoryProfile_ModuleConfigDefaults.$_createMessage);
  static FactoryProfile_ModuleConfigDefaults? _defaultInstance;

  ///
  ///  Subset of ModuleConfig.MQTTConfig.
  @$pb.TagNumber(1)
  FactoryProfile_ModuleConfigDefaults_Mqtt get mqtt => $_getN(0);
  @$pb.TagNumber(1)
  set mqtt(FactoryProfile_ModuleConfigDefaults_Mqtt value) =>
      $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasMqtt() => $_has(0);
  @$pb.TagNumber(1)
  void clearMqtt() => $_clearField(1);
  @$pb.TagNumber(1)
  FactoryProfile_ModuleConfigDefaults_Mqtt ensureMqtt() => $_ensure(0);
}

///
///  Event mode settings.
class FactoryProfile_EventMode extends $pb.GeneratedMessage {
  factory FactoryProfile_EventMode({
    $core.int? hopLimit,
    $2.FirmwareEdition? edition,
  }) {
    final result = FactoryProfile_EventMode._();
    if (hopLimit != null) result.hopLimit = hopLimit;
    if (edition != null) result.edition = edition;
    return result;
  }

  FactoryProfile_EventMode._();

  factory FactoryProfile_EventMode.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FactoryProfile_EventMode()..mergeFromBuffer(data, registry);
  factory FactoryProfile_EventMode.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FactoryProfile_EventMode()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FactoryProfile.EventMode',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'meshtastic'),
      createEmptyInstance: FactoryProfile_EventMode.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'hopLimit', fieldType: $pb.PbFieldType.OU3)
    ..aE<$2.FirmwareEdition>(2, _omitFieldNames ? '' : 'edition',
        enumValues: $2.FirmwareEdition.values)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FactoryProfile_EventMode clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FactoryProfile_EventMode copyWith(
          void Function(FactoryProfile_EventMode) updates) =>
      super.copyWith((message) => updates(message as FactoryProfile_EventMode))
          as FactoryProfile_EventMode;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use FactoryProfile_EventMode() / FactoryProfile_EventMode.new instead')
  static FactoryProfile_EventMode create() => FactoryProfile_EventMode._();
  static $pb.GeneratedMessage $_createMessage() => FactoryProfile_EventMode._();
  @$core.override
  FactoryProfile_EventMode createEmptyInstance() =>
      FactoryProfile_EventMode._();
  @$core.pragma('dart2js:noInline')
  static FactoryProfile_EventMode getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FactoryProfile_EventMode>(
          FactoryProfile_EventMode.$_createMessage);
  static FactoryProfile_EventMode? _defaultInstance;

  ///
  ///  Hop limit for packets this node sends, 0 to 7; relayed packets are held one below it.
  ///  Absent uses the firmware's event default of 3.
  @$pb.TagNumber(1)
  $core.int get hopLimit => $_getIZ(0);
  @$pb.TagNumber(1)
  set hopLimit($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasHopLimit() => $_has(0);
  @$pb.TagNumber(1)
  void clearHopLimit() => $_clearField(1);

  ///
  ///  Edition the node reports in MyNodeInfo.firmware_edition, so clients show the event. Must be
  ///  16 to 127, the event editions and DIY_EDITION. The firmware accepts any value in that range,
  ///  including editions added after it was built.
  @$pb.TagNumber(2)
  $2.FirmwareEdition get edition => $_getN(1);
  @$pb.TagNumber(2)
  set edition($2.FirmwareEdition value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasEdition() => $_has(1);
  @$pb.TagNumber(2)
  void clearEdition() => $_clearField(2);
}

///
///  A fixed location.
class FactoryProfile_FixedPosition extends $pb.GeneratedMessage {
  factory FactoryProfile_FixedPosition({
    $core.int? latitudeI,
    $core.int? longitudeI,
    $core.int? altitude,
  }) {
    final result = FactoryProfile_FixedPosition._();
    if (latitudeI != null) result.latitudeI = latitudeI;
    if (longitudeI != null) result.longitudeI = longitudeI;
    if (altitude != null) result.altitude = altitude;
    return result;
  }

  FactoryProfile_FixedPosition._();

  factory FactoryProfile_FixedPosition.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FactoryProfile_FixedPosition()..mergeFromBuffer(data, registry);
  factory FactoryProfile_FixedPosition.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FactoryProfile_FixedPosition()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FactoryProfile.FixedPosition',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'meshtastic'),
      createEmptyInstance: FactoryProfile_FixedPosition.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'latitudeI', fieldType: $pb.PbFieldType.OSF3)
    ..aI(2, _omitFieldNames ? '' : 'longitudeI',
        fieldType: $pb.PbFieldType.OSF3)
    ..aI(3, _omitFieldNames ? '' : 'altitude')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FactoryProfile_FixedPosition clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FactoryProfile_FixedPosition copyWith(
          void Function(FactoryProfile_FixedPosition) updates) =>
      super.copyWith(
              (message) => updates(message as FactoryProfile_FixedPosition))
          as FactoryProfile_FixedPosition;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use FactoryProfile_FixedPosition() / FactoryProfile_FixedPosition.new instead')
  static FactoryProfile_FixedPosition create() =>
      FactoryProfile_FixedPosition._();
  static $pb.GeneratedMessage $_createMessage() =>
      FactoryProfile_FixedPosition._();
  @$core.override
  FactoryProfile_FixedPosition createEmptyInstance() =>
      FactoryProfile_FixedPosition._();
  @$core.pragma('dart2js:noInline')
  static FactoryProfile_FixedPosition getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FactoryProfile_FixedPosition>(
          FactoryProfile_FixedPosition.$_createMessage);
  static FactoryProfile_FixedPosition? _defaultInstance;

  ///
  ///  Latitude in degrees * 1e7, -900000000 to 900000000.
  @$pb.TagNumber(1)
  $core.int get latitudeI => $_getIZ(0);
  @$pb.TagNumber(1)
  set latitudeI($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasLatitudeI() => $_has(0);
  @$pb.TagNumber(1)
  void clearLatitudeI() => $_clearField(1);

  ///
  ///  Longitude in degrees * 1e7, -1800000000 to 1800000000.
  @$pb.TagNumber(2)
  $core.int get longitudeI => $_getIZ(1);
  @$pb.TagNumber(2)
  set longitudeI($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasLongitudeI() => $_has(1);
  @$pb.TagNumber(2)
  void clearLongitudeI() => $_clearField(2);

  ///
  ///  Altitude in meters above mean sea level. Absent leaves the altitude unset, as it does in
  ///  Position.
  @$pb.TagNumber(3)
  $core.int get altitude => $_getIZ(2);
  @$pb.TagNumber(3)
  set altitude($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasAltitude() => $_has(2);
  @$pb.TagNumber(3)
  void clearAltitude() => $_clearField(3);
}

///
///  Custom boot screen. A splash with text only leaves image_width, image_height and image_xbm
///  unset.
class FactoryProfile_OemSplash extends $pb.GeneratedMessage {
  factory FactoryProfile_OemSplash({
    $core.String? text,
    FactoryProfile_OemSplash_FontSize? fontSize,
    $core.int? imageWidth,
    $core.int? imageHeight,
    $core.List<$core.int>? imageXbm,
  }) {
    final result = FactoryProfile_OemSplash._();
    if (text != null) result.text = text;
    if (fontSize != null) result.fontSize = fontSize;
    if (imageWidth != null) result.imageWidth = imageWidth;
    if (imageHeight != null) result.imageHeight = imageHeight;
    if (imageXbm != null) result.imageXbm = imageXbm;
    return result;
  }

  FactoryProfile_OemSplash._();

  factory FactoryProfile_OemSplash.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FactoryProfile_OemSplash()..mergeFromBuffer(data, registry);
  factory FactoryProfile_OemSplash.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FactoryProfile_OemSplash()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FactoryProfile.OemSplash',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'meshtastic'),
      createEmptyInstance: FactoryProfile_OemSplash.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'text')
    ..aE<FactoryProfile_OemSplash_FontSize>(
        2, _omitFieldNames ? '' : 'fontSize',
        enumValues: FactoryProfile_OemSplash_FontSize.values)
    ..aI(3, _omitFieldNames ? '' : 'imageWidth', fieldType: $pb.PbFieldType.OU3)
    ..aI(4, _omitFieldNames ? '' : 'imageHeight',
        fieldType: $pb.PbFieldType.OU3)
    ..a<$core.List<$core.int>>(
        5, _omitFieldNames ? '' : 'imageXbm', $pb.PbFieldType.OY)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FactoryProfile_OemSplash clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FactoryProfile_OemSplash copyWith(
          void Function(FactoryProfile_OemSplash) updates) =>
      super.copyWith((message) => updates(message as FactoryProfile_OemSplash))
          as FactoryProfile_OemSplash;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use FactoryProfile_OemSplash() / FactoryProfile_OemSplash.new instead')
  static FactoryProfile_OemSplash create() => FactoryProfile_OemSplash._();
  static $pb.GeneratedMessage $_createMessage() => FactoryProfile_OemSplash._();
  @$core.override
  FactoryProfile_OemSplash createEmptyInstance() =>
      FactoryProfile_OemSplash._();
  @$core.pragma('dart2js:noInline')
  static FactoryProfile_OemSplash getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FactoryProfile_OemSplash>(
          FactoryProfile_OemSplash.$_createMessage);
  static FactoryProfile_OemSplash? _defaultInstance;

  ///
  ///  Text shown under the logo.
  @$pb.TagNumber(1)
  $core.String get text => $_getSZ(0);
  @$pb.TagNumber(1)
  set text($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasText() => $_has(0);
  @$pb.TagNumber(1)
  void clearText() => $_clearField(1);

  ///
  ///  Font size of text.
  @$pb.TagNumber(2)
  FactoryProfile_OemSplash_FontSize get fontSize => $_getN(1);
  @$pb.TagNumber(2)
  set fontSize(FactoryProfile_OemSplash_FontSize value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasFontSize() => $_has(1);
  @$pb.TagNumber(2)
  void clearFontSize() => $_clearField(2);

  ///
  ///  Logo width in pixels, 1 to 128, or 0 for a splash with text only.
  @$pb.TagNumber(3)
  $core.int get imageWidth => $_getIZ(2);
  @$pb.TagNumber(3)
  set imageWidth($core.int value) => $_setUnsignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasImageWidth() => $_has(2);
  @$pb.TagNumber(3)
  void clearImageWidth() => $_clearField(3);

  ///
  ///  Logo height in pixels, 1 to 64, or 0 for a splash with text only.
  @$pb.TagNumber(4)
  $core.int get imageHeight => $_getIZ(3);
  @$pb.TagNumber(4)
  set imageHeight($core.int value) => $_setUnsignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasImageHeight() => $_has(3);
  @$pb.TagNumber(4)
  void clearImageHeight() => $_clearField(4);

  ///
  ///  Logo in XBM format: rows top to bottom, each row padded to whole bytes, least significant
  ///  bit first. Must be exactly ceil(image_width / 8) * image_height bytes.
  @$pb.TagNumber(5)
  $core.List<$core.int> get imageXbm => $_getN(4);
  @$pb.TagNumber(5)
  set imageXbm($core.List<$core.int> value) => $_setBytes(4, value);
  @$pb.TagNumber(5)
  $core.bool hasImageXbm() => $_has(4);
  @$pb.TagNumber(5)
  void clearImageXbm() => $_clearField(5);
}

///
///  Factory defaults that a flasher writes into the reserved profile slot of a stock firmware image,
///  so a mesh or event can ship its own defaults without building firmware.
///
///  The firmware applies a profile on first boot and on every factory reset, on top of its own
///  defaults and any compiled-in userPrefs. It is a merge, not a replacement:
///  - A setting in config or module_config that the profile carries overrides the default; one it
///    leaves out keeps it. Those settings have explicit presence, so one set to 0, false or empty
///    still overrides a non-zero default (for example module_config.mqtt.encryption_enabled = false).
///    Generated code in any language keeps that, including when a profile is decoded, edited and
///    encoded again.
///  - The top-level strings (long_name, short_name, canned_messages, ringtone) have no presence: an
///    empty one keeps the firmware default.
///  - A repeated field with at least one entry, such as config.security.admin_key, replaces the default
///    list. An empty list is the same as an absent one on the wire, so it keeps the default: a profile
///    can't empty a list.
///  - MQTT the build can't run is turned off, as a client's set-config would be: without networking,
///    or with TLS the build lacks.
///
///  event_mode is different: it is part of the image rather than a default, so it applies on every
///  boot and nothing on the device can turn it off. See EventMode.
///
///  The firmware rejects the whole profile, and boots with its usual defaults, if it fails to decode
///  or if any value is out of range or unsafe for every device flashed from one image. That includes
///  a version of 0 or newer than the firmware understands; the ROUTER, ROUTER_LATE and LOST_AND_FOUND
///  roles, and the deprecated ROUTER_CLIENT and REPEATER; an admin key that is not a usable 32-byte
///  Curve25519 public key; managed mode without an admin key, a LoRa region, transmit, or PKI in the
///  build; the KNOWN_ONLY rebroadcast mode; a primary channel named "admin" in any case; a
///  channel PSK that is not 1, 16 or 32 bytes, or the 1-byte index 0; a preset or frequency slot the
///  region doesn't allow; a licensed-only region; a 2.4 GHz region on a build without a 2.4 GHz
///  radio; and an event_mode hop limit above 7 or an edition outside 16 to 127.
class FactoryProfile extends $pb.GeneratedMessage {
  factory FactoryProfile({
    $core.int? version,
    $core.String? name,
    $core.String? longName,
    $core.String? shortName,
    FactoryProfile_ConfigDefaults? config,
    FactoryProfile_ModuleConfigDefaults? moduleConfig,
    $core.Iterable<$0.ChannelSettings>? channels,
    $core.String? cannedMessages,
    FactoryProfile_OemSplash? splash,
    FactoryProfile_FixedPosition? fixedPosition,
    $core.String? ringtone,
    FactoryProfile_EventMode? eventMode,
  }) {
    final result = FactoryProfile._();
    if (version != null) result.version = version;
    if (name != null) result.name = name;
    if (longName != null) result.longName = longName;
    if (shortName != null) result.shortName = shortName;
    if (config != null) result.config = config;
    if (moduleConfig != null) result.moduleConfig = moduleConfig;
    if (channels != null) result.channels.addAll(channels);
    if (cannedMessages != null) result.cannedMessages = cannedMessages;
    if (splash != null) result.splash = splash;
    if (fixedPosition != null) result.fixedPosition = fixedPosition;
    if (ringtone != null) result.ringtone = ringtone;
    if (eventMode != null) result.eventMode = eventMode;
    return result;
  }

  FactoryProfile._();

  factory FactoryProfile.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FactoryProfile()..mergeFromBuffer(data, registry);
  factory FactoryProfile.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FactoryProfile()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FactoryProfile',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'meshtastic'),
      createEmptyInstance: FactoryProfile.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'version', fieldType: $pb.PbFieldType.OU3)
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..aOS(3, _omitFieldNames ? '' : 'longName')
    ..aOS(4, _omitFieldNames ? '' : 'shortName')
    ..aOM<FactoryProfile_ConfigDefaults>(5, _omitFieldNames ? '' : 'config',
        subBuilder: FactoryProfile_ConfigDefaults.$_createMessage)
    ..aOM<FactoryProfile_ModuleConfigDefaults>(
        6, _omitFieldNames ? '' : 'moduleConfig',
        subBuilder: FactoryProfile_ModuleConfigDefaults.$_createMessage)
    ..pPM<$0.ChannelSettings>(7, _omitFieldNames ? '' : 'channels',
        subBuilder: $0.ChannelSettings.$_createMessage)
    ..aOS(8, _omitFieldNames ? '' : 'cannedMessages')
    ..aOM<FactoryProfile_OemSplash>(9, _omitFieldNames ? '' : 'splash',
        subBuilder: FactoryProfile_OemSplash.$_createMessage)
    ..aOM<FactoryProfile_FixedPosition>(
        10, _omitFieldNames ? '' : 'fixedPosition',
        subBuilder: FactoryProfile_FixedPosition.$_createMessage)
    ..aOS(11, _omitFieldNames ? '' : 'ringtone')
    ..aOM<FactoryProfile_EventMode>(12, _omitFieldNames ? '' : 'eventMode',
        subBuilder: FactoryProfile_EventMode.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FactoryProfile clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FactoryProfile copyWith(void Function(FactoryProfile) updates) =>
      super.copyWith((message) => updates(message as FactoryProfile))
          as FactoryProfile;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use FactoryProfile() / FactoryProfile.new instead')
  static FactoryProfile create() => FactoryProfile._();
  static $pb.GeneratedMessage $_createMessage() => FactoryProfile._();
  @$core.override
  FactoryProfile createEmptyInstance() => FactoryProfile._();
  @$core.pragma('dart2js:noInline')
  static FactoryProfile getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<FactoryProfile>(
          FactoryProfile.$_createMessage);
  static FactoryProfile? _defaultInstance;

  ///
  ///  Format version of this message. Writers set 1. The firmware rejects a profile whose version is 0
  ///  or higher than the one it understands, so an incompatible change must bump this.
  @$pb.TagNumber(1)
  $core.int get version => $_getIZ(0);
  @$pb.TagNumber(1)
  set version($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasVersion() => $_has(0);
  @$pb.TagNumber(1)
  void clearVersion() => $_clearField(1);

  ///
  ///  Name of the profile, such as the event or mesh it was made for. Shown to the user, never
  ///  transmitted.
  @$pb.TagNumber(2)
  $core.String get name => $_getSZ(1);
  @$pb.TagNumber(2)
  set name($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasName() => $_has(1);
  @$pb.TagNumber(2)
  void clearName() => $_clearField(2);

  ///
  ///  Owner long name. Empty keeps the firmware's generated name.
  @$pb.TagNumber(3)
  $core.String get longName => $_getSZ(2);
  @$pb.TagNumber(3)
  set longName($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasLongName() => $_has(2);
  @$pb.TagNumber(3)
  void clearLongName() => $_clearField(3);

  ///
  ///  Owner short name. Empty keeps the firmware's generated name.
  @$pb.TagNumber(4)
  $core.String get shortName => $_getSZ(3);
  @$pb.TagNumber(4)
  set shortName($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasShortName() => $_has(3);
  @$pb.TagNumber(4)
  void clearShortName() => $_clearField(4);

  ///
  ///  Device settings, merged onto the firmware defaults. Includes the LoRa region, modem preset and
  ///  frequency slot, and the admin keys and managed mode in config.security.
  @$pb.TagNumber(5)
  FactoryProfile_ConfigDefaults get config => $_getN(4);
  @$pb.TagNumber(5)
  set config(FactoryProfile_ConfigDefaults value) => $_setField(5, value);
  @$pb.TagNumber(5)
  $core.bool hasConfig() => $_has(4);
  @$pb.TagNumber(5)
  void clearConfig() => $_clearField(5);
  @$pb.TagNumber(5)
  FactoryProfile_ConfigDefaults ensureConfig() => $_ensure(4);

  ///
  ///  Module settings, merged onto the firmware defaults.
  @$pb.TagNumber(6)
  FactoryProfile_ModuleConfigDefaults get moduleConfig => $_getN(5);
  @$pb.TagNumber(6)
  set moduleConfig(FactoryProfile_ModuleConfigDefaults value) =>
      $_setField(6, value);
  @$pb.TagNumber(6)
  $core.bool hasModuleConfig() => $_has(5);
  @$pb.TagNumber(6)
  void clearModuleConfig() => $_clearField(6);
  @$pb.TagNumber(6)
  FactoryProfile_ModuleConfigDefaults ensureModuleConfig() => $_ensure(5);

  ///
  ///  Channels, in index order: entry 0 is the primary channel, the rest are secondary.
  ///  When any entry is present the list replaces the default channels; when empty they are kept.
  ///  Entry 0 can't be named "admin" in any case: remote admin arrives on the primary channel, and
  ///  the firmware refuses admin on a channel with the legacy admin channel's name.
  @$pb.TagNumber(7)
  $pb.PbList<$0.ChannelSettings> get channels => $_getList(6);

  ///
  ///  Canned messages, separated by '|'. Empty keeps the firmware default.
  @$pb.TagNumber(8)
  $core.String get cannedMessages => $_getSZ(7);
  @$pb.TagNumber(8)
  set cannedMessages($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasCannedMessages() => $_has(7);
  @$pb.TagNumber(8)
  void clearCannedMessages() => $_clearField(8);

  ///
  ///  Boot screen logo and text. Absent keeps the stock boot screen.
  @$pb.TagNumber(9)
  FactoryProfile_OemSplash get splash => $_getN(8);
  @$pb.TagNumber(9)
  set splash(FactoryProfile_OemSplash value) => $_setField(9, value);
  @$pb.TagNumber(9)
  $core.bool hasSplash() => $_has(8);
  @$pb.TagNumber(9)
  void clearSplash() => $_clearField(9);
  @$pb.TagNumber(9)
  FactoryProfile_OemSplash ensureSplash() => $_ensure(8);

  ///
  ///  Fixed position. When present the node starts with position.fixed_position on, at this location.
  @$pb.TagNumber(10)
  FactoryProfile_FixedPosition get fixedPosition => $_getN(9);
  @$pb.TagNumber(10)
  set fixedPosition(FactoryProfile_FixedPosition value) =>
      $_setField(10, value);
  @$pb.TagNumber(10)
  $core.bool hasFixedPosition() => $_has(9);
  @$pb.TagNumber(10)
  void clearFixedPosition() => $_clearField(10);
  @$pb.TagNumber(10)
  FactoryProfile_FixedPosition ensureFixedPosition() => $_ensure(9);

  ///
  ///  Notification ringtone in RTTTL format. Empty keeps the firmware default.
  @$pb.TagNumber(11)
  $core.String get ringtone => $_getSZ(10);
  @$pb.TagNumber(11)
  set ringtone($core.String value) => $_setString(10, value);
  @$pb.TagNumber(11)
  $core.bool hasRingtone() => $_has(10);
  @$pb.TagNumber(11)
  void clearRingtone() => $_clearField(11);

  ///
  ///  Runs the firmware in event mode, as a build with USERPREFS_EVENT_MODE does. Absent means normal
  ///  mode. Event mode is decided at boot from the image, is not a config setting, and can't be turned
  ///  off by a client, an admin message or a factory reset; only flashing another image removes it.
  ///  The device keeps the event's config and channels apart from its own, and its own come back
  ///  when an image without event mode is flashed.
  @$pb.TagNumber(12)
  FactoryProfile_EventMode get eventMode => $_getN(11);
  @$pb.TagNumber(12)
  set eventMode(FactoryProfile_EventMode value) => $_setField(12, value);
  @$pb.TagNumber(12)
  $core.bool hasEventMode() => $_has(11);
  @$pb.TagNumber(12)
  void clearEventMode() => $_clearField(12);
  @$pb.TagNumber(12)
  FactoryProfile_EventMode ensureEventMode() => $_ensure(11);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
