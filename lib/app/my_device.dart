/// A device this phone was connected to, with what we need while it is away.
class MyDevice {
  const MyDevice(
    this.id,
    this.name, {
    this.num,
    this.channelId,
    this.channelName = '',
  });

  factory MyDevice.fromJson(Map<String, dynamic> m) => MyDevice(
    m['id'] as String,
    m['name'] as String,
    num: m['num'] as int?,
    channelId: m['channelId'] as String?,
    channelName: m['channelName'] as String? ?? '',
  );

  /// The Bluetooth address. On iPhone only this phone knows it.
  final String id;
  final String name;

  /// The number of the device in the mesh, known after the first connection.
  final int? num;
  final String? channelId;
  final String channelName;

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'num': num,
    'channelId': channelId,
    'channelName': channelName,
  };
}
