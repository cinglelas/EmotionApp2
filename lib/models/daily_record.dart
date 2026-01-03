import 'package:hive/hive.dart';

/// Hive type id for [DailyRecord]. Keep unique across all adapters.
const int dailyRecordTypeId = 0;

@HiveType(typeId: dailyRecordTypeId)
class DailyRecord extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final DateTime date;

  @HiveField(2)
  final bool initiatedChat;

  @HiveField(3)
  final bool receivedChat;

  @HiveField(4)
  final int replyLatency;

  @HiveField(5)
  final bool hasDate;

  @HiveField(6)
  final bool physicalContact;

  @HiveField(7)
  final double financialCost;

  @HiveField(8)
  final String note;

  @HiveField(9)
  final double calculatedScore;

  @HiveField(10)
  final int seriousReply; // 回复质量 0=非常认真捧场, 5=非常敷衍

  @HiveField(11)
  final bool unilateralEffort; // 是否单方面付出（金钱/礼物/情绪价值）

  @HiveField(12)
  final bool effortMoney; // 是否单方面金钱付出

  @HiveField(13)
  final double effortMoneyAmount; // 金钱付出金额

  @HiveField(14)
  final bool effortGift; // 是否礼物付出

  @HiveField(15)
  final String effortGiftName; // 礼物名称

  @HiveField(16)
  final bool effortEmotional; // 是否提供情绪价值付出

  /// 我方付出开关与细项
  @HiveField(17)
  final bool myEffort;

  @HiveField(18)
  final bool herEffort;

  @HiveField(19)
  final bool myEffortMoney;

  @HiveField(20)
  final double myEffortMoneyAmount;

  @HiveField(21)
  final bool myEffortGift;

  @HiveField(22)
  final String myEffortGiftName;

  @HiveField(23)
  final bool myEffortEmotional;

  /// 她方付出细项
  @HiveField(24)
  final bool herEffortMoney;

  @HiveField(25)
  final double herEffortMoneyAmount;

  @HiveField(26)
  final bool herEffortGift;

  @HiveField(27)
  final String herEffortGiftName;

  @HiveField(28)
  final bool herEffortEmotional;

  DailyRecord({
    required this.id,
    required this.date,
    required this.initiatedChat,
    required this.receivedChat,
    required this.replyLatency,
    required this.hasDate,
    required this.physicalContact,
    required this.financialCost,
    required this.note,
    required this.calculatedScore,
    this.seriousReply = 0,
    this.unilateralEffort = false,
    this.effortMoney = false,
    this.effortMoneyAmount = 0,
    this.effortGift = false,
    this.effortGiftName = '',
    this.effortEmotional = false,
    this.myEffort = false,
    this.herEffort = false,
    this.myEffortMoney = false,
    this.myEffortMoneyAmount = 0,
    this.myEffortGift = false,
    this.myEffortGiftName = '',
    this.myEffortEmotional = false,
    this.herEffortMoney = false,
    this.herEffortMoneyAmount = 0,
    this.herEffortGift = false,
    this.herEffortGiftName = '',
    this.herEffortEmotional = false,
  });

  /// Calculates the relationship health score based on the record inputs.
  double calculateScore() {
    double score = 50;

    if (receivedChat) score += 10;
    if (hasDate) score += 30;
    if (physicalContact) score += 20;

    if (initiatedChat && !receivedChat) score -= 10;

    score -= 5 * replyLatency;

    return score.clamp(0, 100).toDouble();
  }

  /// Human-friendly status label derived from the calculated score.
  String get statusLabel {
    final score = calculateScore();
    if (score >= 90) return '赶紧表白 (Confess!)';
    if (score >= 80) return '甜蜜期 (Sweet)';
    if (score >= 60) return '观察期 (Observing)';
    if (score >= 40) return '备胎预警 (Warning)';
    if (score >= 20) return '舔狗期 (Simp mode)';
    return '赶紧跑 (Run Away)';
  }
}

