class PlayerProgress {
  PlayerProgress(this.stars, this.owned, this.spent, this.coins, this.limit, this.music, this.voice, this.effects, this.wearing, this.daily, this.name, this.numbersPersian, this.themeColor, this.bestStreak, [this.currentStreak = 0]);
  PlayerProgress.empty()
      : this({}, {}, 0, 0, 0, true, true, true, '', '', 'دوست کوچولو', true, 0xFF6C5CE7, 0);
  final Map<String,int> stars;
  final Set<String> owned;
  int spent, coins, limit, bestStreak, currentStreak;
  bool music, voice, effects, numbersPersian;
  String wearing, daily, name;
  int themeColor;
  int lastWorld = 0;
  int starWallet = 0;
  final Set<String> ownedClockThemes = {'analog_classic','digital_classic'};
  String analogClockTheme = 'analog_classic';
  String digitalClockTheme = 'digital_classic';
  bool completedWorld(int world) => List.generate(10, (i) => stars['$world:$i'] ?? 0).every((count) => count > 0);
  int get nextStoryLevel {
    for (final minimum in [1, 3]) {
      for (var i = 0; i < 10; i++) {
        if ((stars['$lastWorld:$i'] ?? 0) < minimum) return i;
      }
    }
    return 9;
  }
  int get balance => (starWallet + coins - spent).clamp(0, 1 << 30);
  int get total => balance;
  bool open(int w,int l) => true;
  Map<String,dynamic> toJson()=> {
    'stars':stars,'owned':owned.toList(),'spent':spent,'coins':coins,'limit':limit,
    'music':music,'voice':voice,'effects':effects,'wearing':wearing,'daily':daily,
    'lastWorld':lastWorld,'name':name,'numbersPersian':numbersPersian,'themeColor':themeColor,
    'bestStreak':bestStreak,'currentStreak':currentStreak,'starWallet':starWallet,'ownedClockThemes':ownedClockThemes.toList(),
    'analogClockTheme':analogClockTheme,'digitalClockTheme':digitalClockTheme,
  };
  factory PlayerProgress.fromJson(Map<String,dynamic> j) {
    final p = PlayerProgress(
      Map<String,int>.from(j['stars'] as Map? ?? {}),
      Set<String>.from((j['owned'] as List?) ?? []),
      j['spent'] as int? ?? 0,j['coins'] as int? ?? 0,j['limit'] as int? ?? 0,
      j['music'] as bool? ?? true,j['voice'] as bool? ?? true,j['effects'] as bool? ?? true,
      j['wearing'] as String? ?? '',j['daily'] as String? ?? '',
      j['name'] as String? ?? 'دوست کوچولو',j['numbersPersian'] as bool? ?? true,
      j['themeColor'] as int? ?? 0xFF6C5CE7,j['bestStreak'] as int? ?? 0,
      j['currentStreak'] as int? ?? 0,
    );
    p.lastWorld = (j['lastWorld'] as int? ?? 0).clamp(0, 4).toInt();
    p.starWallet = j['starWallet'] as int? ?? 0;
    p.ownedClockThemes.addAll((j['ownedClockThemes'] as List?)?.cast<String>() ?? const []);
    p.analogClockTheme = j['analogClockTheme'] as String? ?? 'analog_classic';
    p.digitalClockTheme = j['digitalClockTheme'] as String? ?? 'digital_classic';
    p.ownedClockThemes.addAll(['analog_classic','digital_classic']);
    return p;
  }
}
