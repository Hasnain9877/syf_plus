import 'package:hive_ce/hive_ce.dart';

import 'download_item.dart';

class DownloadItemAdapter extends TypeAdapter<DownloadItem> {
  @override
  final int typeId = 0;

  @override
  DownloadItem read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return DownloadItem(
      id: fields[0] as int?,
      portraitImg: fields[1] as String?,
      content: fields[2] as String?,
      title: fields[3] as String?,
      isDownload: fields[4] as String?,
      createdAt: fields[5] as String?,
      userName: fields[6] as String?,
      isVerified: fields[7] as String?,
      totalView: fields[8] as int?,
      userImage: fields[9] as String?,
      savedDir: fields[10] as String?,
      savedFile: fields[11] as String?,
      address: fields[12] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, DownloadItem obj) {
    writer
      ..writeByte(13)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.portraitImg)
      ..writeByte(2)
      ..write(obj.content)
      ..writeByte(3)
      ..write(obj.title)
      ..writeByte(4)
      ..write(obj.isDownload)
      ..writeByte(5)
      ..write(obj.createdAt)
      ..writeByte(6)
      ..write(obj.userName)
      ..writeByte(7)
      ..write(obj.isVerified)
      ..writeByte(8)
      ..write(obj.totalView)
      ..writeByte(9)
      ..write(obj.userImage)
      ..writeByte(10)
      ..write(obj.savedDir)
      ..writeByte(11)
      ..write(obj.savedFile)
      ..writeByte(12)
      ..write(obj.address);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DownloadItemAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
