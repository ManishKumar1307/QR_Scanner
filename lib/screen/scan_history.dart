import 'package:hive/hive.dart';

// Manual adapter without code generation
class ScanHistoryAdapter extends TypeAdapter<ScanHistory> {
  @override
  final int typeId = 0;

  @override
  ScanHistory read(BinaryReader reader) {
    final code = reader.readString();
    final scanTime = DateTime.fromMillisecondsSinceEpoch(reader.readInt());
    final type = reader.readString();
    return ScanHistory(
      code: code,
      scanTime: scanTime,
      type: type,
    );
  }

  @override
  void write(BinaryWriter writer, ScanHistory obj) {
    writer.writeString(obj.code);
    writer.writeInt(obj.scanTime.millisecondsSinceEpoch);
    writer.writeString(obj.type);
  }
}

// Model class
@HiveType(typeId: 0)
class ScanHistory {
  @HiveField(0)
  final String code;
  
  @HiveField(1)
  final DateTime scanTime;
  
  @HiveField(2)
  final String type;
  
  ScanHistory({
    required this.code,
    required this.scanTime,
    required this.type,
  });
}