/// Manual adapter to avoid build_runner dependency for this model.
class DailyRecordAdapter extends TypeAdapter<DailyRecord> {
  @override
  final int typeId = dailyRecordTypeId;

  @override
  DailyRecord read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (var i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return DailyRecord(
      id: fields[0] as String,
      date: fields[1] as DateTime,
      initiatedChat: fields[2] as bool,
      receivedChat: fields[3] as bool,
      replyLatency: fields[4] as int,
      hasDate: fields[5] as bool,
      physicalContact: fields[6] as bool,
      financialCost: fields[7] as double,
      note: fields[8] as String,
      calculatedScore: fields[9] as double,
      seriousReply: _parseSerious(fields[10]),
      unilateralEffort: (fields[11] as bool?) ?? false,
      effortMoney: (fields[12] as bool?) ?? false,
      effortMoneyAmount: (fields[13] as double?) ?? 0,
      effortGift: (fields[14] as bool?) ?? false,
      effortGiftName: (fields[15] as String?) ?? '',
      effortEmotional: (fields[16] as bool?) ?? false,
      myEffort: (fields[17] as bool?) ?? false,
      herEffort: (fields[18] as bool?) ?? false,
      myEffortMoney: (fields[19] as bool?) ?? false,
      myEffortMoneyAmount: (fields[20] as double?) ?? 0,
      myEffortGift: (fields[21] as bool?) ?? false,
      myEffortGiftName: (fields[22] as String?) ?? '',
      myEffortEmotional: (fields[23] as bool?) ?? false,
      herEffortMoney: (fields[24] as bool?) ?? false,
      herEffortMoneyAmount: (fields[25] as double?) ?? 0,
      herEffortGift: (fields[26] as bool?) ?? false,
      herEffortGiftName: (fields[27] as String?) ?? '',
      herEffortEmotional: (fields[28] as bool?) ?? false,
    );
  }

  static int _parseSerious(dynamic value) {
    if (value is int) return value;
    if (value is bool) return value ? 1 : 0;
    return 0;
  }

  @override
  void write(BinaryWriter writer, DailyRecord obj) {
    writer
      ..writeByte(29)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.date)
      ..writeByte(2)
      ..write(obj.initiatedChat)
      ..writeByte(3)
      ..write(obj.receivedChat)
      ..writeByte(4)
      ..write(obj.replyLatency)
      ..writeByte(5)
      ..write(obj.hasDate)
      ..writeByte(6)
      ..write(obj.physicalContact)
      ..writeByte(7)
      ..write(obj.financialCost)
      ..writeByte(8)
      ..write(obj.note)
      ..writeByte(9)
      ..write(obj.calculatedScore)
      ..writeByte(10)
      ..write(obj.seriousReply)
      ..writeByte(11)
      ..write(obj.unilateralEffort)
      ..writeByte(12)
      ..write(obj.effortMoney)
      ..writeByte(13)
      ..write(obj.effortMoneyAmount)
      ..writeByte(14)
      ..write(obj.effortGift)
      ..writeByte(15)
      ..write(obj.effortGiftName)
      ..writeByte(16)
      ..write(obj.effortEmotional)
      ..writeByte(17)
      ..write(obj.myEffort)
      ..writeByte(18)
      ..write(obj.herEffort)
      ..writeByte(19)
      ..write(obj.myEffortMoney)
      ..writeByte(20)
      ..write(obj.myEffortMoneyAmount)
      ..writeByte(21)
      ..write(obj.myEffortGift)
      ..writeByte(22)
      ..write(obj.myEffortGiftName)
      ..writeByte(23)
      ..write(obj.myEffortEmotional)
      ..writeByte(24)
      ..write(obj.herEffortMoney)
      ..writeByte(25)
      ..write(obj.herEffortMoneyAmount)
      ..writeByte(26)
      ..write(obj.herEffortGift)
      ..writeByte(27)
      ..write(obj.herEffortGiftName)
      ..writeByte(28)
      ..write(obj.herEffortEmotional);
  }
}

