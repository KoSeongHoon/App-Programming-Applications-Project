/// 타임라인 컨텐츠 관련 유틸리티 함수

const Duration _kstOffset = Duration(hours: 9);

/// 한국 시간 벽시계. 던전앤파이터 주간 초기화는 목요일 06:00 KST다.
DateTime kstNow([DateTime? time]) {
  final utc = (time ?? DateTime.now()).toUtc();
  final shifted = utc.add(_kstOffset);
  return DateTime(
    shifted.year,
    shifted.month,
    shifted.day,
    shifted.hour,
    shifted.minute,
    shifted.second,
  );
}

/// 이번 게임 주간을 연 목요일 06:00.
/// 목요일 00:00–05:59는 아직 지난주다.
DateTime weeklyResetStart([DateTime? time]) {
  final now = kstNow(time);
  var daysBack = now.weekday >= DateTime.thursday
      ? now.weekday - DateTime.thursday
      : now.weekday + 3;
  if (now.weekday == DateTime.thursday && now.hour < 6) {
    daysBack += 7;
  }
  final thursday = now.subtract(Duration(days: daysBack));
  return DateTime(thursday.year, thursday.month, thursday.day, 6);
}

/// 현재 게임 주간. 시작은 목요일 06:00, 끝은 다음 목요일 05:59:59.
Map<String, DateTime> calculateWeeklyRange(DateTime now) {
  final start = weeklyResetStart(now);
  final end = start.add(const Duration(days: 7)).subtract(const Duration(seconds: 1));
  return {
    'start': start,
    'end': end,
  };
}

/// 상급던전 매핑
const Map<String, String> dungeonNameMap = {
  '최후의 과업': '최후의 과업',
  'Abyss Challenger': '최후의 과업',
  '배교자의 성': '배교자의 성',
  "Heretics' Sanctuary": '배교자의 성',
  '별거북 대서고': '별거북 대서고',
  'Shadowland Labyrinth': '별거북 대서고',
  '해방된 흉몽': '해방된 흉몽',
  'Liberated Nightmare': '해방된 흉몽',
  '죽음의 여신전': '죽음의 여신전',
  'Deathly Goddess': '죽음의 여신전',
  '에쥬어 메인': '에쥬어 메인',
  'Ezer Main': '에쥬어 메인',
  '달이 잠긴 호수': '달이 잠긴 호수',
  'Moonlit Lake': '달이 잠긴 호수',
};

/// 레기온 매핑
const Map<String, String> legionNameMap = {
  '아포칼립스': '아포칼립스',
  'Apocalypse': '아포칼립스',
  '미의 여신 베누스': '미의 여신 베누스',
  'Goddess Venus': '미의 여신 베누스',
};

/// 레이드 매핑
const Map<String, String> raidNameMap = {
  '디레지에 레이드': '디레지에 레이드',
  'Diregie Raid': '디레지에 레이드',
  '이내황혼전': '이내황혼전',
  'Twilight Darkness': '이내황혼전',
  '만들어진 신 나벨': '만들어진 신 나벨',
  'Nabel the Created': '만들어진 신 나벨',
  '미카엘라 레이드': '미카엘라 레이드',
  'Michaela Raid': '미카엘라 레이드',
};

/// 공백, 기호, 조사 `의`를 제거한다. 별칭과 API 이름을 같은 꼴로 맞춘다.
String normalizeContentName(String raw) {
  return raw.toLowerCase().replaceAll(
        RegExp(r'''[\s:：\-_/,.()\[\]{}'"·~!의]+'''),
        '',
      );
}

/// 등록된 별칭을 먼저 보고, 없으면 정규화한 이름이 별칭을 포함하는지 본다.
/// 긴 별칭을 우선한다. API 이름이 별칭보다 짧은 경우는 맞추지 않는다.
String? matchByAliases(String apiName, Map<String, String> aliases) {
  final trimmed = apiName.trim();
  if (trimmed.isEmpty) return null;

  final exact = aliases[trimmed];
  if (exact != null) return exact;

  final normalized = normalizeContentName(trimmed);
  if (normalized.isEmpty) return null;

  final entries = aliases.entries.toList()
    ..sort(
      (a, b) => normalizeContentName(b.key).length.compareTo(
            normalizeContentName(a.key).length,
          ),
    );

  for (final entry in entries) {
    final key = normalizeContentName(entry.key);
    if (key.length < 2) continue;
    if (normalized == key || normalized.contains(key)) {
      return entry.value;
    }
  }
  return null;
}

String? matchDungeonName(String apiName) {
  return matchByAliases(apiName, dungeonNameMap);
}

String? matchLegionName(String apiName) {
  return matchByAliases(apiName, legionNameMap);
}

String? matchRaidName(String apiName) {
  return matchByAliases(apiName, raidNameMap);
}

/// 모든 상급던전 리스트 반환 (순서대로)
List<String> getAllDungeons() {
  return [
    '최후의 과업',
    '배교자의 성',
    '별거북 대서고',
    '해방된 흉몽',
    '죽음의 여신전',
    '에쥬어 메인',
    '달이 잠긴 호수',
  ];
}

/// 모든 레기온 리스트 반환
List<String> getAllLegions() {
  return [
    '아포칼립스',
    '미의 여신 베누스',
  ];
}

/// 모든 레이드 리스트 반환
List<String> getAllRaids() {
  return [
    '디레지에 레이드',
    '이내황혼전',
    '만들어진 신 나벨',
    '미카엘라 레이드',
  ];
}
