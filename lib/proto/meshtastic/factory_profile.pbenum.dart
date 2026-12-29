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

///
///  Font size of the text under the logo.
class FactoryProfile_OemSplash_FontSize extends $pb.ProtobufEnum {
  ///
  ///  Small font.
  static const FactoryProfile_OemSplash_FontSize SMALL =
      FactoryProfile_OemSplash_FontSize._(0, _omitEnumNames ? '' : 'SMALL');

  ///
  ///  Medium font.
  static const FactoryProfile_OemSplash_FontSize MEDIUM =
      FactoryProfile_OemSplash_FontSize._(1, _omitEnumNames ? '' : 'MEDIUM');

  ///
  ///  Large font.
  static const FactoryProfile_OemSplash_FontSize LARGE =
      FactoryProfile_OemSplash_FontSize._(2, _omitEnumNames ? '' : 'LARGE');

  static const $core.List<FactoryProfile_OemSplash_FontSize> values =
      <FactoryProfile_OemSplash_FontSize>[
    SMALL,
    MEDIUM,
    LARGE,
  ];

  static final $core.List<FactoryProfile_OemSplash_FontSize?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 2);
  static FactoryProfile_OemSplash_FontSize? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const FactoryProfile_OemSplash_FontSize._(super.value, super.name);
}

const $core.bool _omitEnumNames =
    $core.bool.fromEnvironment('protobuf.omit_enum_names');
