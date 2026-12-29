import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'notification_service.dart';

enum BabyGender {
  boy('남아', '👦', Color(0xFF4DABF7), Color(0xFFE7F5FF), Color(0xFFF8FAFC), Color(0xFF1864AB)),
  girl('여아', '👧', Color(0xFFFAA2C1), Color(0xFFFFF0F6), Color(0xFFFFF5F7), Color(0xFFA61E4D)),
  none('기본', '🌱', Color(0xFF20C997), Color(0xFFE6FCF5), Color(0xFFF4FDF9), Color(0xFF087F5B));

  final String label;
  final String emoji;
  final Color primary;
  final Color lightAccent;
  final Color background;
  final Color textColor;

  const BabyGender(this.label, this.emoji, this.primary, this.lightAccent, this.background, this.textColor);

  static BabyGender fromCode(String? code) {
    if (code == 'boy') return BabyGender.boy;
    if (code == 'girl') return BabyGender.girl;
    return BabyGender.none;
  }

  String get code {
    if (this == BabyGender.boy) return 'boy';
    if (this == BabyGender.girl) return 'girl';
    return 'none';
  }
}

class AppThemeController extends ChangeNotifier {
  static final AppThemeController instance = AppThemeController._();
  AppThemeController._();

  BabyGender _gender = BabyGender.none;
  BabyGender get gender => _gender;

  Color get primaryColor => _gender.primary;
  Color get lightAccentColor => _gender.lightAccent;
  Color get backgroundColor => _gender.background;
  Color get appbarTextColor => _gender.textColor;

  void setGender(BabyGender g) {
    if (_gender != g) {
      _gender = g;
      notifyListeners();
    }
  }
}

Color get appPrimaryColor => AppThemeController.instance.primaryColor;
Color get appLightAccentColor => AppThemeController.instance.lightAccentColor;
Color get appBgColor => AppThemeController.instance.backgroundColor;
Color get appTextColor => AppThemeController.instance.appbarTextColor;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.instance.init();
  runApp(const BabyFoodApp());
}

class BabyFoodApp extends StatelessWidget {
  const BabyFoodApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppThemeController.instance,
      builder: (context, _) {
        final ctrl = AppThemeController.instance;
        return MaterialApp(
          title: '또핑',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: ctrl.primaryColor,
              primary: ctrl.primaryColor,
              surface: Colors.white,
            ),
            scaffoldBackgroundColor: const Color(0xFFF8FAFC),
            appBarTheme: AppBarTheme(
              backgroundColor: Colors.white,
              foregroundColor: ctrl.appbarTextColor,
              elevation: 0,
            ),
            useMaterial3: true,
          ),
          home: const MainNavigationScreen(),
        );
      },
    );
  }
}

enum MealType {
  first('1끼', 1, Color(0xFFFF7A59), Color(0xFFFFEFEB)),
  second('2끼', 2, Color(0xFF2E7D32), Color(0xFFE8F5E9)),
  third('3끼', 3, Color(0xFF5E35B1), Color(0xFFEDE7F6)),
  snack('간식', 4, Color(0xFFF57F17), Color(0xFFFFFDE7));

  final String label;
  final int order;
  final Color primaryColor;
  final Color bgColor;
  const MealType(this.label, this.order, this.primaryColor, this.bgColor);

  static MealType fromLabel(String l) {
    if (l == '1차 식사' || l == '1끼') return MealType.first;
    if (l == '2차 식사' || l == '2끼') return MealType.second;
    if (l == '3차 식사' || l == '3끼') return MealType.third;
    if (l == '간식') return MealType.snack;
    return MealType.values.firstWhere((m) => m.label == l, orElse: () => MealType.first);
  }
}

enum FoodCategory {
  grain('곡류', 1, Color(0xFFFFF3CD), Color(0xFF856404)),
  meat('단백질', 2, Color(0xFFF8D7DA), Color(0xFF721C24)),
  vegetable('채소', 3, Color(0xFFD4EDDA), Color(0xFF155724)),
  fruit('과일', 4, Color(0xFFD1ECF1), Color(0xFF0C5460)),
  etc('기타', 5, Color(0xFFE2E3E5), Color(0xFF383D41));

  final String label;
  final int sortOrder;
  final Color bgColor;
  final Color textColor;
  const FoodCategory(this.label, this.sortOrder, this.bgColor, this.textColor);

  static FoodCategory fromLabel(String l) =>
      FoodCategory.values.firstWhere((c) => c.label == l, orElse: () => FoodCategory.etc);
}

String getFoodEmoji(String name) {
  final n = name.trim().toLowerCase();
  if (n.contains('쌀죽') || n.contains('쌀')) return '🍚';
  if (n.contains('오트밀')) return '🥣';
  if (n.contains('현미') || n.contains('밀가루')) return '🌾';
  if (n.contains('소고기') || n.contains('우둔살') || n.contains('홍두깨') || n.contains('설도') || (n.contains('안심') && !n.contains('닭'))) return '🥩';
  if (n.contains('닭')) return '🍗';
  if (n.contains('단호박') || n.contains('호박')) return '🎃';
  if (n.contains('브로콜리') || n.contains('콜리플라워')) return '🥦';
  if (n.contains('당근')) return '🥕';
  if (n.contains('애호박') || n.contains('오이')) return '🥒';
  if (n.contains('감자')) return '🥔';
  if (n.contains('고구마')) return '🍠';
  if (n.contains('사과')) return '🍎';
  if (n.contains('바나나')) return '🍌';
  if (n.contains('배')) return '🍐';
  if (n.contains('계란') || n.contains('달걀') || n.contains('노른자') || n.contains('난황') || n.contains('난백')) return '🥚';
  if (n.contains('두부') || n.contains('대두') || n.contains('콩') || n.contains('완두콩')) return '🫘';
  if (n.contains('청경채') || n.contains('양배추') || n.contains('배추') || n.contains('시금치')) return '🥬';
  if (n.contains('부추')) return '🌿';
  if (n.contains('밤')) return '🌰';
  if (n.contains('자두')) return '🟣';
  if (n.contains('복숭아')) return '🍑';
  if (n.contains('무')) return '🥣';
  if (n.contains('파프리카')) return '🫑';
  if (n.contains('버섯')) return '🍄';
  if (n.contains('비타민')) return '🥗';
  if (n.contains('땅콩') || n.contains('견과')) return '🥜';
  if (n.contains('우유') || n.contains('치즈') || n.contains('요거트')) return '🧀';
  if (n.contains('생선') || n.contains('대구') || n.contains('가자미') || n.contains('연어')) return '🐟';
  if (n.contains('새우')) return '🦐';
  if (n.contains('참깨') || n.contains('깨')) return '🌱';
  return '🥄';
}

FoodCategory guessCategoryByName(String name) {
  final n = name.trim();
  if (n.contains('쌀') || n.contains('오트밀') || n.contains('오트') || n.contains('현미') || n.contains('보리') || n.contains('귀리') || n.contains('찹쌀') || n.contains('밀가루') || n.contains('배죽') || n.contains('미음') || n.contains('진밥')) return FoodCategory.grain;
  if (n.contains('소고기') || n.contains('쇠고기') || n.contains('우둔') || n.contains('홍두깨') || n.contains('설도') || n.contains('안심') || n.contains('닭') || n.contains('고기') || n.contains('계란') || n.contains('달걀') || n.contains('노른자') || n.contains('난황') || n.contains('난백') || n.contains('두부') || n.contains('대두') || n.contains('생선') || n.contains('대구') || n.contains('가자미') || n.contains('연어') || n.contains('새우') || n.contains('치즈')) return FoodCategory.meat;
  if (n.contains('사과') || (n.contains('배') && !n.contains('배죽') && !n.contains('양배추') && !n.contains('배추')) || n.contains('바나나') || n.contains('블루베리') || n.contains('자두') || n.contains('복숭아')) return FoodCategory.fruit;
  return FoodCategory.vegetable;
}

const List<String> kGrainPorridgeOptions = [
  '20배죽',
  '16배죽',
  '10배죽',
  '8배죽',
  '5배죽',
  '진밥',
  '오트밀포리지',
  '기타',
];

const List<String> kMeatCutOptions = [
  '소고기 안심(추천)',
  '우둔살',
  '홍두깨살',
  '설도',
  '닭안심',
  '닭가슴살',
  '기타',
];

const List<String> kMajorAllergenOptions = [
  '🌾 밀가루',
  '🥚 계란(난황)',
  '🥚 계란(난백)',
  '🥜 땅콩/견과',
  '🥛 우유/치즈',
  '🫘 완두콩/대두/두부',
  '🐟 생선/새우',
  '🌱 참깨',
];

const List<String> kAllergyDoseOptions = [
  '1꼬집 (맛보기)',
  '쌀 한 톨 크기',
  '새끼손톱 크기',
  '1/4 티스푼',
  '0.5g 미만',
];

/// 식재료명에서 배죽, 부위, 괄호 표기 등을 제거하고 근본 식재료(쌀, 소고기, 오트밀 등)를 추출
String getCanonicalBaseIngredient(String rawName) {
  // 1. 괄호 내용 및 짝이 안 맞는 잔여 괄호('현미)' 등) 제거
  String s = rawName.replaceAll(RegExp(r'\(.*?\)'), '').replaceAll(RegExp(r'[()]'), '').trim();
  // 2. 이모지 제거
  s = s.replaceAll(RegExp(r'[\u{1F300}-\u{1F9FF}]', unicode: true), '').trim();
  // 3. g(그램), 개수 표기 제거: '10g (1개)'
  s = s.replaceAll(RegExp(r'\s*\d+g.*$'), '').trim();
  s = s.replaceAll(RegExp(r'\s*\d+개.*$'), '').trim();

  // 숫자나 단위만 남아 식재료명이 없는 경우 무효 처리
  if (s.isEmpty || RegExp(r'^\d+').hasMatch(s)) return '';

  // 4. 이유식 대표 식재료 표준 그룹핑 (현미·오트밀 등 특수 곡류를 일반 쌀/미음/배죽보다 먼저 판별!)
  if (s.contains('현미')) return '현미';
  if (s.contains('오트밀') || s.contains('오트') || s.contains('귀리')) return '오트밀';
  if (s.contains('보리')) return '보리';
  if (s.contains('찹쌀')) return '찹쌀';
  if (s.contains('쌀') || s.contains('배죽') || s == '진밥' || s.contains('미음')) return '쌀';
  if (s.contains('소고기') || s.contains('쇠고기') || s.contains('우둔') || s.contains('홍두깨') || s.contains('설도') || (s.contains('안심') && !s.contains('닭'))) return '소고기';
  if (s.contains('닭') || s.contains('치킨')) return '닭고기';
  if (s.contains('단호박') || (s.contains('호박') && !s.contains('애호박'))) return '단호박';
  if (s.contains('애호박')) return '애호박';
  if (s.contains('청경채')) return '청경채';
  if (s.contains('양배추')) return '양배추';
  if (s.contains('브로콜리')) return '브로콜리';
  if (s.contains('사과')) return '사과';
  if (s.contains('바나나')) return '바나나';
  if (s.contains('배') && !s.contains('배죽')) return '배';
  if (s.contains('당근')) return '당근';
  if (s.contains('비트')) return '비트';
  if (s.contains('오이')) return '오이';
  if (s.contains('감자')) return '감자';
  if (s.contains('고구마')) return '고구마';
  if (s.contains('계란') || s.contains('달걀') || s.contains('노른자') || s.contains('난황') || s.contains('난백')) return '계란';
  if (s.contains('두부')) return '두부';
  if (s.contains('시금치')) return '시금치';
  if (s.contains('부추')) return '부추';
  if (s.contains('밤')) return '밤';
  if (s.contains('자두')) return '자두';
  if (s.contains('복숭아')) return '복숭아';
  if (s.contains('무') && !s.contains('미음') && !s.contains('당근')) return '무';
  if (s.contains('파프리카')) return '파프리카';
  if (s.contains('비타민')) return '비타민채';
  if (s.contains('콜리플라워')) return '콜리플라워';
  if (s.contains('완두') || s.contains('대두') || s.contains('콩')) return '완두콩';
  if (s.contains('밀가루')) return '밀가루';

  final firstWord = s.split(RegExp(r'\s+')).first.trim();
  if (firstWord.isEmpty || RegExp(r'^\d+').hasMatch(firstWord)) return '';
  return firstWord;
}

/// 영양학적 상극 궁합 모델
class NutritionalConflict {
  final String ingredient1;
  final String ingredient2;
  final String title;
  final String reason;
  final List<String> goodReplacementsFor1;
  final List<String> recommendedNewIngredients;
  final String tip;
  final String? cookingNote;

  const NutritionalConflict({
    required this.ingredient1,
    required this.ingredient2,
    required this.title,
    required this.reason,
    required this.goodReplacementsFor1,
    required this.recommendedNewIngredients,
    required this.tip,
    this.cookingNote,
  });
}

/// 소아 영양학 기반 대표 이유식 상극 조합 리스트
const List<NutritionalConflict> kNutritionalConflicts = [
  NutritionalConflict(
    ingredient1: '소고기',
    ingredient2: '시금치',
    title: '소고기 + 시금치',
    reason: '시금치의 옥살산(수산) 성분이 소고기의 핵심 영양소인 철분 흡수를 방해해요.',
    goodReplacementsFor1: ['브로콜리', '비타민채', '청경채', '애호박', '양배추', '콜리플라워'],
    recommendedNewIngredients: ['비타민채', '청경채', '파프리카'],
    tip: '소고기는 비타민 C가 풍부한 채소(브로콜리, 청경채)와 함께 먹으면 철분 흡수율이 3배 높아져요 🌱',
    cookingNote: '시금치를 끓는 물에 살짝 데친 후 찬물에 헹궈 꼭 짜주면 수용성인 수산(옥살산)의 80% 이상이 물에 녹아 빠져나갑니다. 이렇게 손질한 시금치는 소고기 철분 흡수 방해 없이 안전하게 함께 먹일 수 있습니다.',
  ),
  NutritionalConflict(
    ingredient1: '소고기',
    ingredient2: '부추',
    title: '소고기 + 부추',
    reason: '부추의 성질과 옥살산이 소고기 철분 흡수를 저해하고 아기 위장에 자극을 줄 수 있어요.',
    goodReplacementsFor1: ['애호박', '단호박', '브로콜리', '청경채'],
    recommendedNewIngredients: ['애호박', '단호박'],
    tip: '소고기에는 부드럽고 비타민이 풍부한 애호박이나 브로콜리를 곁들여보세요.',
    cookingNote: '부추는 열을 가해도 질긴 섬유질이 남아 아기 장에 부담이 될 수 있으므로, 초기/중기에는 부드러운 애호박이나 브로콜리로 대체하는 것을 권장합니다.',
  ),
  NutritionalConflict(
    ingredient1: '소고기',
    ingredient2: '고구마',
    title: '소고기 + 고구마',
    reason: '소고기와 고구마는 소화에 필요한 위산 농도가 달라 아기 위장에 가스가 차거나 소화불량을 유발할 수 있어요.',
    goodReplacementsFor1: ['감자', '단호박', '오트밀', '쌀죽'],
    recommendedNewIngredients: ['감자', '단호박'],
    tip: '소고기에는 소화가 편한 감자나 단호박이 잘 맞고, 고구마는 닭고기나 사과와 궁합이 좋아요 🍠',
    cookingNote: '소화력이 약한 초기/중기에는 가스가 찰 수 있으나, 푹 쪄서 퓨레나 푹 익힌 밥으로 만들어 소량씩 함께 급여하면 큰 부담 없이 소화가 가능합니다.',
  ),
  NutritionalConflict(
    ingredient1: '소고기',
    ingredient2: '밤',
    title: '소고기 + 밤',
    reason: '소고기와 밤은 소화 속도가 달라 아기 장에 부담을 주고 복부 팽만을 일으킬 수 있어요.',
    goodReplacementsFor1: ['감자', '단호박', '애호박'],
    recommendedNewIngredients: ['감자', '단호박'],
    tip: '소고기에는 감자나 단호박을 추천드려요.',
    cookingNote: '밤을 푹 삶아 아주 곱게 으깨어 소량 곁들이면 소화 부담을 줄일 수 있으나, 가급적 감자나 단호박을 추천합니다.',
  ),
  NutritionalConflict(
    ingredient1: '두부',
    ingredient2: '시금치',
    title: '두부 + 시금치',
    reason: '시금치의 수산(옥살산)과 두부의 칼슘이 결합해 불용성 결석을 형성하여 칼슘 흡수를 방해해요.',
    goodReplacementsFor1: ['애호박', '당근', '버섯', '배추'],
    recommendedNewIngredients: ['애호박', '표고버섯'],
    tip: '두부는 애호박이나 배추, 버섯과 함께 조리하면 칼슘과 식감을 모두 살릴 수 있어요 🥣',
    cookingNote: '시금치를 끓는 물에 살짝 데쳐 찬물에 헹구면 수산이 대부분 용출되므로, 데친 시금치를 두부와 함께 조리하시면 칼슘 손실 없이 안전합니다.',
  ),
  NutritionalConflict(
    ingredient1: '완두콩',
    ingredient2: '시금치',
    title: '완두콩(콩류) + 시금치',
    reason: '시금치의 옥살산과 콩의 칼슘이 결합하여 칼슘 흡수율을 떨어뜨려요.',
    goodReplacementsFor1: ['애호박', '당근', '단호박'],
    recommendedNewIngredients: ['애호박'],
    tip: '완두콩 등 콩류는 애호박이나 당근과 함께 먹는 것이 좋아요.',
    cookingNote: '시금치를 끓는 물에 데쳐 찬물에 헹군 후 꼭 짜서 조리하면 수산이 제거되어 안전하게 함께 섭취할 수 있습니다.',
  ),
  NutritionalConflict(
    ingredient1: '당근',
    ingredient2: '오이',
    title: '당근 + 오이',
    reason: '당근의 아스코르비나아제 효소가 오이의 비타민 C를 산화시켜 파괴해요.',
    goodReplacementsFor1: ['애호박', '단호박', '브로콜리', '양배추'],
    recommendedNewIngredients: ['애호박', '브로콜리'],
    tip: '당근과 오이는 서로 다른 끼니로 나누어 급여하거나 애호박으로 대체해보세요 🥒',
    cookingNote: '당근의 비타민 C 분해 효소(아스코르비나아제)는 열에 매우 약해 푹 삶거나 찌는 이유식 조리 과정을 거치면 완전히 파괴(불활성화)됩니다. 따라서 푹 익혀 만든 이유식에서는 비타민 C 파괴 염려 없이 안심하고 함께 먹이셔도 좋습니다!',
  ),
  NutritionalConflict(
    ingredient1: '당근',
    ingredient2: '무',
    title: '당근 + 무',
    reason: '당근의 효소가 무의 풍부한 비타민 C를 파괴할 수 있어요.',
    goodReplacementsFor1: ['애호박', '단호박', '양배추'],
    recommendedNewIngredients: ['애호박', '양배추'],
    tip: '당근과 무는 같은 끼니보다 다른 끼니로 분리 급여하는 것을 권장해요.',
    cookingNote: '당근의 아스코르비나아제 효소는 가열 조리 시 파괴되므로, 푹 삶거나 찐 이유식에서는 무의 비타민 C가 안전하게 보호되어 함께 먹여도 괜찮습니다.',
  ),
  NutritionalConflict(
    ingredient1: '닭고기',
    ingredient2: '자두',
    title: '닭고기 + 자두',
    reason: '닭고기의 성질과 자두의 강한 유기산이 장 점막을 자극해 설사나 배앓이를 일으킬 수 있어요.',
    goodReplacementsFor1: ['사과', '바나나', '단호박', '고구마'],
    recommendedNewIngredients: ['사과', '단호박'],
    tip: '닭고기는 단호박, 고구마, 사과와 함께 먹이면 단백질 흡수와 소화가 아주 잘 돼요 🍎',
    cookingNote: '자두의 산 성분은 가열해도 유지되므로, 자두는 닭고기 식단과 2~3시간 이상 간격을 두고 단독 간식으로 급여하는 것이 좋습니다.',
  ),
  NutritionalConflict(
    ingredient1: '바나나',
    ingredient2: '고구마',
    title: '바나나 + 고구마',
    reason: '둘 다 복합 전분과 불용성 섬유질이 풍부해 한 끼에 함께 먹으면 장내 발효로 가스가 많이 차요.',
    goodReplacementsFor1: ['사과', '배', '오이', '애호박'],
    recommendedNewIngredients: ['사과', '배'],
    tip: '고구마에는 상큼한 사과를, 바나나는 오트밀이나 쌀죽과 조합하는 것이 좋아요 🍌',
    cookingNote: '둘 다 전분 함량이 높아 가스가 찰 수 있으므로, 한 끼에 동시에 급여하기보다는 고구마는 식단으로, 바나나는 오후 간식으로 분리 급여하시는 것을 추천합니다.',
  ),
];

/// 식재료 리스트에서 상극 궁합이 있는지 판별 (시금치 등 공백 오탐 완벽 수정)
NutritionalConflict? checkNutritionalConflict(Iterable<String> ingredientNames) {
  final canonicalList = ingredientNames
      .map((n) => getCanonicalBaseIngredient(n).trim())
      .where((n) => n.isNotEmpty)
      .toSet();
  for (var conflict in kNutritionalConflicts) {
    final base1 = getCanonicalBaseIngredient(conflict.ingredient1);
    final base2 = getCanonicalBaseIngredient(conflict.ingredient2);
    final has1 = canonicalList.contains(base1);
    final has2 = canonicalList.contains(base2);
    if (has1 && has2) {
      return conflict;
    }
  }
  return null;
}

/// 식단 로그에서 알레르기 테스트 항목 추출 (신규 필드 또는 레거시 텍스트 대응)
String? getAllergyTestItemFromMeal(MealLog l) {
  if (l.allergyTestItem != null && l.allergyTestItem!.trim().isNotEmpty) {
    return l.allergyTestItem!.trim();
  }
  for (var ing in l.ingredients) {
    if (ing.contains('알러지') || ing.contains('알레르기')) {
      return ing.replaceAll(RegExp(r'\s*\d+g.*$'), '').trim();
    }
  }
  return null;
}

/// 아기 생년월일 기준 현재 이유식 단계 계산
String getBabyWeaningStage(DateTime? birthDate) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  int days = 182;
  if (birthDate != null) {
    days = today.difference(DateTime(birthDate.year, birthDate.month, birthDate.day)).inDays + 1;
  }
  if (days < 150) return '초기 1단계';
  if (days < 210) return '초기 2단계';
  if (days < 270) return '중기';
  if (days < 360) return '후기';
  return '완료기';
}

/// 이유식 단계 및 끼니(간식 포함)별 1회 권장 섭취량(g)
({String rangeLabel, int targetMax}) getRecommendedBowlGrams(String stage, MealType mealType) {
  if (mealType == MealType.snack) {
    return (rangeLabel: '30~50g', targetMax: 50);
  }
  switch (stage) {
    case '초기 1단계':
      return (rangeLabel: '50~80g', targetMax: 80);
    case '초기 2단계':
      return (rangeLabel: '70~100g', targetMax: 100);
    case '중기':
      return (rangeLabel: '100~120g', targetMax: 120);
    case '후기':
      return (rangeLabel: '130~150g', targetMax: 150);
    case '완료기':
      return (rangeLabel: '150~180g', targetMax: 180);
    default:
      return (rangeLabel: '80~100g', targetMax: 100);
  }
}

class TriedIngredient {
  String name;
  FoodCategory category;
  int lastUnitWeight;
  String lastReactionNote;
  bool hasAlertReaction;
  List<String> subOptions;

  TriedIngredient({
    required this.name,
    required this.category,
    required this.lastUnitWeight,
    this.lastReactionNote = '특이사항 없음',
    this.hasAlertReaction = false,
    List<String>? subOptions,
  }) : subOptions = subOptions ?? [];

  Map<String, dynamic> toJson() => {
        'name': name,
        'category': category.label,
        'lastUnitWeight': lastUnitWeight,
        'lastReactionNote': lastReactionNote,
        'hasAlertReaction': hasAlertReaction,
        'subOptions': subOptions,
      };

  factory TriedIngredient.fromJson(Map<String, dynamic> j) {
    var rawName = j['name'] as String;
    List<String> subs = List<String>.from(j['subOptions'] ?? []);
    final match = RegExp(r'^(.*?)\((.*?)\)$').firstMatch(rawName.trim());
    if (match != null) {
      rawName = match.group(1)!.trim();
      final opt = match.group(2)!.trim();
      if (opt.isNotEmpty && !subs.contains(opt)) subs.add(opt);
    }
    final base = getCanonicalBaseIngredient(rawName);
    final displayName = (base == '쌀') ? '쌀죽' : base;
    return TriedIngredient(
      name: displayName,
      category: FoodCategory.fromLabel(j['category']),
      lastUnitWeight: j['lastUnitWeight'] ?? 10,
      lastReactionNote: j['lastReactionNote'] ?? '특이사항 없음',
      hasAlertReaction: j['hasAlertReaction'] ?? false,
      subOptions: subs,
    );
  }
}

class CubeBatch {
  int unitWeight;
  int quantity;
  DateTime madeDate;
  DateTime expireDate;

  CubeBatch({
    required this.unitWeight,
    required this.quantity,
    required this.madeDate,
    required this.expireDate,
  });

  int get daysRemaining {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return DateTime(expireDate.year, expireDate.month, expireDate.day).difference(today).inDays;
  }

  String get dDayText {
    if (quantity <= 0) return '미보유';
    final d = daysRemaining;
    if (d < 0) return '만료(D+${-d})';
    if (d == 0) return 'D-Day';
    return 'D-$d';
  }

  Map<String, dynamic> toJson() => {
        'unitWeight': unitWeight,
        'quantity': quantity,
        'madeDate': madeDate.toIso8601String(),
        'expireDate': expireDate.toIso8601String(),
      };

  factory CubeBatch.fromJson(Map<String, dynamic> j) => CubeBatch(
        unitWeight: (j['unitWeight'] as num).toInt(),
        quantity: (j['quantity'] as num).toInt(),
        madeDate: DateTime.parse(j['madeDate']),
        expireDate: DateTime.parse(j['expireDate']),
      );
}

class CubeItem {
  final String id;
  String name;
  FoodCategory category;
  int unitWeight;
  int quantity;
  DateTime madeDate;
  DateTime expireDate;
  String subOption;
  bool isPlannedOnly;
  int createdAt;
  List<CubeBatch> batches;

  CubeItem({
    required this.id,
    required this.name,
    required this.category,
    required this.unitWeight,
    required this.quantity,
    required this.madeDate,
    required this.expireDate,
    this.subOption = '',
    this.isPlannedOnly = false,
    int? createdAt,
    List<CubeBatch>? batches,
  })  : createdAt = createdAt ?? DateTime.now().millisecondsSinceEpoch,
        batches = batches != null
            ? List<CubeBatch>.from(batches)
            : (!isPlannedOnly && quantity > 0
                ? [
                    CubeBatch(
                      unitWeight: unitWeight,
                      quantity: quantity,
                      madeDate: madeDate,
                      expireDate: expireDate,
                    )
                  ]
                : []) {
    if (this.batches.isNotEmpty) {
      syncSummaryFromBatches();
    }
  }

  List<CubeBatch> get activeBatches => batches.where((b) => b.quantity > 0).toList();

  bool get hasMultipleWeights => activeBatches.length > 1;

  int get totalGrams {
    if (batches.isNotEmpty) {
      return batches.fold(0, (sum, b) => sum + b.unitWeight * b.quantity);
    }
    return unitWeight * quantity;
  }

  int quantityForWeight(int w) {
    if (batches.isNotEmpty) {
      return batches.where((b) => b.unitWeight == w).fold(0, (s, b) => s + b.quantity);
    }
    return (!isPlannedOnly && unitWeight == w) ? quantity : 0;
  }

  void syncSummaryFromBatches() {
    batches.removeWhere((b) => b.quantity <= 0);
    batches.sort((a, b) {
      final expCmp = a.expireDate.compareTo(b.expireDate);
      if (expCmp != 0) return expCmp;
      final madeCmp = a.madeDate.compareTo(b.madeDate);
      if (madeCmp != 0) return madeCmp;
      return a.unitWeight.compareTo(b.unitWeight);
    });

    if (batches.isNotEmpty) {
      quantity = batches.fold(0, (s, b) => s + b.quantity);
      unitWeight = batches.first.unitWeight;
      madeDate = batches.first.madeDate;
      expireDate = batches.first.expireDate;
      isPlannedOnly = false;
    } else {
      quantity = 0;
    }
  }

  /// 용량이 같으면 합산, 용량이 다르면 단일 카드 내 별도 묶음으로 구분 보관
  void addOrMergeBatch(
    int w,
    int q,
    DateTime md,
    DateTime exp, {
    bool replaceExisting = false,
  }) {
    if (q <= 0) return;
    if (replaceExisting) {
      batches = [
        CubeBatch(unitWeight: w, quantity: q, madeDate: md, expireDate: exp),
      ];
    } else {
      // 기존에 batches가 비어 있지만 실보유 재고가 남아있던 레거시 상태 보정
      if (batches.isEmpty && !isPlannedOnly && quantity > 0) {
        batches.add(CubeBatch(
          unitWeight: unitWeight,
          quantity: quantity,
          madeDate: madeDate,
          expireDate: expireDate,
        ));
      }
      final idx = batches.indexWhere((b) => b.unitWeight == w);
      if (idx != -1) {
        batches[idx].quantity += q;
        batches[idx].madeDate = md;
        batches[idx].expireDate = exp;
      } else {
        batches.add(CubeBatch(unitWeight: w, quantity: q, madeDate: md, expireDate: exp));
      }
    }
    syncSummaryFromBatches();
  }

  /// 수량 증감: 차감 시 targetWeight 지정되면 해당 용량에서 우선 차감, 미지정 시 선입선출(FIFO) 차감
  void adjustQuantity(int delta, {int? targetWeight}) {
    if (delta == 0) return;
    if (batches.isEmpty && !isPlannedOnly && quantity > 0) {
      batches.add(CubeBatch(
        unitWeight: unitWeight,
        quantity: quantity,
        madeDate: madeDate,
        expireDate: expireDate,
      ));
    }

    if (delta > 0) {
      final idx = targetWeight != null
          ? batches.indexWhere((b) => b.unitWeight == targetWeight)
          : (batches.isNotEmpty ? batches.length - 1 : -1);
      if (idx != -1) {
        batches[idx].quantity += delta;
      } else {
        batches.add(CubeBatch(
          unitWeight: targetWeight ?? unitWeight,
          quantity: delta,
          madeDate: madeDate,
          expireDate: expireDate,
        ));
      }
      syncSummaryFromBatches();
      return;
    }

    int remainToDeduct = -delta;
    if (targetWeight != null) {
      final idx = batches.indexWhere((b) => b.unitWeight == targetWeight);
      if (idx != -1) {
        final take = remainToDeduct > batches[idx].quantity ? batches[idx].quantity : remainToDeduct;
        batches[idx].quantity -= take;
        remainToDeduct -= take;
      }
    }
    // 남은 차감량은 가장 먼저 만료되는(오래된) 묶음부터 선입선출 차감
    for (int i = 0; i < batches.length && remainToDeduct > 0; i++) {
      final take = remainToDeduct > batches[i].quantity ? batches[i].quantity : remainToDeduct;
      batches[i].quantity -= take;
      remainToDeduct -= take;
    }
    syncSummaryFromBatches();
  }

  String get displayName => subOption.isNotEmpty ? '$name ($subOption)' : name;

  int get daysRemaining {
    if (isPlannedOnly) return 999;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return DateTime(expireDate.year, expireDate.month, expireDate.day).difference(today).inDays;
  }

  String get dDayText {
    if (isPlannedOnly || quantity == 0) return '미보유';
    final d = daysRemaining;
    if (d < 0) return '만료(D+${-d})';
    if (d == 0) return 'D-Day';
    return 'D-$d';
  }

  Color get statusColor {
    if (isPlannedOnly || quantity == 0) return const Color(0xFF9C27B0);
    final d = daysRemaining;
    if (d < 0) return const Color(0xFFE53935);
    if (d <= 2) return const Color(0xFFE53935);
    return appPrimaryColor;
  }

  Color get statusBgColor {
    if (isPlannedOnly || quantity == 0) return const Color(0xFFF3E5F5);
    final d = daysRemaining;
    if (d < 0) return const Color(0xFFFFEBEE);
    if (d <= 2) return const Color(0xFFFFEBEE);
    return appLightAccentColor;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category': category.label,
        'unitWeight': unitWeight,
        'quantity': quantity,
        'madeDate': madeDate.toIso8601String(),
        'expireDate': expireDate.toIso8601String(),
        'subOption': subOption,
        'isPlannedOnly': isPlannedOnly,
        'createdAt': createdAt,
        'batches': batches.map((b) => b.toJson()).toList(),
      };

  factory CubeItem.fromJson(Map<String, dynamic> j) {
    var rawName = j['name'] as String;
    var subOpt = (j['subOption'] as String?) ?? '';
    final match = RegExp(r'^(.*?)\((.*?)\)$').firstMatch(rawName.trim());
    if (match != null && subOpt.isEmpty) {
      rawName = match.group(1)!.trim();
      subOpt = match.group(2)!.trim();
    }
    rawName = rawName.replaceAll(RegExp(r'[()]'), '').trim();
    List<CubeBatch>? parsedBatches;
    if (j['batches'] is List) {
      parsedBatches = (j['batches'] as List)
          .map((e) => CubeBatch.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    }
    return CubeItem(
      id: j['id'],
      name: rawName,
      category: FoodCategory.fromLabel(j['category']),
      unitWeight: (j['unitWeight'] as num).toInt(),
      quantity: (j['quantity'] as num).toInt(),
      madeDate: DateTime.parse(j['madeDate']),
      expireDate: DateTime.parse(j['expireDate']),
      subOption: subOpt,
      isPlannedOnly: j['isPlannedOnly'] ?? false,
      createdAt: j['createdAt'],
      batches: parsedBatches,
    );
  }
}

class MealLog {
  final String id;
  MealType mealType;
  DateTime time;
  List<String> ingredients;
  Map<String, int> cubeUsage;
  Map<String, int> cubeWeights;
  int totalGrams;
  int? eatenGrams;
  String reaction;
  bool isPlanned;
  String? allergyTestItem;
  String? allergyTestStatus; // 'passed', 'observing', 'caution'

  MealLog({
    required this.id,
    required this.mealType,
    required this.time,
    required this.ingredients,
    required this.cubeUsage,
    Map<String, int>? cubeWeights,
    required this.totalGrams,
    this.eatenGrams,
    required this.reaction,
    required this.isPlanned,
    this.allergyTestItem,
    this.allergyTestStatus,
  }) : cubeWeights = cubeWeights ?? {};

  Map<String, dynamic> toJson() => {
        'id': id,
        'mealType': mealType.label,
        'time': time.toIso8601String(),
        'ingredients': ingredients,
        'cubeUsage': cubeUsage,
        if (cubeWeights.isNotEmpty) 'cubeWeights': cubeWeights,
        'totalGrams': totalGrams,
        if (eatenGrams != null) 'eatenGrams': eatenGrams,
        'reaction': reaction,
        'isPlanned': isPlanned,
        if (allergyTestItem != null) 'allergyTestItem': allergyTestItem,
        if (allergyTestStatus != null) 'allergyTestStatus': allergyTestStatus,
      };

  factory MealLog.fromJson(Map<String, dynamic> j) => MealLog(
        id: j['id'],
        mealType: MealType.fromLabel(j['mealType']),
        time: DateTime.parse(j['time']),
        ingredients: List<String>.from(j['ingredients']),
        cubeUsage: Map<String, int>.from(j['cubeUsage'] ?? {}),
        cubeWeights: Map<String, int>.from(j['cubeWeights'] ?? {}),
        totalGrams: j['totalGrams'],
        eatenGrams: j['eatenGrams'] != null ? (j['eatenGrams'] as num).toInt() : null,
        reaction: j['reaction'],
        isPlanned: j['isPlanned'] ?? false,
        allergyTestItem: j['allergyTestItem'],
        allergyTestStatus: j['allergyTestStatus'],
      );
}

/// 아기가 이전에 경험해본 식재료인지 판별 (배죽/부위 옵션 무관하게 판별)
bool checkIsTriedIngredient({
  required String name,
  required List<TriedIngredient> triedIngredients,
  List<MealLog> mealLogs = const [],
  List<CubeItem> cubes = const [],
}) {
  final targetBase = getCanonicalBaseIngredient(name);

  // 1. 이미 등록된 먹어본 재료 목록 확인
  for (var t in triedIngredients) {
    if (getCanonicalBaseIngredient(t.name) == targetBase || t.name == name || t.name.contains(targetBase) || targetBase.contains(t.name)) {
      return true;
    }
  }

  // 2. 과거 완료된 식단 기록(isPlanned == false) 확인
  for (var m in mealLogs) {
    if (!m.isPlanned) {
      for (var ing in m.ingredients) {
        if (getCanonicalBaseIngredient(ing) == targetBase) return true;
      }
      if (m.allergyTestItem != null && getCanonicalBaseIngredient(m.allergyTestItem!) == targetBase) {
        return true;
      }
    }
  }

  // 3. 큐브 보관함에 실물로 제작되었던 큐브(!isPlannedOnly) 확인
  for (var c in cubes) {
    if (!c.isPlannedOnly) {
      if (getCanonicalBaseIngredient(c.name) == targetBase) return true;
    }
  }

  return false;
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentTabIndex = 0;
  bool _isLoading = true;

  String _babyName = '또핑';
  List<CubeItem> _cubes = [];
  List<MealLog> _mealLogs = [];
  List<TriedIngredient> _triedIngredients = [];
  DateTime? _birthDate;
  DateTime? _weaningStartDate;
  BabyGender _gender = BabyGender.none;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    _babyName = prefs.getString('baby_name') ?? '또핑';
    final cs = prefs.getString('cubes_data');
    final ms = prefs.getString('meals_data');
    final ts = prefs.getString('tried_ingredients_data');
    final bs = prefs.getString('baby_birth_date');
    final ws = prefs.getString('weaning_start_date');
    final gs = prefs.getString('baby_gender');

    if (cs != null) {
      _cubes = (jsonDecode(cs) as List).map((i) => CubeItem.fromJson(i)).toList();
    } else {
      final now = DateTime.now();
      _cubes = [
        CubeItem(
          id: '1',
          name: '쌀죽',
          category: FoodCategory.grain,
          unitWeight: 50,
          quantity: 4,
          subOption: '10배죽',
          madeDate: now.subtract(const Duration(days: 4)),
          expireDate: now.add(const Duration(days: 10)),
        ),
        CubeItem(
          id: '2',
          name: '소고기',
          category: FoodCategory.meat,
          unitWeight: 10,
          quantity: 3,
          subOption: '안심',
          madeDate: now.subtract(const Duration(days: 6)),
          expireDate: now.add(const Duration(days: 8)),
        ),
        CubeItem(
          id: '3',
          name: '청경채',
          category: FoodCategory.vegetable,
          unitWeight: 10,
          quantity: 2,
          madeDate: now.subtract(const Duration(days: 12)),
          expireDate: now.add(const Duration(days: 2)), // D-2 임박 큐브!
        ),
        CubeItem(
          id: '4',
          name: '단호박',
          category: FoodCategory.vegetable,
          unitWeight: 10,
          quantity: 5,
          madeDate: now.subtract(const Duration(days: 7)),
          expireDate: now.add(const Duration(days: 7)),
        ),
        CubeItem(
          id: '5',
          name: '사과',
          category: FoodCategory.fruit,
          unitWeight: 20,
          quantity: 2,
          madeDate: now.subtract(const Duration(days: 9)),
          expireDate: now.add(const Duration(days: 5)),
        ),
      ];
    }

    if (ms != null) {
      _mealLogs = (jsonDecode(ms) as List).map((i) => MealLog.fromJson(i)).toList();
    } else {
      final now = DateTime.now();
      _mealLogs = [
        MealLog(
          id: 'sample_meal_1',
          mealType: MealType.first,
          time: DateTime(now.year, now.month, now.day, 9, 30),
          ingredients: ['쌀죽(10배죽) 50g', '소고기(안심) 10g', '단호박 10g'],
          cubeUsage: {'1': 1, '2': 1, '4': 1},
          totalGrams: 70,
          reaction: '반응 관찰 준비 완료',
          isPlanned: true,
        ),
        MealLog(
          id: 'sample_meal_2',
          mealType: MealType.second,
          time: DateTime(now.year, now.month, now.day, 14, 0),
          ingredients: ['오트밀포리지 30g', '사과 20g'],
          cubeUsage: {'5': 1},
          totalGrams: 50,
          reaction: '완식',
          isPlanned: false,
        ),
      ];
    }

    if (ts != null) {
      _triedIngredients = (jsonDecode(ts) as List).map((i) => TriedIngredient.fromJson(i)).toList();
    }

    _sanitizeAndMigrateData();
    _syncTriedIngredients();
    _consolidateTriedIngredients();

    _birthDate = bs != null ? DateTime.parse(bs) : DateTime.now().subtract(const Duration(days: 182));
    _weaningStartDate = ws != null ? DateTime.parse(ws) : DateTime.now().subtract(const Duration(days: 32));
    _gender = BabyGender.fromCode(gs);
    AppThemeController.instance.setGender(_gender);

    setState(() => _isLoading = false);
    NotificationService.instance.syncScheduledNotifications(
      cubes: _cubes,
      mealLogs: _mealLogs,
      prefs: prefs,
    );
  }

  bool _isAlertReaction(String text) {
    return text.contains('붉어짐') || text.contains('두드러기') || text.contains('발진') || text.contains('가려움') || text.contains('설사') || text.contains('뱉어냄');
  }

  /// 데이터 정제 및 마이그레이션:
  /// 1) '대두' -> '완두콩' 단일화 (큐브, 식단, 먹어본 재료 전수 통합)
  /// 2) 식재료명 없이 "10g 1개" 등으로 남은 유령/불완전 식재료 항목 전수 자동 정제
  void _sanitizeAndMigrateData() {
    bool changed = false;

    // 1. _cubes 정제:
    //    - 이름 빈 것 제거, 짝 안 맞는 잔여 괄호('현미)' 등) 제거, '대두' -> '완두콩' 통합
    //    - 곡류(쌀/현미/오트밀 등)는 배죽(subOption)이 바뀌어도 1개 카드로 단일 통합 + ID 매핑 유지!
    final List<CubeItem> cleanCubes = [];
    final Map<String, String> idRemap = {}; // mergedOldCubeId -> keptCubeId

    for (var c in _cubes) {
      final cleanedName = c.name.replaceAll(RegExp(r'[()]'), '').trim();
      if (cleanedName != c.name) {
        c.name = cleanedName;
        changed = true;
      }
      if (c.name.isEmpty) {
        changed = true;
        continue;
      }
      if (c.name == '대두' || c.name.contains('대두')) {
        c.name = c.name.replaceAll('대두', '완두콩');
        changed = true;
      }
      if (c.subOption.contains('10배죽(권장)')) {
        c.subOption = c.subOption.replaceAll('10배죽(권장)', '10배죽');
        changed = true;
      }

      final cBase = getCanonicalBaseIngredient(c.name);
      final isGrain = c.category == FoodCategory.grain ||
          cBase == '쌀' ||
          cBase == '현미' ||
          cBase == '오트밀' ||
          cBase == '보리' ||
          cBase == '찹쌀';

      // 곡류는 배죽(subOption)이 달라도 같은 대표 곡류(쌀/현미/오트밀)끼리 1개 카드로 통합
      // 일반 재료는 이름+옵션이 같거나, 같은 대표 재료 중 한쪽이 재고 0개(소진)인 경우 통합
      final existingIdx = cleanCubes.indexWhere((item) {
        final itemBase = getCanonicalBaseIngredient(item.name);
        if (isGrain && itemBase == cBase) return true;
        if (item.name == c.name && item.subOption == c.subOption && item.isPlannedOnly == c.isPlannedOnly) {
          return true;
        }
        if (itemBase == cBase && itemBase.isNotEmpty && (item.quantity == 0 || c.quantity == 0)) {
          return true;
        }
        return false;
      });

      if (existingIdx != -1) {
        final kept = cleanCubes[existingIdx];
        idRemap[c.id] = kept.id;
        // 새로 합쳐지는 쪽이 실보유 재고가 있고 더 최신 옵션(배죽/부위)을 갖고 있으면 반영
        if (c.quantity > 0 && c.subOption.isNotEmpty && (kept.quantity == 0 || c.madeDate.isAfter(kept.madeDate))) {
          kept.subOption = c.subOption;
        }
        if (isGrain && cBase == '쌀' && kept.name != '쌀죽') {
          kept.name = '쌀죽';
        } else if (isGrain && cBase.isNotEmpty && cBase != '쌀') {
          kept.name = cBase;
        }
        if (c.batches.isNotEmpty) {
          for (final b in c.batches) {
            kept.addOrMergeBatch(b.unitWeight, b.quantity, b.madeDate, b.expireDate);
          }
        } else if (c.quantity > 0) {
          kept.addOrMergeBatch(c.unitWeight, c.quantity, c.madeDate, c.expireDate);
        }
        if (!c.isPlannedOnly) kept.isPlannedOnly = false;
        changed = true;
      } else {
        cleanCubes.add(c);
      }
    }
    _cubes = cleanCubes;

    // 2. _mealLogs 정제: 식재료명 없는 항목 제거, '현미)' 등 깨진 괄호 정제, 병합된 큐브 ID 리매핑
    for (var m in _mealLogs) {
      final List<String> cleanIngs = [];
      for (var ing in m.ingredients) {
        final trimmed = ing.trim();
        final foodName = trimmed
            .replaceAll(RegExp(r'\s*\d+g.*$'), '')
            .replaceAll(RegExp(r'\s*\(\d+개\)'), '')
            .replaceAll(RegExp(r'\s*\(\d+배죽\)'), '')
            .replaceAll(RegExp(r'\s*\d+개'), '')
            .replaceAll(RegExp(r'[()]'), '')
            .trim();

        // 식재료명 없이 '10g 1개' 등 숫자/단위만 남은 비정상 항목 삭제
        if (foodName.isEmpty || RegExp(r'^\d+g').hasMatch(foodName) || RegExp(r'^\d+개').hasMatch(foodName)) {
          changed = true;
          continue;
        }

        String unified = ing;
        if (unified.contains('대두')) {
          unified = unified.replaceAll('대두', '완두콩');
          changed = true;
        }
        if (unified.contains('10배죽(권장)')) {
          unified = unified.replaceAll('10배죽(권장)', '10배죽');
          changed = true;
        }
        // 식재료명 뒤에 붙은 짝 안 맞는 닫는 괄호 정제 (예: '현미) 30g' -> '현미 30g')
        final fixedParen = unified.replaceAllMapped(
          RegExp(r'^([^\s(]+)\)(\s)'),
          (match) => '${match.group(1)}${match.group(2)}',
        );
        if (fixedParen != unified) {
          unified = fixedParen;
          changed = true;
        }
        cleanIngs.add(unified);
      }

      if (cleanIngs.length != m.ingredients.length) {
        m.ingredients = cleanIngs;
        changed = true;
        int newTotal = 0;
        for (var ing in m.ingredients) {
          final mG = RegExp(r'(\d+)g').firstMatch(ing);
          if (mG != null) newTotal += int.tryParse(mG.group(1)!) ?? 0;
        }
        m.totalGrams = newTotal;
      } else {
        m.ingredients = cleanIngs;
      }

      // 병합된 큐브 ID를 유지된 ID로 리매핑 + 유효하지 않은 cubeUsage ID 정리
      final Map<String, int> cleanUsage = {};
      final Map<String, int> cleanWeights = {};
      m.cubeUsage.forEach((cubeId, count) {
        if (count <= 0) {
          changed = true;
          return;
        }
        final mappedId = idRemap[cubeId] ?? cubeId;
        if (mappedId != cubeId) changed = true;
        final hasCube = _cubes.any((c) => c.id == mappedId && c.name.trim().isNotEmpty);
        if (hasCube) {
          cleanUsage[mappedId] = (cleanUsage[mappedId] ?? 0) + count;
          if (m.cubeWeights.containsKey(cubeId)) {
            cleanWeights[mappedId] = m.cubeWeights[cubeId]!;
          }
        } else {
          changed = true;
        }
      });
      m.cubeUsage = cleanUsage;
      if (cleanWeights.isNotEmpty || m.cubeWeights.isNotEmpty) {
        m.cubeWeights = cleanWeights;
      }

      if (m.allergyTestItem != null && m.allergyTestItem!.contains('대두')) {
        m.allergyTestItem = m.allergyTestItem!.replaceAll('대두', '완두콩');
        changed = true;
      }
    }

    // 3. _triedIngredients 정제
    final List<TriedIngredient> cleanTried = [];
    for (var t in _triedIngredients) {
      final cleanedTName = t.name.replaceAll(RegExp(r'[()]'), '').trim();
      if (cleanedTName != t.name) {
        t.name = cleanedTName;
        changed = true;
      }
      if (t.name.isEmpty) {
        changed = true;
        continue;
      }
      if (t.name == '대두' || t.name.contains('대두')) {
        t.name = t.name.replaceAll('대두', '완두콩');
        changed = true;
      }
      for (int i = 0; i < t.subOptions.length; i++) {
        if (t.subOptions[i].contains('10배죽(권장)')) {
          t.subOptions[i] = t.subOptions[i].replaceAll('10배죽(권장)', '10배죽');
          changed = true;
        }
      }
      final existingIdx = cleanTried.indexWhere((item) =>
          item.name == t.name || getCanonicalBaseIngredient(item.name) == getCanonicalBaseIngredient(t.name));
      if (existingIdx != -1) {
        for (var opt in t.subOptions) {
          if (!cleanTried[existingIdx].subOptions.contains(opt)) {
            cleanTried[existingIdx].subOptions.add(opt);
          }
        }
        changed = true;
      } else {
        cleanTried.add(t);
      }
    }
    _triedIngredients = cleanTried;

    if (changed) {
      _saveData();
    }
  }

  void _consolidateTriedIngredients() {
    final Map<String, TriedIngredient> map = {};
    for (var t in _triedIngredients) {
      final base = getCanonicalBaseIngredient(t.name);
      final optMatch = RegExp(r'\((.*?)\)').firstMatch(t.name);
      final opt = optMatch != null ? optMatch.group(1)!.trim() : '';
      final displayName = (base == '쌀') ? '쌀죽' : base;

      if (!map.containsKey(base)) {
        final List<String> subs = List<String>.from(t.subOptions);
        if (opt.isNotEmpty && !subs.contains(opt)) subs.add(opt);
        map[base] = TriedIngredient(
          name: displayName,
          category: t.category,
          lastUnitWeight: t.lastUnitWeight,
          lastReactionNote: t.lastReactionNote,
          hasAlertReaction: t.hasAlertReaction,
          subOptions: subs,
        );
      } else {
        final existing = map[base]!;
        if (t.hasAlertReaction) existing.hasAlertReaction = true;
        if (t.lastReactionNote != '특이사항 없음') existing.lastReactionNote = t.lastReactionNote;
        if (opt.isNotEmpty && !existing.subOptions.contains(opt)) {
          existing.subOptions.add(opt);
        }
        for (var sub in t.subOptions) {
          if (!existing.subOptions.contains(sub)) existing.subOptions.add(sub);
        }
      }
    }
    _triedIngredients = map.values.toList();
  }

  void _recordTriedIngredient(String name, FoodCategory category, int unitWeight, {String? reaction, String? subOption}) {
    final cleanName = name.trim();
    if (cleanName.isEmpty) return;

    final baseName = getCanonicalBaseIngredient(cleanName);
    final displayName = (baseName == '쌀') ? '쌀죽' : baseName;

    String opt = subOption?.trim() ?? '';
    if (opt.isEmpty) {
      final optMatch = RegExp(r'\((.*?)\)').firstMatch(cleanName);
      if (optMatch != null) opt = optMatch.group(1)!.trim();
    }

    final idx = _triedIngredients.indexWhere((t) => getCanonicalBaseIngredient(t.name) == baseName);
    final hasAlert = reaction != null && _isAlertReaction(reaction);

    if (idx != -1) {
      final t = _triedIngredients[idx];
      t.name = displayName;
      t.category = category;
      t.lastUnitWeight = unitWeight;
      if (opt.isNotEmpty && !t.subOptions.contains(opt)) {
        t.subOptions.add(opt);
      }
      if (reaction != null && reaction.isNotEmpty && !reaction.contains('계획') && !reaction.contains('예정')) {
        t.lastReactionNote = reaction;
        if (hasAlert) t.hasAlertReaction = true;
      }
    } else {
      _triedIngredients.add(TriedIngredient(
        name: displayName,
        category: category,
        lastUnitWeight: unitWeight,
        lastReactionNote: (reaction != null && reaction.isNotEmpty && !reaction.contains('계획')) ? reaction : '특이사항 없음',
        hasAlertReaction: hasAlert,
        subOptions: opt.isNotEmpty ? [opt] : [],
      ));
    }
  }

  void _syncTriedIngredients() {
    for (var c in _cubes) {
      if (!c.isPlannedOnly) {
        _recordTriedIngredient(c.name, c.category, c.unitWeight, subOption: c.subOption);
      }
    }
    for (var m in _mealLogs) {
      for (var ingStr in m.ingredients) {
        final match = RegExp(r'^(.+?)\s+(\d+)g').firstMatch(ingStr.trim());
        if (match != null) {
          final parsedName = match.group(1)!.trim();
          final parsedGrams = int.tryParse(match.group(2)!) ?? 10;
          final cntMatch = RegExp(r'\((\d+)개\)').firstMatch(ingStr);
          final cnt = cntMatch != null ? (int.tryParse(cntMatch.group(1)!) ?? 1) : 1;
          final unitW = cnt > 0 ? (parsedGrams ~/ cnt) : parsedGrams;

          final existingCube = _cubes.firstWhere(
            (c) => c.name == parsedName || getCanonicalBaseIngredient(c.name) == getCanonicalBaseIngredient(parsedName),
            orElse: () => CubeItem(id: '', name: parsedName, category: guessCategoryByName(parsedName), unitWeight: unitW, quantity: 0, madeDate: DateTime.now(), expireDate: DateTime.now()),
          );

          _recordTriedIngredient(
            parsedName,
            existingCube.category,
            unitW,
            reaction: m.isPlanned ? null : m.reaction,
            subOption: existingCube.subOption,
          );
        }
      }
    }
  }

  Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('baby_name', _babyName);
    await prefs.setString('cubes_data', jsonEncode(_cubes.map((c) => c.toJson()).toList()));
    await prefs.setString('meals_data', jsonEncode(_mealLogs.map((m) => m.toJson()).toList()));
    await prefs.setString('tried_ingredients_data', jsonEncode(_triedIngredients.map((t) => t.toJson()).toList()));
    if (_birthDate != null) await prefs.setString('baby_birth_date', _birthDate!.toIso8601String());
    if (_weaningStartDate != null) await prefs.setString('weaning_start_date', _weaningStartDate!.toIso8601String());
    await prefs.setString('baby_gender', _gender.code);

    await NotificationService.instance.syncScheduledNotifications(
      cubes: _cubes,
      mealLogs: _mealLogs,
      prefs: prefs,
    );
  }

  void _extendCubeExpiry(CubeItem cube, int addDays) {
    setState(() {
      if (cube.batches.isNotEmpty) {
        cube.batches.first.expireDate = cube.batches.first.expireDate.add(Duration(days: addDays));
        cube.syncSummaryFromBatches();
      } else {
        cube.expireDate = cube.expireDate.add(Duration(days: addDays));
      }
    });
    _saveData();
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('✅ [${cube.displayName}] 소비기한이 +$addDays일 연장되었습니다.'),
        backgroundColor: const Color(0xFFD97706),
      ),
    );
  }

  void _handleDiscardOrDeleteCube(CubeItem targetCube, {required bool isDiscardOnly}) {
    final prevQty = targetCube.quantity;
    final prevBatches = targetCube.batches
        .map((b) => CubeBatch(
              unitWeight: b.unitWeight,
              quantity: b.quantity,
              madeDate: b.madeDate,
              expireDate: b.expireDate,
            ))
        .toList();
    final deletedIndex = _cubes.indexWhere((c) => c.id == targetCube.id);
    if (deletedIndex == -1) return;

    setState(() {
      if (!targetCube.isPlannedOnly) {
        _recordTriedIngredient(targetCube.name, targetCube.category, targetCube.unitWeight);
      }

      if (isDiscardOnly) {
        targetCube.batches.clear();
        targetCube.quantity = 0;
      } else {
        _cubes.removeAt(deletedIndex);

        // 큐브 삭제 시 예정된 식단에서도 해당 큐브 사용 및 재료 깔끔히 정리
        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);
        for (var l in _mealLogs) {
          final logDay = DateTime(l.time.year, l.time.month, l.time.day);
          final isUpcoming = logDay.isAfter(today) || (logDay.isAtSameMomentAs(today) && l.isPlanned);
          if (isUpcoming) {
            l.cubeUsage.remove(targetCube.id);
            l.cubeWeights.remove(targetCube.id);
            l.ingredients.removeWhere((ing) => ing.contains(targetCube.name) || ing.trim().isEmpty);

            int newTotal = 0;
            for (var ing in l.ingredients) {
              final m = RegExp(r'(\d+)g').firstMatch(ing);
              if (m != null) newTotal += int.tryParse(m.group(1)!) ?? 0;
            }
            l.totalGrams = newTotal;
          }
        }
      }
    });
    _saveData();

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(isDiscardOnly
            ? "'${targetCube.name}' 남은 큐브를 폐기(재고 0개) 처리했습니다."
            : "'${targetCube.name}' 큐브가 삭제되었습니다."),
        duration: const Duration(seconds: 5),
        action: SnackBarAction(
          label: '실행 취소',
          textColor: const Color(0xFF80CBC4),
          onPressed: () {
            setState(() {
              if (isDiscardOnly) {
                targetCube.batches = prevBatches;
                targetCube.quantity = prevQty;
                if (targetCube.batches.isNotEmpty) {
                  targetCube.syncSummaryFromBatches();
                }
              } else {
                final insertIdx = deletedIndex.clamp(0, _cubes.length);
                _cubes.insert(insertIdx, targetCube);
              }
            });
            _saveData();
          },
        ),
      ),
    );
  }

  void _editPlannedTopping(CubeItem cube, String newName, FoodCategory newCategory, int newUnitWeight, String newSubOption) {
    setState(() {
      final oldName = cube.name;

      // 1. _cubes 목록에서 대상 찾아서 수정 또는 추가
      final idx = _cubes.indexWhere((c) => c.id == cube.id || c.name == oldName);
      if (idx != -1) {
        _cubes[idx].name = newName;
        _cubes[idx].category = newCategory;
        _cubes[idx].unitWeight = newUnitWeight;
        _cubes[idx].subOption = newSubOption;
      } else {
        _cubes.add(CubeItem(
          id: cube.id.startsWith('virtual_') ? DateTime.now().millisecondsSinceEpoch.toString() : cube.id,
          name: newName,
          category: newCategory,
          unitWeight: newUnitWeight,
          quantity: 0,
          madeDate: DateTime.now(),
          expireDate: DateTime.now().add(const Duration(days: 14)),
          subOption: newSubOption,
          isPlannedOnly: true,
        ));
      }

      // 2. 예정된 식단 목록(upcoming mealLogs)에서 해당 재료명 일괄 변경
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final newDisplayName = newSubOption.isNotEmpty ? '$newName($newSubOption)' : newName;

      for (var l in _mealLogs) {
        final logDay = DateTime(l.time.year, l.time.month, l.time.day);
        final isUpcoming = logDay.isAfter(today) || (logDay.isAtSameMomentAs(today) && l.isPlanned);
        if (isUpcoming) {
          for (int i = 0; i < l.ingredients.length; i++) {
            final ing = l.ingredients[i];
            if (ing.contains(oldName)) {
              final match = RegExp(r'\s+(\d+g.*)$').firstMatch(ing);
              final suffix = match != null ? ' ${match.group(1)}' : ' ${newUnitWeight}g';
              l.ingredients[i] = '$newDisplayName$suffix';
            }
          }
        }
      }

      _recordTriedIngredient(newName, newCategory, newUnitWeight);
    });
    _saveData();
  }

  void _deletePlannedTopping(CubeItem cube) {
    setState(() {
      final targetName = cube.name;

      // 1. _cubes에서 삭제
      _cubes.removeWhere((c) => c.id == cube.id || c.name == targetName);

      // 2. 예정된 식단(upcoming mealLogs)에서도 해당 재료 및 큐브 사용 삭제
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      for (var l in _mealLogs) {
        final logDay = DateTime(l.time.year, l.time.month, l.time.day);
        final isUpcoming = logDay.isAfter(today) || (logDay.isAtSameMomentAs(today) && l.isPlanned);
        if (isUpcoming) {
          l.cubeUsage.remove(cube.id);
          l.ingredients.removeWhere((ing) => ing.contains(targetName));

          // totalGrams 재계산
          int newTotal = 0;
          for (var ing in l.ingredients) {
            final m = RegExp(r'(\d+)g').firstMatch(ing);
            if (m != null) newTotal += int.tryParse(m.group(1)!) ?? 0;
          }
          l.totalGrams = newTotal;
        }
      }
    });
    _saveData();
  }

  String _buildBabySubtitle() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    int daysFromBirth = 182;
    if (_birthDate != null) {
      daysFromBirth = today.difference(DateTime(_birthDate!.year, _birthDate!.month, _birthDate!.day)).inDays + 1;
    }
    String stage;
    if (daysFromBirth < 150) {
      stage = '초기 1단계';
    } else if (daysFromBirth < 210) {
      stage = '초기 2단계';
    } else if (daysFromBirth < 270) {
      stage = '중기';
    } else if (daysFromBirth < 360) {
      stage = '후기';
    } else {
      stage = '완료기';
    }

    int weaningDays = 32;
    if (_weaningStartDate != null) {
      weaningDays = today.difference(DateTime(_weaningStartDate!.year, _weaningStartDate!.month, _weaningStartDate!.day)).inDays + 1;
    }
    return '생후 ${daysFromBirth}일 · $stage (D+$weaningDays)';
  }

  Future<void> _showNotificationSettings() async {
    final prefs = await SharedPreferences.getInstance();
    bool pushEnabled = prefs.getBool('push_enabled') ?? true;
    bool pushLowStock = prefs.getBool('push_low_stock') ?? true;
    bool pushExpiry = prefs.getBool('push_expiry') ?? true;
    int pushHour = prefs.getInt('push_hour') ?? 9;
    int pushMinute = prefs.getInt('push_minute') ?? 0;
    NotificationStatusInfo statusInfo = await NotificationService.instance.getStatusInfo();

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          titlePadding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
          contentPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.notifications_active_rounded, color: Color(0xFF2E7D32), size: 22),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text('스마트 푸시 알림 설정', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 기기 알림 권한 & 예약 상태 진단 박스
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(11),
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: statusInfo.notificationsAllowed ? const Color(0xFFF0FDF4) : const Color(0xFFFFF1F2),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: statusInfo.notificationsAllowed ? const Color(0xFFBBF7D0) : const Color(0xFFFECDD3),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            statusInfo.notificationsAllowed ? '✅ 기기 알림 권한 정상' : '⚠️ 기기 알림 권한 필요',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: statusInfo.notificationsAllowed ? const Color(0xFF166534) : const Color(0xFF9F1239),
                            ),
                          ),
                          Text(
                            '예약 ${statusInfo.pendingCount}건 (한국시간)',
                            style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: Color(0xFF059669)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        statusInfo.exactAlarmsAllowed
                            ? '• 정확한 예약 알람 권한 허용됨 (백그라운드 수신 가능)'
                            : '• 정확한 예약 알람 권한을 허용하면 지정 시각에 딱 맞춰 도착합니다.',
                        style: const TextStyle(fontSize: 10.5, color: Color(0xFF475569)),
                      ),
                      if (!statusInfo.notificationsAllowed || !statusInfo.exactAlarmsAllowed) ...[
                        const SizedBox(height: 6),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            icon: const Icon(Icons.verified_user_outlined, size: 14),
                            label: const Text('알림 / 정확 알람 권한 허용하기', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            onPressed: () async {
                              await NotificationService.instance.requestPermissionsAgain();
                              final refreshed = await NotificationService.instance.getStatusInfo();
                              setDState(() => statusInfo = refreshed);
                            },
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('🔔 푸시 알림 수신', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          const SizedBox(height: 2),
                          Text(
                            pushEnabled ? '한국시간 기준 지정 시각에 자동 발송' : '알림 수신 끄기',
                            style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                          ),
                        ],
                      ),
                      Switch(
                        value: pushEnabled,
                        activeColor: appPrimaryColor,
                        onChanged: (val) {
                          setDState(() => pushEnabled = val);
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                if (pushEnabled) ...[
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.schedule_rounded, color: Color(0xFF475569)),
                    title: const Text('정기 알림 시간', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                    subtitle: Text(
                      '${pushHour.toString().padLeft(2, '0')}:${pushMinute.toString().padLeft(2, '0')} (한국시간 · D-1 사전예약 포함)',
                      style: const TextStyle(fontSize: 11),
                    ),
                    trailing: OutlinedButton(
                      child: const Text('시간 변경'),
                      onPressed: () async {
                        final time = await showTimePicker(
                          context: context,
                          initialTime: TimeOfDay(hour: pushHour, minute: pushMinute),
                        );
                        if (time != null) {
                          setDState(() {
                            pushHour = time.hour;
                            pushMinute = time.minute;
                          });
                        }
                      },
                    ),
                  ),
                  const Divider(),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    activeColor: appPrimaryColor,
                    title: const Text('📦 잔여 큐브 3개 이하 알림', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                    subtitle: const Text('보유 큐브가 3개 이하로 줄어들면 제작 알림 (독립 발송)', style: TextStyle(fontSize: 11)),
                    value: pushLowStock,
                    onChanged: (val) => setDState(() => pushLowStock = val ?? true),
                  ),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    activeColor: appPrimaryColor,
                    title: const Text('⏳ 소비기한 D-1 사전 예약 알림', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                    subtitle: const Text('앱을 안 열어도 각 큐브 만료 1일 전 자동 알림', style: TextStyle(fontSize: 11)),
                    value: pushExpiry,
                    onChanged: (val) => setDState(() => pushExpiry = val ?? true),
                  ),
                  const Divider(),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.bolt_rounded, size: 15),
                          label: const Text('즉시 테스트', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold)),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: appPrimaryColor,
                            side: BorderSide(color: appPrimaryColor.withOpacity(0.5)),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                          ),
                          onPressed: () async {
                            await NotificationService.instance.sendTestNotification();
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('🔔 상단 바에 즉시 테스트 알림을 보냈습니다!')),
                              );
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.timer_outlined, size: 15),
                          label: const Text('10초 뒤 예약', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF4F46E5),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                          ),
                          onPressed: () async {
                            final ok = await NotificationService.instance.scheduleTestNotificationIn10Seconds();
                            final refreshed = await NotificationService.instance.getStatusInfo();
                            setDState(() => statusInfo = refreshed);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(ok
                                      ? '⏱️ 10초 뒤 예약 알림을 등록했습니다! 앱을 닫고 10초만 기다려보세요.'
                                      : '⚠️ 예약 등록 실패: 기기 설정에서 알림 권한을 확인해주세요.'),
                                ),
                              );
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('취소', style: TextStyle(color: Color(0xFF64748B))),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: appPrimaryColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () async {
                await prefs.setBool('push_enabled', pushEnabled);
                await prefs.setBool('push_low_stock', pushLowStock);
                await prefs.setBool('push_expiry', pushExpiry);
                await prefs.setInt('push_hour', pushHour);
                await prefs.setInt('push_minute', pushMinute);

                await NotificationService.instance.syncScheduledNotifications(
                  cubes: _cubes,
                  mealLogs: _mealLogs,
                  prefs: prefs,
                );

                final refreshed = await NotificationService.instance.getStatusInfo();
                if (ctx.mounted) Navigator.pop(ctx);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('🔔 알림 설정 저장 완료! (현재 ${refreshed.pendingCount}건 예약됨)')),
                  );
                }
              },
              child: const Text('저장'),
            ),
          ],
        ),
      ),
    );
  }

  void _showSettings() {
    DateTime b = _birthDate ?? DateTime.now();
    DateTime w = _weaningStartDate ?? DateTime.now();
    BabyGender g = _gender;
    final nameCtrl = TextEditingController(text: _babyName);

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('아기 성장 & 테마 설정', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('👶 아기 이름', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                TextField(
                  controller: nameCtrl,
                  decoration: InputDecoration(
                    hintText: '아기 이름을 입력해 주세요 (예: 또핑, 로아, 하준)',
                    prefixIcon: const Icon(Icons.face_outlined, size: 18),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    isDense: true,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 14),
                const Text('🌸 테마 색상 선택 (즉시 적용)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () {
                          setDState(() => g = BabyGender.none);
                          AppThemeController.instance.setGender(BabyGender.none);
                        },
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color: g == BabyGender.none ? BabyGender.none.lightAccent : Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: g == BabyGender.none ? BabyGender.none.primary : Colors.grey.shade300,
                              width: g == BabyGender.none ? 2 : 1,
                            ),
                          ),
                          child: Column(
                            children: [
                              const Text('🌱', style: TextStyle(fontSize: 20)),
                              const SizedBox(height: 2),
                              Text('밝은 민트', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: BabyGender.none.textColor)),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: InkWell(
                        onTap: () {
                          setDState(() => g = BabyGender.boy);
                          AppThemeController.instance.setGender(BabyGender.boy);
                        },
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color: g == BabyGender.boy ? BabyGender.boy.lightAccent : Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: g == BabyGender.boy ? BabyGender.boy.primary : Colors.grey.shade300,
                              width: g == BabyGender.boy ? 2 : 1,
                            ),
                          ),
                          child: Column(
                            children: [
                              const Text('☁️', style: TextStyle(fontSize: 20)),
                              const SizedBox(height: 2),
                              Text('하늘색 (남아)', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: BabyGender.boy.textColor)),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: InkWell(
                        onTap: () {
                          setDState(() => g = BabyGender.girl);
                          AppThemeController.instance.setGender(BabyGender.girl);
                        },
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color: g == BabyGender.girl ? BabyGender.girl.lightAccent : Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: g == BabyGender.girl ? BabyGender.girl.primary : Colors.grey.shade300,
                              width: g == BabyGender.girl ? 2 : 1,
                            ),
                          ),
                          child: Column(
                            children: [
                              const Text('🎀', style: TextStyle(fontSize: 20)),
                              const SizedBox(height: 2),
                              Text('베이비핑크 (여아)', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: BabyGender.girl.textColor)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Divider(),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.cake_outlined, color: g.primary),
                  title: const Text('아기 출생일', style: TextStyle(fontSize: 13)),
                  subtitle: Text('${b.year}.${b.month}.${b.day}', style: const TextStyle(fontWeight: FontWeight.bold)),
                  trailing: OutlinedButton(
                    child: const Text('변경'),
                    onPressed: () async {
                      final p = await showDatePicker(context: context, initialDate: b, firstDate: DateTime(2020), lastDate: DateTime.now());
                      if (p != null) setDState(() => b = p);
                    },
                  ),
                ),
                const Divider(),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.restaurant_outlined, color: Color(0xFF2E7D32)),
                  title: const Text('이유식 시작일', style: TextStyle(fontSize: 13)),
                  subtitle: Text('${w.year}.${w.month}.${w.day}', style: const TextStyle(fontWeight: FontWeight.bold)),
                  trailing: OutlinedButton(
                    child: const Text('변경'),
                    onPressed: () async {
                      final p = await showDatePicker(context: context, initialDate: w, firstDate: DateTime(2020), lastDate: DateTime.now().add(const Duration(days: 30)));
                      if (p != null) setDState(() => w = p);
                    },
                  ),
                ),
                const Divider(),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF3C7),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.notifications_active_rounded, color: Color(0xFFD97706), size: 18),
                  ),
                  title: const Text('스마트 푸시 알림 설정', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                  subtitle: const Text('재고 소진(3개 이하) 및 기한 임박 알림', style: TextStyle(fontSize: 11)),
                  trailing: OutlinedButton(
                    child: const Text('설정'),
                    onPressed: () {
                      Navigator.pop(ctx);
                      _showNotificationSettings();
                    },
                  ),
                ),
                const Divider(),
                const SizedBox(height: 4),
                const Text('데이터 백업 & 복원', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.download_rounded, size: 15),
                        label: const Text('웹앱 데이터 가져오기', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          foregroundColor: appPrimaryColor,
                          side: BorderSide(color: appPrimaryColor),
                        ),
                        onPressed: () {
                          Navigator.pop(ctx);
                          _showImportDataDialog();
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.copy_rounded, size: 15),
                      label: const Text('백업 복사', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                      ),
                      onPressed: _exportDataToClipboard,
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                AppThemeController.instance.setGender(_gender);
                Navigator.pop(ctx);
              },
              child: const Text('취소'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: g.primary, foregroundColor: Colors.white),
              onPressed: () {
                setState(() {
                  _babyName = nameCtrl.text.trim().isNotEmpty ? nameCtrl.text.trim() : '또핑';
                  _birthDate = b;
                  _weaningStartDate = w;
                  _gender = g;
                });
                AppThemeController.instance.setGender(g);
                _saveData();
                Navigator.pop(ctx);
              },
              child: const Text('저장'),
            ),
          ],
        ),
      ),
    );
  }

  void _showImportDataDialog() {
    final textCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.sync_alt, color: Color(0xFF3B82F6)),
            SizedBox(width: 8),
            Text('웹앱 데이터 가져오기', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
        content: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '기존 웹앱에서 복사한 백업 데이터를 아래 입력칸에 붙여넣고 [데이터 복원]을 누르세요.\n'
                '(모든 식단 기록, 큐브 재고, 아기 날짜 설정이 즉시 복원됩니다.)',
                style: TextStyle(fontSize: 12, height: 1.5, color: Colors.black87),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: textCtrl,
                maxLines: 7,
                style: const TextStyle(fontSize: 11, fontFamily: 'monospace'),
                decoration: InputDecoration(
                  hintText: '여기에 복사한 JSON 데이터를 붙여넣으세요...',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('취소')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: appPrimaryColor, foregroundColor: Colors.white),
            onPressed: () async {
              final raw = textCtrl.text.trim();
              if (raw.isEmpty) return;
              try {
                final dynamic decoded = jsonDecode(raw);
                if (decoded is! Map<String, dynamic>) {
                  throw 'JSON 객체 형식이 아닙니다.';
                }
                final Map<String, dynamic> data = decoded;
                final prefs = await SharedPreferences.getInstance();

                if (data.containsKey('cubes_data') && data['cubes_data'] != null) {
                  final cs = data['cubes_data'] is String ? data['cubes_data'] as String : jsonEncode(data['cubes_data']);
                  await prefs.setString('cubes_data', cs);
                  _cubes = (jsonDecode(cs) as List).map((i) => CubeItem.fromJson(i)).toList();
                }
                if (data.containsKey('meals_data') && data['meals_data'] != null) {
                  final ms = data['meals_data'] is String ? data['meals_data'] as String : jsonEncode(data['meals_data']);
                  await prefs.setString('meals_data', ms);
                  _mealLogs = (jsonDecode(ms) as List).map((i) => MealLog.fromJson(i)).toList();
                }
                if (data.containsKey('tried_ingredients_data') && data['tried_ingredients_data'] != null) {
                  final ts = data['tried_ingredients_data'] is String ? data['tried_ingredients_data'] as String : jsonEncode(data['tried_ingredients_data']);
                  await prefs.setString('tried_ingredients_data', ts);
                  _triedIngredients = (jsonDecode(ts) as List).map((i) => TriedIngredient.fromJson(i)).toList();
                }
                if (data.containsKey('baby_birth_date') && data['baby_birth_date'] != null) {
                  final bs = data['baby_birth_date'].toString();
                  await prefs.setString('baby_birth_date', bs);
                  _birthDate = DateTime.tryParse(bs);
                }
                if (data.containsKey('weaning_start_date') && data['weaning_start_date'] != null) {
                  final ws = data['weaning_start_date'].toString();
                  await prefs.setString('weaning_start_date', ws);
                  _weaningStartDate = DateTime.tryParse(ws);
                }
                if (data.containsKey('baby_name') && data['baby_name'] != null) {
                  _babyName = data['baby_name'].toString();
                  await prefs.setString('baby_name', _babyName);
                }
                if (data.containsKey('baby_gender') && data['baby_gender'] != null) {
                  final gs = data['baby_gender'].toString();
                  _gender = BabyGender.fromCode(gs);
                  await prefs.setString('baby_gender', _gender.code);
                  AppThemeController.instance.setGender(_gender);
                }
                _sanitizeAndMigrateData();
                _syncTriedIngredients();
                _consolidateTriedIngredients();
                setState(() {});
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('🎉 데이터 복원 완료! (식단 ${_mealLogs.length}개, 큐브 ${_cubes.length}개)'),
                    backgroundColor: appPrimaryColor,
                  ),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('데이터 복원 실패: 올바른 백업 데이터가 아닙니다 ($e)'), backgroundColor: Colors.red),
                );
              }
            },
            child: const Text('데이터 복원하기'),
          ),
        ],
      ),
    );
  }

  void _exportDataToClipboard() async {
    final prefs = await SharedPreferences.getInstance();
    final data = {
      'baby_name': _babyName,
      'cubes_data': prefs.getString('cubes_data'),
      'meals_data': prefs.getString('meals_data'),
      'tried_ingredients_data': prefs.getString('tried_ingredients_data'),
      'baby_birth_date': prefs.getString('baby_birth_date'),
      'weaning_start_date': prefs.getString('weaning_start_date'),
      'baby_gender': _gender.code,
    };
    await Clipboard.setData(ClipboardData(text: jsonEncode(data)));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: const Text('📋 현재 데이터가 클립보드에 복사되었습니다!'), backgroundColor: appPrimaryColor),
      );
    }
  }

  void _addMealRecord({
    required MealType mealType,
    required DateTime startDate,
    required int repeatDays,
    required Map<CubeItem, int> selectedCubes,
    Map<String, int>? selectedWeights,
    required String reaction,
    String? allergyTestItem,
  }) {
    List<String> shortageWarnings = [];

    setState(() {
      final now = DateTime.now();
      final todayMidnight = DateTime(now.year, now.month, now.day);
      List<String> ingSummaries = [];
      Map<String, int> cubeUsageMap = {};
      Map<String, int> cubeWeightMap = {};
      int totalWeight = 0;

      selectedCubes.forEach((cube, count) {
        if (count > 0) {
          final chosenW = selectedWeights?[cube.id] ?? cube.unitWeight;
          final w = chosenW * count;
          totalWeight += w;
          ingSummaries.add('${cube.displayName} ${w}g (${count}개)');
          cubeUsageMap[cube.id] = count;
          cubeWeightMap[cube.id] = chosenW;

          _recordTriedIngredient(cube.name, cube.category, chosenW, reaction: reaction);

          final totalNeeded = count * repeatDays;
          final isFuture = DateTime(startDate.year, startDate.month, startDate.day).isAfter(todayMidnight);
          final ownedForWeight = cube.quantityForWeight(chosenW);
          if ((isFuture || repeatDays > 1) && ownedForWeight < totalNeeded) {
            final lack = totalNeeded - ownedForWeight;
            shortageWarnings.add('${cube.name} ${chosenW}g (${lack}개 부족)');
          }
        }
      });

      if (allergyTestItem != null && allergyTestItem.isNotEmpty) {
        final cleanAllergy = allergyTestItem.replaceAll(RegExp(r'\(.*?\)'), '').trim();
        _recordTriedIngredient(cleanAllergy, FoodCategory.etc, 0, reaction: '알레르기 소량 테스트');
      }

      for (int i = 0; i < repeatDays; i++) {
        final curDate = startDate.add(Duration(days: i));
        final isFuture = DateTime(curDate.year, curDate.month, curDate.day).isAfter(todayMidnight);

        if (!isFuture && repeatDays == 1) {
          selectedCubes.forEach((cube, count) {
            if (!cube.isPlannedOnly && count > 0) {
              final chosenW = selectedWeights?[cube.id] ?? cube.unitWeight;
              cube.adjustQuantity(-count, targetWeight: chosenW);
            }
          });
        }

        final memo = reaction.isEmpty
            ? (repeatDays > 1 ? '[${i + 1}/$repeatDays일차 계획]' : (isFuture ? '[예정] 식단 계획' : '반응 관찰 준비 완료'))
            : (repeatDays > 1 ? '[$repeatDays일 연속] $reaction' : reaction);

        _mealLogs.insert(
          0,
          MealLog(
            id: '${DateTime.now().millisecondsSinceEpoch}_$i',
            mealType: mealType,
            time: curDate,
            ingredients: List.from(ingSummaries),
            cubeUsage: Map.from(cubeUsageMap),
            cubeWeights: Map.from(cubeWeightMap),
            totalGrams: totalWeight,
            reaction: memo,
            isPlanned: isFuture || repeatDays > 1,
            allergyTestItem: allergyTestItem,
          ),
        );
      }
    });
    _saveData();

    if (shortageWarnings.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('저장 완료! 부족 재료(${shortageWarnings.join(", ")})가 [제작 필요] 탭에 자동 연동되었습니다.'),
          backgroundColor: const Color(0xFFE53935),
          duration: const Duration(seconds: 4),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('[${mealType.label}] 식단이 성공적으로 저장되었습니다.'), backgroundColor: appPrimaryColor),
      );
    }
  }

  void _completePlannedMeal(MealLog log) {
    final prevReaction = log.reaction;
    setState(() {
      final Set<String> deductedBases = {};
      final Map<String, int> updatedUsage = {};
      final Map<String, int> updatedWeights = Map<String, int>.from(log.cubeWeights);

      log.cubeUsage.forEach((cubeId, count) {
        if (count <= 0) return;
        int idx = _cubes.indexWhere((c) => c.id == cubeId);

        // ID로 찾은 큐브가 없거나 재고가 0개인데 같은 대표 식재료(예: 배죽 바뀐 현미/쌀죽)에 보유 재고가 있으면 자동 폴백 차감!
        if (idx == -1 || _cubes[idx].quantity <= 0) {
          final hintBase = idx != -1 ? getCanonicalBaseIngredient(_cubes[idx].name) : '';
          if (hintBase.isNotEmpty) {
            final fallbackIdx = _cubes.indexWhere(
              (c) => !c.isPlannedOnly && c.quantity > 0 && getCanonicalBaseIngredient(c.name) == hintBase,
            );
            if (fallbackIdx != -1) {
              idx = fallbackIdx;
            }
          }
        }

        if (idx != -1) {
          final targetCube = _cubes[idx];
          final targetW = log.cubeWeights[cubeId];
          targetCube.adjustQuantity(-count, targetWeight: targetW);
          updatedUsage[targetCube.id] = (updatedUsage[targetCube.id] ?? 0) + count;
          if (targetW != null) updatedWeights[targetCube.id] = targetW;
          deductedBases.add(getCanonicalBaseIngredient(targetCube.name));
          _recordTriedIngredient(
            targetCube.name,
            targetCube.category,
            targetW ?? targetCube.unitWeight,
            reaction: log.reaction,
          );
        }
      });

      // 과거 식단 중 cubeUsage ID가 유실됐지만 ingredients에 포함된 식재료도 대표 식재료명 기준으로 차감 보정!
      for (final ing in log.ingredients) {
        if (ing.contains('알러지') || ing.contains('알레르기')) continue;
        final base = getCanonicalBaseIngredient(ing);
        if (base.isEmpty || deductedBases.contains(base)) continue;
        final matchIdx = _cubes.indexWhere(
          (c) => !c.isPlannedOnly && c.quantity > 0 && getCanonicalBaseIngredient(c.name) == base,
        );
        if (matchIdx != -1) {
          final mC = RegExp(r'\((\d+)개\)').firstMatch(ing);
          final cnt = mC != null ? (int.tryParse(mC.group(1)!) ?? 1) : 1;
          final targetCube = _cubes[matchIdx];
          targetCube.adjustQuantity(-cnt);
          updatedUsage[targetCube.id] = (updatedUsage[targetCube.id] ?? 0) + cnt;
          deductedBases.add(base);
          _recordTriedIngredient(
            targetCube.name,
            targetCube.category,
            targetCube.unitWeight,
            reaction: log.reaction,
          );
        }
      }

      if (updatedUsage.isNotEmpty) {
        log.cubeUsage = updatedUsage;
        log.cubeWeights = updatedWeights;
      }

      log.isPlanned = false;
      // 식사 완료 시 '완식'을 자동 입력하지 않고, 계획 안내 문구만 비워 사용자가 [반응 기록]으로 직접 선택하도록 함
      if (log.reaction.startsWith('[예정]') || log.reaction.contains('계획')) {
        log.reaction = '';
      }
    });
    _saveData();
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('[${log.mealType.label}] 식사 완료! 큐브가 차감되었습니다.'),
        backgroundColor: appPrimaryColor,
        duration: const Duration(seconds: 5),
        action: SnackBarAction(
          label: '실행 취소',
          textColor: Colors.white,
          onPressed: () => _revertCompletedMeal(log, previousReaction: prevReaction),
        ),
      ),
    );
  }

  void _revertCompletedMeal(MealLog log, {String? previousReaction}) {
    if (log.isPlanned) return;
    setState(() {
      log.cubeUsage.forEach((cubeId, count) {
        if (count <= 0) return;
        final idx = _cubes.indexWhere((c) => c.id == cubeId);
        if (idx != -1) {
          final targetW = log.cubeWeights[cubeId];
          _cubes[idx].adjustQuantity(count, targetWeight: targetW);
        }
      });
      log.isPlanned = true;
      if (previousReaction != null) {
        log.reaction = previousReaction;
      } else if (log.reaction == '완식 (식사 완료)' || log.reaction.isEmpty) {
        log.reaction = '[예정] 식단 계획';
      }
    });
    _saveData();
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('↩️ [${log.time.month}/${log.time.day} ${log.mealType.label}] 식사 완료를 취소하고 차감된 큐브를 복구했습니다.'),
        backgroundColor: const Color(0xFF334155),
      ),
    );
  }

  /// 증량/용량 변경 제작 완료 후, 예정된 식단 중 기존 용량으로 잡힌 계획이 있으면 일괄 변경 팝업 제안
  void _maybePromptBulkUpgradePlannedMeals({
    required String baseName,
    required String displayName,
    required int newWeight,
  }) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final matchingCubes = _cubes.where((c) => getCanonicalBaseIngredient(c.name) == baseName).toList();

    // 예정된 식단(오늘 미완료 + 내일 이후)을 날짜순으로 정렬
    final upcomingLogs = _mealLogs.where((l) {
      final logDay = DateTime(l.time.year, l.time.month, l.time.day);
      return logDay.isAfter(today) || (logDay.isAtSameMomentAs(today) && l.isPlanned);
    }).toList()
      ..sort((a, b) => a.time.compareTo(b.time));

    int? getMealWeightForBase(MealLog l) {
      for (final mc in matchingCubes) {
        if ((l.cubeUsage[mc.id] ?? 0) > 0 && l.cubeWeights.containsKey(mc.id)) {
          return l.cubeWeights[mc.id]!;
        }
      }
      for (final ing in l.ingredients) {
        if (getCanonicalBaseIngredient(ing) == baseName) {
          final mG = RegExp(r'(\d+)g').firstMatch(ing);
          final mC = RegExp(r'\((\d+)개\)').firstMatch(ing);
          if (mG != null) {
            final totG = int.tryParse(mG.group(1)!) ?? 0;
            final cnt = mC != null ? (int.tryParse(mC.group(1)!) ?? 1) : 1;
            if (totG > 0 && cnt > 0) return totG ~/ cnt;
          }
        }
      }
      return null;
    }

    int getMealCountForBase(MealLog l) {
      int sum = 0;
      for (final mc in matchingCubes) {
        sum += (l.cubeUsage[mc.id] ?? 0);
      }
      if (sum > 0) return sum;
      int cntSum = 0;
      for (final ing in l.ingredients) {
        if (getCanonicalBaseIngredient(ing) == baseName) {
          final mC = RegExp(r'\((\d+)개\)').firstMatch(ing);
          cntSum += mC != null ? (int.tryParse(mC.group(1)!) ?? 1) : 1;
        }
      }
      return cntSum > 0 ? cntSum : 1;
    }

    // 기존 다른 용량으로 계획된 예정 식단 수집
    final List<MealLog> candidateMeals = [];
    final Set<int> oldWeightsFound = {};
    for (final l in upcomingLogs) {
      final usesBase = l.ingredients.any((ing) => getCanonicalBaseIngredient(ing) == baseName) ||
          matchingCubes.any((mc) => (l.cubeUsage[mc.id] ?? 0) > 0);
      if (!usesBase) continue;
      final mw = getMealWeightForBase(l);
      if (mw != null && mw != newWeight) {
        candidateMeals.add(l);
        oldWeightsFound.add(mw);
      }
    }

    if (candidateMeals.isEmpty) return;

    // 보관함에 아직 남아있는 기존(다른) 용량 큐브 개수 계산
    int remainingOtherWeightQty = 0;
    for (final c in matchingCubes) {
      if (c.isPlannedOnly || c.quantity <= 0) continue;
      if (c.batches.isNotEmpty) {
        for (final b in c.activeBatches) {
          if (b.unitWeight != newWeight && b.daysRemaining >= 0) {
            remainingOtherWeightQty += b.quantity;
          }
        }
      } else if (c.unitWeight != newWeight && c.daysRemaining >= 0) {
        remainingOtherWeightQty += c.quantity;
      }
    }

    // 기존 용량 큐브가 남아 있을 경우, 앞선 식단에서 남은 기존 큐브를 먼저 소진한 뒤 변경할 대상 식단 계산
    final List<MealLog> afterOldMeals = [];
    if (remainingOtherWeightQty > 0) {
      int leftOld = remainingOtherWeightQty;
      for (final l in candidateMeals) {
        final need = getMealCountForBase(l);
        if (leftOld >= need) {
          leftOld -= need;
        } else {
          leftOld = 0;
          afterOldMeals.add(l);
        }
      }
    }

    final firstDt = candidateMeals.first.time;
    final lastDt = candidateMeals.last.time;
    final dateRangeStr = (firstDt.month == lastDt.month && firstDt.day == lastDt.day)
        ? '${firstDt.month}/${firstDt.day}'
        : '${firstDt.month}/${firstDt.day} ~ ${lastDt.month}/${lastDt.day}';
    final oldWeightLabel = oldWeightsFound.map((w) => '${w}g').join(', ');

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          titlePadding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
          contentPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFEEF2FF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.trending_up_rounded, color: Color(0xFF4F46E5), size: 22),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  '이후 식단도 ${newWeight}g으로 변경할까요?',
                  style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${getFoodEmoji(baseName)} $displayName ($oldWeightLabel → ${newWeight}g)',
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '예정된 식단 중 기존 용량($oldWeightLabel)으로 잡힌 계획이 총 ${candidateMeals.length}건 ($dateRangeStr) 있습니다.',
                      style: const TextStyle(fontSize: 12, color: Color(0xFF475569), height: 1.4),
                    ),
                    if (remainingOtherWeightQty > 0) ...[
                      const SizedBox(height: 4),
                      Text(
                        '💡 보관함에 기존 용량 큐브가 ${remainingOtherWeightQty}개 남아 있어요.',
                        style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: Color(0xFFB45309)),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              if (remainingOtherWeightQty > 0 && afterOldMeals.isNotEmpty) ...[
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: appPrimaryColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 12),
                    ),
                    onPressed: () {
                      Navigator.pop(ctx);
                      _applyBulkMealWeightUpdate(afterOldMeals, baseName, displayName, newWeight);
                    },
                    child: Text(
                      '남은 ${remainingOtherWeightQty}개 먼저 쓰고 이후 ${afterOldMeals.length}건만 ${newWeight}g 변경 (추천)',
                      style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF4338CA),
                      side: const BorderSide(color: Color(0xFFC7D2FE)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                    ),
                    onPressed: () {
                      Navigator.pop(ctx);
                      _applyBulkMealWeightUpdate(candidateMeals, baseName, displayName, newWeight);
                    },
                    child: Text(
                      '예정 식단 ${candidateMeals.length}건 모두 ${newWeight}g으로 일괄 변경',
                      style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ] else ...[
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: appPrimaryColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 12),
                    ),
                    onPressed: () {
                      Navigator.pop(ctx);
                      _applyBulkMealWeightUpdate(candidateMeals, baseName, displayName, newWeight);
                    },
                    child: Text(
                      '예정 식단 ${candidateMeals.length}건 모두 ${newWeight}g으로 일괄 변경',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('기존 그대로 유지', style: TextStyle(color: Color(0xFF64748B))),
            ),
          ],
        ),
      );
    });
  }

  void _applyBulkMealWeightUpdate(
    List<MealLog> targetMeals,
    String baseName,
    String displayName,
    int newWeight,
  ) {
    final matchingCubes = _cubes.where((c) => getCanonicalBaseIngredient(c.name) == baseName).toList();
    setState(() {
      for (final l in targetMeals) {
        int usageCnt = 0;
        for (final mc in matchingCubes) {
          final cnt = l.cubeUsage[mc.id] ?? 0;
          if (cnt > 0) {
            l.cubeWeights[mc.id] = newWeight;
            usageCnt = cnt;
          }
        }

        for (int i = 0; i < l.ingredients.length; i++) {
          final ing = l.ingredients[i];
          if (getCanonicalBaseIngredient(ing) == baseName) {
            final mC = RegExp(r'\((\d+)개\)').firstMatch(ing);
            final cnt = mC != null ? (int.tryParse(mC.group(1)!) ?? (usageCnt > 0 ? usageCnt : 1)) : (usageCnt > 0 ? usageCnt : 1);
            l.ingredients[i] = '$displayName ${newWeight * cnt}g ($cnt개)';
          }
        }

        // 총 g수 자동 재계산
        int newTotal = 0;
        for (final ing in l.ingredients) {
          final mG = RegExp(r'(\d+)g').firstMatch(ing);
          if (mG != null) newTotal += int.tryParse(mG.group(1)!) ?? 0;
        }
        l.totalGrams = newTotal;
      }
    });
    _saveData();
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('✨ 예정 식단 ${targetMeals.length}건의 $baseName 용량이 ${newWeight}g으로 일괄 변경되었습니다!'),
        backgroundColor: appPrimaryColor,
      ),
    );
  }

  void _addQuickRescueMeal(DateTime date, MealType mealType, CubeItem cube) {
    setState(() {
      final todayMidnight = DateTime(date.year, date.month, date.day);
      final idx = _mealLogs.indexWhere(
        (m) => m.mealType == mealType && m.time.year == date.year && m.time.month == date.month && m.time.day == date.day,
      );

      final addedWeight = cube.unitWeight > 0 ? cube.unitWeight : 10;

      if (idx != -1) {
        final meal = _mealLogs[idx];
        meal.cubeUsage[cube.id] = (meal.cubeUsage[cube.id] ?? 0) + 1;
        meal.cubeWeights[cube.id] = addedWeight;
        meal.totalGrams += addedWeight;
        final currentCount = meal.cubeUsage[cube.id]!;
        final ingIdx = meal.ingredients.indexWhere((ing) => ing.startsWith(cube.name));
        if (ingIdx != -1) {
          meal.ingredients[ingIdx] = '${cube.displayName} ${currentCount * addedWeight}g (${currentCount}개)';
        } else {
          meal.ingredients.add('${cube.displayName} ${addedWeight}g (1개)');
        }
        if (!meal.isPlanned) {
          cube.adjustQuantity(-1, targetWeight: addedWeight);
        }
        _recordTriedIngredient(cube.name, cube.category, addedWeight, reaction: meal.reaction);
      } else {
        final now = DateTime.now();
        final isFuture = todayMidnight.isAfter(DateTime(now.year, now.month, now.day));
        final newLog = MealLog(
          id: '${DateTime.now().millisecondsSinceEpoch}',
          mealType: mealType,
          time: DateTime(date.year, date.month, date.day, 9, 30),
          ingredients: ['${cube.displayName} ${addedWeight}g (1개)'],
          cubeUsage: {cube.id: 1},
          cubeWeights: {cube.id: addedWeight},
          totalGrams: addedWeight,
          reaction: isFuture ? '[예정] 식단 계획' : '반응 관찰 준비 완료',
          isPlanned: isFuture,
        );
        if (!isFuture) {
          cube.adjustQuantity(-1, targetWeight: addedWeight);
        }
        _mealLogs.insert(0, newLog);
        _recordTriedIngredient(cube.name, cube.category, addedWeight);
      }
    });
    _saveData();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${cube.name} ${cube.unitWeight}g이 [${mealType.label}] 식단에 쏙 추가되었어요! ✨'),
        backgroundColor: appPrimaryColor,
      ),
    );
  }

  Widget _buildBottomNavItem(int index, IconData unselectedIcon, IconData selectedIcon, String label) {
    final isSelected = _currentTabIndex == index;
    return InkWell(
      onTap: () => setState(() => _currentTabIndex = index),
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSelected ? selectedIcon : unselectedIcon,
              size: 22,
              color: isSelected ? appPrimaryColor : const Color(0xFF94A3B8),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
                color: isSelected ? appTextColor : const Color(0xFF94A3B8),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(body: Center(child: CircularProgressIndicator(color: appPrimaryColor)));
    }

    return ListenableBuilder(
      listenable: AppThemeController.instance,
      builder: (context, _) => Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        // Modern Premium Header matching ui_redesign_preview.html
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(62),
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(bottom: BorderSide(color: Color(0xFFF1F5F9), width: 1)),
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          children: [
                            Text(
                              _babyName.isNotEmpty ? _babyName : '또핑',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF0F172A),
                                letterSpacing: -0.5,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: appLightAccentColor,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: appPrimaryColor.withOpacity(0.4)),
                              ),
                              child: Text(
                                '토핑 매니저',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: appTextColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _buildBabySubtitle(),
                          style: const TextStyle(
                            fontSize: 10.5,
                            color: Color(0xFF94A3B8),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        InkWell(
                          onTap: _showNotificationSettings,
                          borderRadius: BorderRadius.circular(17),
                          child: Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.circular(17),
                              border: Border.all(color: const Color(0xFFE2E8F0)),
                            ),
                            alignment: Alignment.center,
                            child: const Icon(Icons.notifications_none_rounded, size: 19, color: Color(0xFF64748B)),
                          ),
                        ),
                        const SizedBox(width: 8),
                        InkWell(
                          onTap: _showSettings,
                          borderRadius: BorderRadius.circular(17),
                          child: Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.circular(17),
                              border: Border.all(color: const Color(0xFFE2E8F0)),
                            ),
                            alignment: Alignment.center,
                            child: const Icon(Icons.settings_outlined, size: 18, color: Color(0xFF64748B)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        body: IndexedStack(
          index: _currentTabIndex,
          children: [
            MealCalendarTab(
              mealLogs: _mealLogs,
              cubes: _cubes,
              triedIngredients: _triedIngredients,
              birthDate: _birthDate,
              weaningStartDate: _weaningStartDate,
              onSwitchTab: (idx) => setState(() => _currentTabIndex = idx),
              onAddQuickRescueMeal: _addQuickRescueMeal,
              onEditMealFull: (l, t, tm, r, g, usages, ings, [allergyItem, weights]) {
                setState(() {
                  l.mealType = t;
                  l.time = tm;
                  l.reaction = r;
                  l.totalGrams = g;
                  l.cubeUsage = usages;
                  if (weights != null) {
                    l.cubeWeights = weights;
                  }
                  l.ingredients = ings;
                  if (allergyItem != null) {
                    l.allergyTestItem = allergyItem.trim().isEmpty ? null : allergyItem.trim();
                  }
                });
                _saveData();
              },
              onDeleteMeal: (l) {
                setState(() {
                  if (!l.isPlanned) {
                    l.cubeUsage.forEach((id, cnt) {
                      final i = _cubes.indexWhere((c) => c.id == id);
                      if (i != -1) {
                        _cubes[i].adjustQuantity(cnt, targetWeight: l.cubeWeights[id]);
                      }
                    });
                  }
                  _mealLogs.removeWhere((item) => item.id == l.id);
                });
                _saveData();
              },
              onCompleteMeal: _completePlannedMeal,
              onRevertCompletedMeal: _revertCompletedMeal,
              onUpdateReaction: (l, r, [eatenG]) {
                setState(() {
                  l.reaction = r;
                  l.eatenGrams = eatenG;
                  l.cubeUsage.forEach((cubeId, count) {
                    final cIdx = _cubes.indexWhere((c) => c.id == cubeId);
                    if (cIdx != -1) {
                      _recordTriedIngredient(_cubes[cIdx].name, _cubes[cIdx].category, _cubes[cIdx].unitWeight, reaction: r);
                    }
                  });
                });
                _saveData();
              },
              onUpdateAllergyResult: (l, status, note) {
                setState(() {
                  l.allergyTestStatus = status;
                  if (note.isNotEmpty) l.reaction = note;
                  final allergen = getAllergyTestItemFromMeal(l);
                  if (allergen != null && allergen.isNotEmpty) {
                    final base = getCanonicalBaseIngredient(allergen);
                    final cat = guessCategoryByName(base);
                    if (status == 'passed') {
                      _recordTriedIngredient(allergen, cat, 10, reaction: '알레르기 테스트 통과');
                      final idx = _triedIngredients.indexWhere((t) => t.name == allergen || getCanonicalBaseIngredient(t.name) == base);
                      if (idx != -1) _triedIngredients[idx].hasAlertReaction = false;
                    } else if (status == 'caution') {
                      _recordTriedIngredient(allergen, cat, 10, reaction: '알레르기 반응 주의: $note');
                      final idx = _triedIngredients.indexWhere((t) => t.name == allergen || getCanonicalBaseIngredient(t.name) == base);
                      if (idx != -1) _triedIngredients[idx].hasAlertReaction = true;
                    }
                  }
                });
                _saveData();
              },
            ),
            CubeStorageHubTab(
              cubes: _cubes,
              mealLogs: _mealLogs,
              triedIngredients: _triedIngredients,
              onUpdateQty: (c, d, [targetWeight]) {
                setState(() => c.adjustQuantity(d, targetWeight: targetWeight));
                _saveData();
              },
              onAddCube: (c) {
                c.name = c.name.replaceAll(RegExp(r'[()]'), '').trim();
                final baseName = getCanonicalBaseIngredient(c.name);
                final dispName = c.subOption.isNotEmpty ? '$baseName(${c.subOption})' : baseName;
                final isGrain = c.category == FoodCategory.grain ||
                    baseName == '쌀' ||
                    baseName == '현미' ||
                    baseName == '오트밀';
                setState(() {
                  final existingIdx = _cubes.indexWhere((item) {
                    final itemBase = getCanonicalBaseIngredient(item.name);
                    if (itemBase != baseName) return false;
                    // 곡류는 배죽이 바뀌어도 기존 카드를 그대로 유지·업데이트!
                    if (isGrain) return true;
                    return item.subOption == c.subOption && !item.isPlannedOnly;
                  });
                  if (existingIdx != -1 && !c.isPlannedOnly) {
                    if (c.subOption.isNotEmpty) {
                      _cubes[existingIdx].subOption = c.subOption;
                    }
                    _cubes[existingIdx].addOrMergeBatch(
                      c.unitWeight,
                      c.quantity,
                      c.madeDate,
                      c.expireDate,
                    );
                  } else {
                    _cubes.insert(0, c);
                  }
                  _recordTriedIngredient(c.name, c.category, c.unitWeight);
                });
                _saveData();
                if (!c.isPlannedOnly) {
                  _maybePromptBulkUpgradePlannedMeals(
                    baseName: baseName,
                    displayName: dispName,
                    newWeight: c.unitWeight,
                  );
                }
              },
              onEditCube: (c, n, cat, w, q, md, sl, subOpt, [targetBatchWeight]) {
                final prevW = targetBatchWeight ?? c.unitWeight;
                setState(() {
                  c.name = n;
                  c.category = cat;
                  c.subOption = subOpt;
                  c.isPlannedOnly = false;
                  final newExp = md.add(Duration(days: sl));
                  if (targetBatchWeight != null && c.batches.isNotEmpty) {
                    final bIdx = c.batches.indexWhere((b) => b.unitWeight == targetBatchWeight);
                    if (bIdx != -1) {
                      c.batches[bIdx].unitWeight = w;
                      c.batches[bIdx].quantity = q;
                      c.batches[bIdx].madeDate = md;
                      c.batches[bIdx].expireDate = newExp;
                    }
                    // 같은 용량으로 합쳐진 경우 병합 처리
                    final merged = <CubeBatch>[];
                    for (var b in c.batches) {
                      if (b.quantity <= 0) continue;
                      final mIdx = merged.indexWhere((m) => m.unitWeight == b.unitWeight);
                      if (mIdx != -1) {
                        merged[mIdx].quantity += b.quantity;
                        if (b.expireDate.isBefore(merged[mIdx].expireDate)) {
                          merged[mIdx].expireDate = b.expireDate;
                          merged[mIdx].madeDate = b.madeDate;
                        }
                      } else {
                        merged.add(b);
                      }
                    }
                    c.batches = merged;
                    c.syncSummaryFromBatches();
                  } else {
                    c.unitWeight = w;
                    c.quantity = q;
                    c.madeDate = md;
                    c.expireDate = newExp;
                    c.batches = q > 0
                        ? [CubeBatch(unitWeight: w, quantity: q, madeDate: md, expireDate: newExp)]
                        : [];
                    c.syncSummaryFromBatches();
                  }
                  _recordTriedIngredient(n, cat, w);
                });
                _saveData();
                if (w != prevW) {
                  final baseName = getCanonicalBaseIngredient(n);
                  final dispName = subOpt.isNotEmpty ? '$baseName($subOpt)' : baseName;
                  _maybePromptBulkUpgradePlannedMeals(
                    baseName: baseName,
                    displayName: dispName,
                    newWeight: w,
                  );
                }
              },
              onDiscardCube: (c) => _handleDiscardOrDeleteCube(c, isDiscardOnly: true),
              onDeleteCube: (c) => _handleDiscardOrDeleteCube(c, isDiscardOnly: false),
              onExtendCube: _extendCubeExpiry,
              onRestock: (c, w, q, md, sl, subOpt, [replaceExisting = false, silentBatch = false]) {
                final baseName = getCanonicalBaseIngredient(c.name);
                final canonicalDisplayBase = baseName == '쌀' ? '쌀죽' : baseName;
                final newDisplayName = subOpt.isNotEmpty ? '$canonicalDisplayBase($subOpt)' : canonicalDisplayBase;
                final isGrain = c.category == FoodCategory.grain ||
                    baseName == '쌀' ||
                    baseName == '현미' ||
                    baseName == '오트밀' ||
                    baseName == '보리' ||
                    baseName == '찹쌀';

                setState(() {
                  final newExp = md.add(Duration(days: sl));
                  CubeItem targetCube;

                  // 1) 기존 큐브 재사용 우선:
                  //    - 곡류(쌀죽/현미/오트밀 등)는 배죽(subOption)이 바뀌어도 기존 카드를 그대로 유지! (ID 보존 → 식단 차감 정상 유지)
                  //    - 일반 재료는 같은 옵션이거나, 같은 대표 재료 중 재고 0개(소진/예정)인 카드가 있으면 재사용!
                  int existingIdx = _cubes.indexWhere((item) =>
                      getCanonicalBaseIngredient(item.name) == baseName && item.subOption == subOpt);
                  if (existingIdx == -1 && isGrain) {
                    existingIdx = _cubes.indexWhere((item) => getCanonicalBaseIngredient(item.name) == baseName);
                  }
                  if (existingIdx == -1) {
                    existingIdx = _cubes.indexWhere((item) =>
                        getCanonicalBaseIngredient(item.name) == baseName &&
                        (item.isPlannedOnly || item.quantity == 0));
                  }

                  if (existingIdx != -1) {
                    targetCube = _cubes[existingIdx];
                    targetCube.name = canonicalDisplayBase;
                    if (subOpt.isNotEmpty || isGrain) {
                      targetCube.subOption = subOpt;
                    }
                    targetCube.addOrMergeBatch(
                      w,
                      q,
                      md,
                      newExp,
                      replaceExisting: replaceExisting,
                    );
                  } else {
                    targetCube = CubeItem(
                      id: DateTime.now().millisecondsSinceEpoch.toString(),
                      name: canonicalDisplayBase,
                      category: c.category,
                      unitWeight: w,
                      quantity: q,
                      madeDate: md,
                      expireDate: newExp,
                      subOption: subOpt,
                      isPlannedOnly: false,
                    );
                    _cubes.insert(0, targetCube);
                  }

                  // 2) 예정된 식단 중 이 기본 재료를 사용하는 항목의 이름/배죽 및 cubeUsage ID 동기화
                  final now = DateTime.now();
                  final today = DateTime(now.year, now.month, now.day);
                  for (var l in _mealLogs) {
                    final logDay = DateTime(l.time.year, l.time.month, l.time.day);
                    final isUpcoming = logDay.isAfter(today) || (logDay.isAtSameMomentAs(today) && l.isPlanned);
                    if (isUpcoming) {
                      bool matchedThisMeal = false;
                      int matchedCount = 0;
                      for (int i = 0; i < l.ingredients.length; i++) {
                        final ing = l.ingredients[i];
                        if (getCanonicalBaseIngredient(ing) == baseName) {
                          matchedThisMeal = true;
                          final mC = RegExp(r'\((\d+)개\)').firstMatch(ing);
                          matchedCount = mC != null ? (int.tryParse(mC.group(1)!) ?? 1) : 1;
                          final match = RegExp(r'\s+(\d+g.*)$').firstMatch(ing);
                          final suffix = match != null ? ' ${match.group(1)}' : ' ${w}g';
                          l.ingredients[i] = '$newDisplayName$suffix';
                        }
                      }
                      if (matchedThisMeal && !l.cubeUsage.containsKey(targetCube.id)) {
                        // 같은 baseName의 이전 ID가 있으면 targetCube.id로 교체
                        final staleIds = l.cubeUsage.keys.where((id) {
                          final mc = _cubes.where((item) => item.id == id);
                          return mc.isEmpty || getCanonicalBaseIngredient(mc.first.name) == baseName;
                        }).toList();
                        int movedCnt = matchedCount > 0 ? matchedCount : 1;
                        int? movedW;
                        for (final sid in staleIds) {
                          if (sid == targetCube.id) continue;
                          final oldCnt = l.cubeUsage.remove(sid);
                          if (oldCnt != null && oldCnt > 0) movedCnt = oldCnt;
                          final oldW = l.cubeWeights.remove(sid);
                          if (oldW != null) movedW = oldW;
                        }
                        l.cubeUsage[targetCube.id] = movedCnt;
                        if (movedW != null) l.cubeWeights[targetCube.id] = movedW;
                      }
                    }
                  }

                  _recordTriedIngredient(canonicalDisplayBase, c.category, w);
                });
                _saveData();
                if (!silentBatch) {
                  _maybePromptBulkUpgradePlannedMeals(
                    baseName: baseName,
                    displayName: newDisplayName,
                    newWeight: w,
                  );
                }
              },
              onEditPlannedTopping: _editPlannedTopping,
              onDeletePlannedTopping: _deletePlannedTopping,
            ),
            MealLogTab(
              cubes: _cubes,
              mealLogs: _mealLogs,
              triedIngredients: _triedIngredients,
              birthDate: _birthDate,
              weaningStartDate: _weaningStartDate,
              onSaveMeal: _addMealRecord,
              onAddCubeToStock: (c) {
                setState(() {
                  _cubes.insert(0, c);
                  if (!c.isPlannedOnly) {
                    _recordTriedIngredient(c.name, c.category, c.unitWeight);
                  }
                });
                _saveData();
              },
            ),
          ],
        ),
        // Modern Custom Bottom Navigation Bar
        bottomNavigationBar: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: Color(0xFFF1F5F9), width: 1)),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildBottomNavItem(0, Icons.calendar_today_outlined, Icons.calendar_month, '캘린더'),
                  _buildBottomNavItem(1, Icons.grid_view_outlined, Icons.grid_view_rounded, '큐브보관함'),
                  _buildBottomNavItem(2, Icons.edit_note_outlined, Icons.edit_note, '식단기록'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

String calculateDdayString(DateTime targetDate, DateTime? birthDate, DateTime? weaningStartDate) {
  final target = DateTime(targetDate.year, targetDate.month, targetDate.day);
  List<String> ddays = [];
  if (birthDate != null) {
    final diff = target.difference(DateTime(birthDate.year, birthDate.month, birthDate.day)).inDays + 1;
    if (diff > 0) ddays.add('생후 D+$diff일');
  }
  if (weaningStartDate != null) {
    final diff = target.difference(DateTime(weaningStartDate.year, weaningStartDate.month, weaningStartDate.day)).inDays + 1;
    if (diff > 0) {
      ddays.add('이유식 $diff일차');
    } else if (diff == 0) {
      ddays.add('이유식 D-Day');
    } else {
      ddays.add('이유식 D${diff - 1}');
    }
  }
  return ddays.join(' · ');
}

// ==========================================
// 1. 식단 기록 화면 (MealLogTab)
// ==========================================
class MealLogTab extends StatefulWidget {
  final List<CubeItem> cubes;
  final List<MealLog> mealLogs;
  final List<TriedIngredient> triedIngredients;
  final DateTime? birthDate;
  final DateTime? weaningStartDate;
  final Function({
    required MealType mealType,
    required DateTime startDate,
    required int repeatDays,
    required Map<CubeItem, int> selectedCubes,
    Map<String, int>? selectedWeights,
    required String reaction,
    String? allergyTestItem,
  }) onSaveMeal;
  final Function(CubeItem) onAddCubeToStock;

  const MealLogTab({
    super.key,
    required this.cubes,
    required this.mealLogs,
    required this.triedIngredients,
    required this.birthDate,
    required this.weaningStartDate,
    required this.onSaveMeal,
    required this.onAddCubeToStock,
  });

  @override
  State<MealLogTab> createState() => _MealLogTabState();
}

class _MealLogTabState extends State<MealLogTab> {
  DateTime _startDate = DateTime.now();
  DateTime _endDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();
  MealType _selectedMealType = MealType.first;
  final Map<String, int> _selectedQuantities = {};
  final Map<String, int> _selectedWeights = {};
  final Set<FoodCategory> _expandedCategories = {};
  String? _openWeightPickerCubeId;
  final TextEditingController _reactionController = TextEditingController();

  String _getCategoryEmoji(FoodCategory cat) {
    switch (cat) {
      case FoodCategory.grain: return '🌾';
      case FoodCategory.meat: return '🥩';
      case FoodCategory.vegetable: return '🥦';
      case FoodCategory.fruit: return '🍎';
      case FoodCategory.etc: return '🥄';
    }
  }

  void _showCustomWeightDialog(CubeItem cube, int currentW) {
    final ctrl = TextEditingController(text: '$currentW');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text('${cube.name} 용량 직접 입력', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: '1개 용량 (g)',
            hintText: '예: 15, 20, 35, 60',
            suffixText: 'g',
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('취소')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: appPrimaryColor, foregroundColor: Colors.white),
            onPressed: () {
              final v = int.tryParse(ctrl.text.trim());
              if (v != null && v > 0) {
                setState(() {
                  _selectedWeights[cube.id] = v;
                  if ((_selectedQuantities[cube.id] ?? 0) == 0) {
                    _selectedQuantities[cube.id] = 1;
                  }
                  _openWeightPickerCubeId = null;
                });
              }
              Navigator.pop(ctx);
            },
            child: const Text('적용'),
          ),
        ],
      ),
    );
  }

  bool _isAllergyTest = false;
  String _selectedAllergen = '🌾 밀가루';
  String _selectedAllergyDose = '1꼬집 (맛보기)';
  final TextEditingController _customAllergenController = TextEditingController();
  final TextEditingController _customDoseController = TextEditingController();


  int get _repeatDays => DateTime(_endDate.year, _endDate.month, _endDate.day).difference(DateTime(_startDate.year, _startDate.month, _startDate.day)).inDays + 1;

  void _showTriedHistoryDialog() {
    showDialog(
      context: context,
      builder: (ctx) {
        final sortedTried = List<TriedIngredient>.from(widget.triedIngredients)
          ..sort((a, b) => a.category.sortOrder.compareTo(b.category.sortOrder));

        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('먹어본 재료 다시 담기', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          content: SizedBox(
            width: double.maxFinite,
            child: sortedTried.isEmpty
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Text('아직 먹어본 식재료 이력이 없습니다.', style: TextStyle(fontSize: 13, color: Colors.grey)),
                  )
                : ListView.separated(
                    shrinkWrap: true,
                    itemCount: sortedTried.length,
                    separatorBuilder: (_, __) => const Divider(height: 1, color: Color(0xFFF1F5F9)),
                    itemBuilder: (context, idx) {
                      final item = sortedTried[idx];
                      final itemBase = getCanonicalBaseIngredient(item.name);
                      final matchingCubes = widget.cubes.where((c) => getCanonicalBaseIngredient(c.name) == itemBase && !c.isPlannedOnly).toList();
                      final totalStock = matchingCubes.fold(0, (sum, c) => sum + c.quantity);
                      final hasStock = totalStock > 0;

                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                        leading: Text(getFoodEmoji(item.name), style: const TextStyle(fontSize: 22)),
                        title: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                                  decoration: BoxDecoration(color: item.category.bgColor, borderRadius: BorderRadius.circular(6)),
                                  child: Text(item.category.label, style: TextStyle(fontSize: 9.5, color: item.category.textColor, fontWeight: FontWeight.bold)),
                                ),
                              ],
                            ),
                            if (item.subOptions.isNotEmpty) ...[
                              const SizedBox(height: 3),
                              Wrap(
                                spacing: 4,
                                runSpacing: 2,
                                children: item.subOptions.map((opt) => Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF1F5F9),
                                    borderRadius: BorderRadius.circular(4),
                                    border: Border.all(color: const Color(0xFFCBD5E1)),
                                  ),
                                  child: Text(opt, style: const TextStyle(fontSize: 9.5, color: Color(0xFF475569), fontWeight: FontWeight.w600)),
                                )).toList(),
                              ),
                            ],
                          ],
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 2),
                            Text(
                              '기존 용량 ${item.lastUnitWeight}g · ${hasStock ? "보관함 잔여 ($totalStock개)" : "현재 재고 없음"}',
                              style: TextStyle(fontSize: 11, color: hasStock ? appPrimaryColor : const Color(0xFFE53935), fontWeight: FontWeight.w600),
                            ),
                            Text(
                              item.hasAlertReaction ? '⚠️ 주의 이력: ${item.lastReactionNote}' : '✅ 과거 반응: ${item.lastReactionNote}',
                              style: TextStyle(fontSize: 11, color: item.hasAlertReaction ? Colors.red.shade700 : Colors.grey.shade600),
                            ),
                          ],
                        ),
                        trailing: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: appPrimaryColor,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            visualDensity: VisualDensity.compact,
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                          ),
                          onPressed: () {
                            if (matchingCubes.isNotEmpty) {
                              final withStock = matchingCubes.firstWhere((c) => c.quantity > 0, orElse: () => matchingCubes.first);
                              setState(() => _selectedQuantities[withStock.id] = (_selectedQuantities[withStock.id] ?? 0) + 1);
                            } else {
                              final restoredCube = CubeItem(
                                id: DateTime.now().millisecondsSinceEpoch.toString(),
                                name: item.name,
                                category: item.category,
                                unitWeight: item.lastUnitWeight,
                                quantity: 0,
                                madeDate: DateTime.now(),
                                expireDate: DateTime.now().add(const Duration(days: 14)),
                                isPlannedOnly: false,
                              );
                              widget.onAddCubeToStock(restoredCube);
                              setState(() => _selectedQuantities[restoredCube.id] = 1);
                            }
                            Navigator.pop(ctx);
                          },
                          child: const Text('담기', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                        ),
                      );
                    },
                  ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('닫기')),
          ],
        );
      },
    );
  }

  void _showAddUnregisteredDialog() {
    final nameCtrl = TextEditingController();
    final weightCtrl = TextEditingController(text: '10');
    FoodCategory cat = FoodCategory.vegetable;
    String selectedSubOption = '';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('새 식재료 직접 추가', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: '식재료명 (예: 단호박, 비트)')),
                const SizedBox(height: 12),
                DropdownButtonFormField<FoodCategory>(
                  value: cat,
                  decoration: const InputDecoration(labelText: '카테고리'),
                  items: FoodCategory.values.map((c) => DropdownMenuItem(value: c, child: Text(c.label))).toList(),
                  onChanged: (v) => setDState(() {
                    cat = v!;
                    selectedSubOption = '';
                  }),
                ),
                if (cat == FoodCategory.grain) ...[
                  const SizedBox(height: 10),
                  Text('배죽 옵션 (선택)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey.shade700)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: kGrainPorridgeOptions.map((opt) {
                      final isSel = selectedSubOption == opt;
                      return ChoiceChip(
                        label: Text(opt, style: TextStyle(fontSize: 11, fontWeight: isSel ? FontWeight.bold : FontWeight.normal, color: isSel ? Colors.white : Colors.black87)),
                        selected: isSel,
                        selectedColor: appPrimaryColor,
                        backgroundColor: const Color(0xFFF1F5F9),
                        showCheckmark: false,
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 0),
                        onSelected: (val) => setDState(() => selectedSubOption = val ? opt : ''),
                      );
                    }).toList(),
                  ),
                ] else if (cat == FoodCategory.meat) ...[
                  const SizedBox(height: 10),
                  Text('부위 옵션 (선택)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey.shade700)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: kMeatCutOptions.map((opt) {
                      final isSel = selectedSubOption == opt;
                      return ChoiceChip(
                        label: Text(opt, style: TextStyle(fontSize: 11, fontWeight: isSel ? FontWeight.bold : FontWeight.normal, color: isSel ? Colors.white : Colors.black87)),
                        selected: isSel,
                        selectedColor: appPrimaryColor,
                        backgroundColor: const Color(0xFFF1F5F9),
                        showCheckmark: false,
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 0),
                        onSelected: (val) => setDState(() => selectedSubOption = val ? opt : ''),
                      );
                    }).toList(),
                  ),
                ],
                const SizedBox(height: 12),
                TextField(controller: weightCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: '1회 권장량 (g)')),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('취소')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: appPrimaryColor, foregroundColor: Colors.white),
              onPressed: () {
                final n = nameCtrl.text.trim();
                if (n.isEmpty) return;
                final alreadyTried = widget.triedIngredients.any((t) => t.name == n);

                final newCube = CubeItem(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  name: n,
                  category: cat,
                  unitWeight: int.tryParse(weightCtrl.text) ?? 10,
                  quantity: 0,
                  madeDate: DateTime.now(),
                  expireDate: DateTime.now().add(const Duration(days: 14)),
                  subOption: selectedSubOption,
                  isPlannedOnly: !alreadyTried,
                );
                widget.onAddCubeToStock(newCube);
                setState(() => _selectedQuantities[newCube.id] = 1);
                Navigator.pop(ctx);
              },
              child: const Text('식단에 담기'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    int grainG = 0;
    int proteinG = 0;
    int veggieG = 0;
    int fruitG = 0;
    int etcG = 0;

    for (var c in widget.cubes) {
      final cnt = _selectedQuantities[c.id] ?? 0;
      if (cnt > 0) {
        final chosenW = _selectedWeights[c.id] ?? c.unitWeight;
        final w = cnt * chosenW;
        switch (c.category) {
          case FoodCategory.grain: grainG += w; break;
          case FoodCategory.meat: proteinG += w; break;
          case FoodCategory.vegetable: veggieG += w; break;
          case FoodCategory.fruit: fruitG += w; break;
          case FoodCategory.etc: etcG += w; break;
        }
      }
    }
    final totalG = grainG + proteinG + veggieG + fruitG + etcG;
    final ddayStr = calculateDdayString(_startDate, widget.birthDate, widget.weaningStartDate);

    final selectedCubeItems = widget.cubes.where((c) => (_selectedQuantities[c.id] ?? 0) > 0).toList();
    final selectedNames = selectedCubeItems.map((c) => c.name).toList();
    if (_isAllergyTest && _selectedAllergen.isNotEmpty) {
      final cleanAllergen = _selectedAllergen.replaceAll(RegExp(r'[\u{1F300}-\u{1F9FF}]\s*', unicode: true), '').trim();
      if (cleanAllergen.isNotEmpty) selectedNames.add(cleanAllergen);
    }
    final conflict = checkNutritionalConflict(selectedNames);

    CubeItem? clashingCube;
    CubeItem? ownedReplacementCube;
    if (conflict != null) {
      final base1 = getCanonicalBaseIngredient(conflict.ingredient1);
      final base2 = getCanonicalBaseIngredient(conflict.ingredient2);
      for (var c in selectedCubeItems) {
        final b = getCanonicalBaseIngredient(c.name);
        if (b == base2) {
          clashingCube = c;
          break;
        }
        if (b == base1 && clashingCube == null) {
          clashingCube = c;
        }
      }

      for (var repName in conflict.goodReplacementsFor1) {
        final repBase = getCanonicalBaseIngredient(repName);
        final match = widget.cubes.firstWhere(
          (c) => !c.isPlannedOnly && c.quantity > 0 && getCanonicalBaseIngredient(c.name) == repBase,
          orElse: () => CubeItem(id: '', name: '', category: FoodCategory.etc, unitWeight: 0, quantity: 0, madeDate: DateTime.now(), expireDate: DateTime.now()),
        );
        if (match.id.isNotEmpty && !selectedCubeItems.any((sc) => sc.id == match.id)) {
          ownedReplacementCube = match;
          break;
        }
      }
    }

    final currentStage = getBabyWeaningStage(widget.birthDate);
    final repCube = ownedReplacementCube;
    final clashCube = clashingCube;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    DateTime? getEarliestNeedDate(CubeItem c) {
      DateTime? earliest;
      for (var l in widget.mealLogs) {
        final logDay = DateTime(l.time.year, l.time.month, l.time.day);
        final isUpcoming = logDay.isAfter(today) || (logDay.isAtSameMomentAs(today) && l.isPlanned);
        if (isUpcoming) {
          final usesCube = l.cubeUsage.containsKey(c.id) || l.ingredients.any((ing) => ing.contains(c.name));
          if (usesCube) {
            if (earliest == null || l.time.isBefore(earliest)) {
              earliest = l.time;
            }
          }
        }
      }
      return earliest;
    }

    // 3. 토핑 큐브 선택 정렬: 현재 보유한 것 우선, 미보유 후순위
    // 보유 큐브: 곡류-단백질(육류)-채소-과일-기타 순
    // 미보유 큐브: 빨리 필요해지는 일정의 큐브부터 정렬
    final sortedCubes = List<CubeItem>.from(widget.cubes)
      ..sort((a, b) {
        final aOwned = !a.isPlannedOnly && a.quantity > 0;
        final bOwned = !b.isPlannedOnly && b.quantity > 0;

        // 보유한 큐브 우선, 미보유는 뒤로
        if (aOwned && !bOwned) return -1;
        if (!aOwned && bOwned) return 1;

        if (aOwned && bOwned) {
          // 보유 큐브: 곡류 -> 단백질(육류) -> 채소 -> 과일 -> 기타 순
          final catCmp = a.category.sortOrder.compareTo(b.category.sortOrder);
          if (catCmp != 0) return catCmp;
          return a.daysRemaining.compareTo(b.daysRemaining);
        } else {
          // 미보유 큐브: 빨리 필요해지는 일정의 큐브부터 정렬
          final needA = getEarliestNeedDate(a);
          final needB = getEarliestNeedDate(b);
          if (needA != null && needB != null) {
            final dateCmp = needA.compareTo(needB);
            if (dateCmp != 0) return dateCmp;
          } else if (needA != null && needB == null) {
            return -1;
          } else if (needA == null && needB != null) {
            return 1;
          }
          final catCmp = a.category.sortOrder.compareTo(b.category.sortOrder);
          if (catCmp != 0) return catCmp;
          return a.name.compareTo(b.name);
        }
      });

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. 날짜 및 기간 설정 카드 (웹앱 방식 달력 선택 + 빠른 설정)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFE2E8F0)),
              boxShadow: const [
                BoxShadow(color: Color(0x06000000), blurRadius: 6, offset: Offset(0, 2)),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: appLightAccentColor,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          alignment: Alignment.center,
                          child: const Text('📅', style: TextStyle(fontSize: 18)),
                        ),
                        const SizedBox(width: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _repeatDays > 1 ? '$_repeatDays일 연속 동일 식단' : '식단 날짜',
                              style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: appTextColor),
                            ),
                            const SizedBox(height: 1),
                            Text(
                              _repeatDays > 1 ? '${_startDate.month}/${_startDate.day} ~ ${_endDate.month}/${_endDate.day}' : '${_startDate.year}년 ${_startDate.month}월 ${_startDate.day}일',
                              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
                            ),
                          ],
                        ),
                      ],
                    ),
                    InkWell(
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: _startDate,
                          firstDate: DateTime.now().subtract(const Duration(days: 90)),
                          lastDate: DateTime.now().add(const Duration(days: 90)),
                        );
                        if (picked != null) {
                          setState(() {
                            _startDate = picked;
                            _endDate = picked;
                          });
                        }
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: appLightAccentColor,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: appPrimaryColor.withOpacity(0.4)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('📅', style: TextStyle(fontSize: 12)),
                            const SizedBox(width: 4),
                            Text('달력 선택', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: appTextColor)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.only(top: 10),
                  decoration: const BoxDecoration(
                    border: Border(top: BorderSide(color: Color(0xFFF1F5F9))),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Text('빠른 설정: ', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: Color(0xFF64748B))),
                          const SizedBox(width: 6),
                          InkWell(
                            onTap: () => setState(() => _endDate = _startDate),
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: _repeatDays == 1 ? appPrimaryColor : const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: _repeatDays == 1 ? appPrimaryColor : const Color(0xFFE2E8F0)),
                              ),
                              child: Text(
                                '하루만',
                                style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: _repeatDays == 1 ? Colors.white : const Color(0xFF475569)),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          InkWell(
                            onTap: () => setState(() => _endDate = _startDate.add(const Duration(days: 2))),
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: _repeatDays == 3 ? appPrimaryColor : const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: _repeatDays == 3 ? appPrimaryColor : const Color(0xFFE2E8F0)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.flash_on, size: 12, color: _repeatDays == 3 ? Colors.white : Colors.amber.shade800),
                                  const SizedBox(width: 2),
                                  Text(
                                    '3일 테스트',
                                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: _repeatDays == 3 ? Colors.white : const Color(0xFF475569)),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (ddayStr.isNotEmpty && _repeatDays == 1)
                        Text(ddayStr, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: appTextColor)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // 2. 끼니 선택 (1끼 / 2끼 / 3끼 / 간식)
          const Text('끼니 선택', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: Color(0xFF334155))),
          const SizedBox(height: 6),
          Row(
            children: MealType.values.map((m) {
              final isSel = _selectedMealType == m;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2.5),
                  child: InkWell(
                    onTap: () => setState(() => _selectedMealType = m),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: isSel ? appPrimaryColor : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: isSel ? appPrimaryColor : const Color(0xFFE2E8F0)),
                        boxShadow: isSel ? [BoxShadow(color: appPrimaryColor.withOpacity(0.3), blurRadius: 4, offset: const Offset(0, 1))] : null,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        m.label,
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: isSel ? Colors.white : const Color(0xFF475569)),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),

          // 3. 실시간 이유식 볼 채우기 게이지 (단계별 권장량 자동 연동)
          Builder(builder: (_) {
            final rec = getRecommendedBowlGrams(currentStage, _selectedMealType);
            final stageBadgeText = _selectedMealType == MealType.snack ? '간식' : currentStage;
            final remainFlex = (rec.targetMax - totalG).clamp(0, rec.targetMax);
            return Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFE2E8F0)),
                boxShadow: const [
                  BoxShadow(color: Color(0x06000000), blurRadius: 6, offset: Offset(0, 2)),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Text('🥣', style: TextStyle(fontSize: 16)),
                          const SizedBox(width: 6),
                          const Text('이유식 볼 채우기', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFF0F172A))),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                            decoration: BoxDecoration(
                              color: appLightAccentColor,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              stageBadgeText,
                              style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800, color: appTextColor),
                            ),
                          ),
                        ],
                      ),
                      Text(
                        '${totalG}g / 권장 ${rec.rangeLabel}',
                        style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w900, color: appTextColor),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: Container(
                      height: 9,
                      color: const Color(0xFFF1F5F9),
                      child: Row(
                        children: [
                          if (grainG > 0) Expanded(flex: grainG, child: Container(color: const Color(0xFFF59F00))),
                          if (proteinG > 0) Expanded(flex: proteinG, child: Container(color: const Color(0xFFEF4444))),
                          if (veggieG > 0) Expanded(flex: veggieG, child: Container(color: const Color(0xFF10B981))),
                          if (fruitG > 0) Expanded(flex: fruitG, child: Container(color: const Color(0xFF06B6D4))),
                          if (etcG > 0) Expanded(flex: etcG, child: Container(color: const Color(0xFF868E96))),
                          if (remainFlex > 0) Expanded(flex: remainFlex, child: const SizedBox()),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('곡류 ${grainG}g', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Color(0xFF64748B))),
                      Text('단백질 ${proteinG}g', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Color(0xFF64748B))),
                      Text('채소 ${veggieG}g', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Color(0xFF64748B))),
                      if (fruitG > 0) Text('과일 ${fruitG}g', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Color(0xFF64748B))),
                    ],
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 12),

          // 4. 토핑 큐브 선택 리스트 (카테고리별 접기/펼치기 - 기본 닫힘)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFE2E8F0)),
              boxShadow: const [
                BoxShadow(color: Color(0x06000000), blurRadius: 6, offset: Offset(0, 2)),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('토핑 큐브 선택 (${_selectedMealType.label} 기준)', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFF0F172A))),
                    const Text('카테고리 탭하여 열기 · 용량 터치 변경', style: TextStyle(fontSize: 9.5, color: Color(0xFF94A3B8))),
                  ],
                ),
                const SizedBox(height: 10),
                ...[
                  FoodCategory.grain,
                  FoodCategory.meat,
                  FoodCategory.vegetable,
                  FoodCategory.fruit,
                  FoodCategory.etc,
                ].map((cat) {
                  final catCubes = sortedCubes.where((c) => c.category == cat).toList();
                  if (catCubes.isEmpty) return const SizedBox.shrink();
                  final isOpen = _expandedCategories.contains(cat);
                  final selectedInCat = catCubes.where((c) => (_selectedQuantities[c.id] ?? 0) > 0).toList();
                  final selectedSummary = selectedInCat
                      .map((c) => '${c.name} ${_selectedQuantities[c.id]}')
                      .join(' · ');

                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isOpen ? appPrimaryColor.withOpacity(0.55) : const Color(0xFFE2E8F0),
                        width: isOpen ? 1.4 : 1.0,
                      ),
                    ),
                    child: Column(
                      children: [
                        InkWell(
                          onTap: () {
                            setState(() {
                              if (isOpen) {
                                _expandedCategories.remove(cat);
                              } else {
                                _expandedCategories.add(cat);
                              }
                            });
                          },
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            decoration: BoxDecoration(
                              color: isOpen ? appLightAccentColor.withOpacity(0.55) : const Color(0xFFF8FAFC),
                              borderRadius: isOpen
                                  ? const BorderRadius.vertical(top: Radius.circular(13))
                                  : BorderRadius.circular(13),
                            ),
                            child: Row(
                              children: [
                                Text(_getCategoryEmoji(cat), style: const TextStyle(fontSize: 15)),
                                const SizedBox(width: 6),
                                Text(
                                  cat.label,
                                  style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  '${catCubes.length}종',
                                  style: const TextStyle(fontSize: 10.5, color: Color(0xFF64748B), fontWeight: FontWeight.w600),
                                ),
                                const Spacer(),
                                if (selectedInCat.isNotEmpty)
                                  Flexible(
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                      margin: const EdgeInsets.only(right: 4),
                                      decoration: BoxDecoration(
                                        color: appLightAccentColor,
                                        borderRadius: BorderRadius.circular(999),
                                        border: Border.all(color: appPrimaryColor.withOpacity(0.35)),
                                      ),
                                      child: Text(
                                        '✓ $selectedSummary',
                                        style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800, color: appTextColor),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ),
                                Icon(
                                  isOpen ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                                  size: 18,
                                  color: isOpen ? appPrimaryColor : const Color(0xFF94A3B8),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (isOpen)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(11, 4, 11, 8),
                            child: Column(
                              children: catCubes.map((cube) {
                                final count = _selectedQuantities[cube.id] ?? 0;
                                final chosenW = _selectedWeights[cube.id] ?? cube.unitWeight;
                                final emoji = getFoodEmoji(cube.name);
                                final isOwned = !cube.isPlannedOnly && cube.quantity > 0;
                                final ownedForChosenW = cube.quantityForWeight(chosenW);
                                final isPlannedUpgrade = chosenW != cube.unitWeight && ownedForChosenW == 0;
                                final needDate = getEarliestNeedDate(cube);
                                final isPickerOpen = _openWeightPickerCubeId == cube.id;
                                final ownedBatches = cube.activeBatches;
                                final quickWeights = cube.category == FoodCategory.grain
                                    ? [30, 40, 50, 60, 70, 80]
                                    : [10, 15, 20, 25, 30];

                                return Container(
                                  padding: const EdgeInsets.symmetric(vertical: 7),
                                  decoration: const BoxDecoration(
                                    border: Border(bottom: BorderSide(color: Color(0xFFF1F5F9))),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Row(
                                              children: [
                                                Text(emoji, style: const TextStyle(fontSize: 18)),
                                                const SizedBox(width: 8),
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                    children: [
                                                      Wrap(
                                                        spacing: 4,
                                                        runSpacing: 2,
                                                        crossAxisAlignment: WrapCrossAlignment.center,
                                                        children: [
                                                          Text(cube.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F172A))),
                                                          if (cube.subOption.isNotEmpty)
                                                            Container(
                                                              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                                                              decoration: BoxDecoration(color: appLightAccentColor, borderRadius: BorderRadius.circular(4)),
                                                              child: Text(cube.subOption, style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: appTextColor)),
                                                            ),
                                                          InkWell(
                                                            onTap: () {
                                                              setState(() {
                                                                _openWeightPickerCubeId = isPickerOpen ? null : cube.id;
                                                              });
                                                            },
                                                            borderRadius: BorderRadius.circular(5),
                                                            child: Container(
                                                              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                                                              decoration: BoxDecoration(
                                                                color: isPlannedUpgrade
                                                                    ? const Color(0xFFEEF2FF)
                                                                    : (cube.hasMultipleWeights ? const Color(0xFFFEF3C7) : const Color(0xFFF1F5F9)),
                                                                borderRadius: BorderRadius.circular(5),
                                                                border: Border.all(
                                                                  color: isPlannedUpgrade
                                                                      ? const Color(0xFFC7D2FE)
                                                                      : (cube.hasMultipleWeights ? const Color(0xFFFDE68A) : const Color(0xFFCBD5E1)),
                                                                ),
                                                              ),
                                                              child: Text(
                                                                isPlannedUpgrade ? '${chosenW}g 예정 ▾' : '${chosenW}g ▾',
                                                                style: TextStyle(
                                                                  fontSize: 9.5,
                                                                  fontWeight: FontWeight.w800,
                                                                  color: isPlannedUpgrade
                                                                      ? const Color(0xFF4338CA)
                                                                      : (cube.hasMultipleWeights ? const Color(0xFF92400E) : const Color(0xFF475569)),
                                                                ),
                                                              ),
                                                            ),
                                                          ),
                                                          if (!isOwned)
                                                            Container(
                                                              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                                                              decoration: BoxDecoration(
                                                                color: const Color(0xFFFFF7ED),
                                                                borderRadius: BorderRadius.circular(4),
                                                                border: Border.all(color: const Color(0xFFFED7AA)),
                                                              ),
                                                              child: const Text('미보유', style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.bold, color: Color(0xFFC2410C))),
                                                            ),
                                                        ],
                                                      ),
                                                      const SizedBox(height: 1),
                                                      Text(
                                                        isPlannedUpgrade
                                                            ? '보유: ${cube.quantity}개 · ${chosenW}g 제작 필요 자동 연동'
                                                            : (isOwned
                                                                ? '보관함 잔여: ${cube.quantity}개 (${cube.totalGrams}g)'
                                                                : (needDate != null
                                                                    ? '미보유 · ${needDate.month}/${needDate.day} 식단 예정'
                                                                    : '미보유 · 제작 필요')),
                                                        style: TextStyle(
                                                          fontSize: 10,
                                                          fontWeight: (isOwned && !isPlannedUpgrade) ? FontWeight.normal : FontWeight.w600,
                                                          color: isPlannedUpgrade
                                                              ? const Color(0xFF4F46E5)
                                                              : (isOwned ? const Color(0xFF94A3B8) : const Color(0xFFEA580C)),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          Row(
                                            children: [
                                              InkWell(
                                                onTap: count > 0
                                                    ? () => setState(() {
                                                          if (count == 1) {
                                                            _selectedQuantities.remove(cube.id);
                                                          } else {
                                                            _selectedQuantities[cube.id] = count - 1;
                                                          }
                                                        })
                                                    : null,
                                                borderRadius: BorderRadius.circular(6),
                                                child: Container(
                                                  width: 24,
                                                  height: 24,
                                                  decoration: BoxDecoration(
                                                    color: const Color(0xFFF1F5F9),
                                                    borderRadius: BorderRadius.circular(6),
                                                  ),
                                                  alignment: Alignment.center,
                                                  child: Text('-', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: count > 0 ? const Color(0xFF334155) : const Color(0xFFCBD5E1))),
                                                ),
                                              ),
                                              Container(
                                                width: 26,
                                                alignment: Alignment.center,
                                                child: Text('$count', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                                              ),
                                              InkWell(
                                                onTap: () => setState(() => _selectedQuantities[cube.id] = count + 1),
                                                borderRadius: BorderRadius.circular(6),
                                                child: Container(
                                                  width: 24,
                                                  height: 24,
                                                  decoration: BoxDecoration(
                                                    color: appLightAccentColor,
                                                    borderRadius: BorderRadius.circular(6),
                                                  ),
                                                  alignment: Alignment.center,
                                                  child: Text('+', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: appTextColor)),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                      // 다중 용량 보유 시 빠른 1탭 토글 칩 표시
                                      if (cube.hasMultipleWeights && !isPickerOpen) ...[
                                        const SizedBox(height: 5),
                                        Padding(
                                          padding: const EdgeInsets.only(left: 26),
                                          child: Wrap(
                                            spacing: 5,
                                            runSpacing: 4,
                                            children: [
                                              ...ownedBatches.asMap().entries.map((e) {
                                                final b = e.value;
                                                final isSel = chosenW == b.unitWeight;
                                                final isOld = e.key == 0;
                                                return InkWell(
                                                  onTap: () => setState(() => _selectedWeights[cube.id] = b.unitWeight),
                                                  borderRadius: BorderRadius.circular(7),
                                                  child: Container(
                                                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                                                    decoration: BoxDecoration(
                                                      color: isSel
                                                          ? (isOld ? const Color(0xFFFEF3C7) : const Color(0xFFECFDF5))
                                                          : const Color(0xFFF8FAFC),
                                                      borderRadius: BorderRadius.circular(7),
                                                      border: Border.all(
                                                        color: isSel
                                                            ? (isOld ? const Color(0xFFF59E0B) : appPrimaryColor)
                                                            : const Color(0xFFE2E8F0),
                                                      ),
                                                    ),
                                                    child: Text(
                                                      '${isSel ? "✓ " : ""}${b.unitWeight}g (${b.quantity}개 · ${b.dDayText})',
                                                      style: TextStyle(
                                                        fontSize: 9.5,
                                                        fontWeight: isSel ? FontWeight.w800 : FontWeight.w600,
                                                        color: isSel
                                                            ? (isOld ? const Color(0xFF92400E) : const Color(0xFF065F46))
                                                            : const Color(0xFF64748B),
                                                      ),
                                                    ),
                                                  ),
                                                );
                                              }),
                                              InkWell(
                                                onTap: () => setState(() => _openWeightPickerCubeId = cube.id),
                                                borderRadius: BorderRadius.circular(7),
                                                child: Container(
                                                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                                                  decoration: BoxDecoration(
                                                    color: const Color(0xFFEEF2FF),
                                                    borderRadius: BorderRadius.circular(7),
                                                    border: Border.all(color: const Color(0xFFC7D2FE)),
                                                  ),
                                                  child: const Text('+ 다른 용량', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: Color(0xFF4338CA))),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                      // [용량 ▾] 터치 시 원터치 증량 예정 선택 박스
                                      if (isPickerOpen) ...[
                                        const SizedBox(height: 6),
                                        Container(
                                          width: double.infinity,
                                          padding: const EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFFFFBEB),
                                            borderRadius: BorderRadius.circular(10),
                                            border: Border.all(color: const Color(0xFFFDE68A)),
                                          ),
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              const Text(
                                                '⚖️ 이번 식단에 사용할 용량 선택 (미보유 용량 선택 시 제작 필요 자동 연동)',
                                                style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800, color: Color(0xFF92400E)),
                                              ),
                                              const SizedBox(height: 6),
                                              Wrap(
                                                spacing: 5,
                                                runSpacing: 5,
                                                children: [
                                                  ...ownedBatches.map((b) {
                                                    final isSel = chosenW == b.unitWeight;
                                                    return InkWell(
                                                      onTap: () => setState(() {
                                                        _selectedWeights[cube.id] = b.unitWeight;
                                                        _openWeightPickerCubeId = null;
                                                      }),
                                                      borderRadius: BorderRadius.circular(7),
                                                      child: Container(
                                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                                        decoration: BoxDecoration(
                                                          color: isSel ? const Color(0xFFF59E0B) : Colors.white,
                                                          borderRadius: BorderRadius.circular(7),
                                                          border: Border.all(color: const Color(0xFFF59E0B)),
                                                        ),
                                                        child: Text(
                                                          '${b.unitWeight}g (${b.quantity}개 보유)',
                                                          style: TextStyle(
                                                            fontSize: 10,
                                                            fontWeight: FontWeight.w800,
                                                            color: isSel ? Colors.white : const Color(0xFF92400E),
                                                          ),
                                                        ),
                                                      ),
                                                    );
                                                  }),
                                                  ...quickWeights
                                                      .where((qw) => !ownedBatches.any((b) => b.unitWeight == qw))
                                                      .map((qw) {
                                                    final isSel = chosenW == qw;
                                                    return InkWell(
                                                      onTap: () => setState(() {
                                                        _selectedWeights[cube.id] = qw;
                                                        if ((_selectedQuantities[cube.id] ?? 0) == 0) {
                                                          _selectedQuantities[cube.id] = 1;
                                                        }
                                                        _openWeightPickerCubeId = null;
                                                      }),
                                                      borderRadius: BorderRadius.circular(7),
                                                      child: Container(
                                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                                        decoration: BoxDecoration(
                                                          color: isSel ? const Color(0xFF4F46E5) : Colors.white,
                                                          borderRadius: BorderRadius.circular(7),
                                                          border: Border.all(color: isSel ? const Color(0xFF4F46E5) : const Color(0xFFCBD5E1)),
                                                        ),
                                                        child: Text(
                                                          isSel ? '✓ ${qw}g 예정' : '${qw}g',
                                                          style: TextStyle(
                                                            fontSize: 10,
                                                            fontWeight: FontWeight.w800,
                                                            color: isSel ? Colors.white : const Color(0xFF334155),
                                                          ),
                                                        ),
                                                      ),
                                                    );
                                                  }),
                                                  InkWell(
                                                    onTap: () => _showCustomWeightDialog(cube, chosenW),
                                                    borderRadius: BorderRadius.circular(7),
                                                    child: Container(
                                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                                      decoration: BoxDecoration(
                                                        color: const Color(0xFFEEF2FF),
                                                        borderRadius: BorderRadius.circular(7),
                                                        border: Border.all(color: const Color(0xFFC7D2FE)),
                                                      ),
                                                      child: const Text('+ 직접입력', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Color(0xFF4338CA))),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                      ],
                    ),
                  );
                }),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: _showTriedHistoryDialog,
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          alignment: Alignment.center,
                          child: const Text('먹어본 재료 추가', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF334155))),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: InkWell(
                        onTap: _showAddUnregisteredDialog,
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          alignment: Alignment.center,
                          child: const Text('+ 새 식재료', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF334155))),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // 5. 알레르기 테스트 추가 (소량 맛보기) 카드
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: _isAllergyTest ? const Color(0xFFFAF5FF) : Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: _isAllergyTest ? const Color(0xFFD8B4FE) : const Color(0xFFE2E8F0)),
              boxShadow: const [
                BoxShadow(color: Color(0x06000000), blurRadius: 6, offset: Offset(0, 2)),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: _isAllergyTest ? const Color(0xFFEDE9FE) : const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          alignment: Alignment.center,
                          child: const Text('🧪', style: TextStyle(fontSize: 16)),
                        ),
                        const SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('주요 알레르기 테스트 추가', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFF0F172A))),
                            Text(
                              _isAllergyTest ? '식단 총량(g)과 큐브 재고에 영향을 주지 않아요' : '밀가루, 계란, 땅콩 등 소량 맛보기 테스트',
                              style: TextStyle(fontSize: 10, color: _isAllergyTest ? const Color(0xFF7C3AED) : const Color(0xFF94A3B8)),
                            ),
                          ],
                        ),
                      ],
                    ),
                    Switch(
                      value: _isAllergyTest,
                      activeColor: const Color(0xFF7C3AED),
                      onChanged: (val) => setState(() => _isAllergyTest = val),
                    ),
                  ],
                ),
                if (_isAllergyTest) ...[
                  const SizedBox(height: 12),
                  const Text('테스트 식품 선택', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF4B5563))),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      ...kMajorAllergenOptions.map((opt) {
                        final isSel = _selectedAllergen == opt;
                        return ChoiceChip(
                          label: Text(opt, style: TextStyle(fontSize: 11, fontWeight: isSel ? FontWeight.bold : FontWeight.normal, color: isSel ? Colors.white : const Color(0xFF374151))),
                          selected: isSel,
                          selectedColor: const Color(0xFF7C3AED),
                          backgroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: BorderSide(color: isSel ? const Color(0xFF7C3AED) : const Color(0xFFE5E7EB))),
                          showCheckmark: false,
                          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
                          onSelected: (val) => setState(() => _selectedAllergen = val ? opt : ''),
                        );
                      }),
                      ChoiceChip(
                        label: Text('✏️ 직접 입력', style: TextStyle(fontSize: 11, fontWeight: _selectedAllergen == '직접 입력' ? FontWeight.bold : FontWeight.normal, color: _selectedAllergen == '직접 입력' ? Colors.white : const Color(0xFF374151))),
                        selected: _selectedAllergen == '직접 입력',
                        selectedColor: const Color(0xFF7C3AED),
                        backgroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: BorderSide(color: _selectedAllergen == '직접 입력' ? const Color(0xFF7C3AED) : const Color(0xFFE5E7EB))),
                        showCheckmark: false,
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
                        onSelected: (val) => setState(() => _selectedAllergen = val ? '직접 입력' : ''),
                      ),
                    ],
                  ),
                  if (_selectedAllergen == '직접 입력') ...[
                    const SizedBox(height: 8),
                    TextField(
                      controller: _customAllergenController,
                      style: const TextStyle(fontSize: 12),
                      decoration: InputDecoration(
                        hintText: '식품명 직접 입력 (예: 게살, 헤이즐넛)',
                        hintStyle: const TextStyle(fontSize: 11, color: Color(0xFF9CA3AF)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  const Text('테스트 용량 (극소량 권장)', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF4B5563))),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      ...kAllergyDoseOptions.map((opt) {
                        final isSel = _selectedAllergyDose == opt;
                        return ChoiceChip(
                          label: Text(opt, style: TextStyle(fontSize: 11, fontWeight: isSel ? FontWeight.bold : FontWeight.normal, color: isSel ? Colors.white : const Color(0xFF374151))),
                          selected: isSel,
                          selectedColor: const Color(0xFF8B5CF6),
                          backgroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: BorderSide(color: isSel ? const Color(0xFF8B5CF6) : const Color(0xFFE5E7EB))),
                          showCheckmark: false,
                          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
                          onSelected: (val) => setState(() => _selectedAllergyDose = val ? opt : ''),
                        );
                      }),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3E8FF),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('💡', style: TextStyle(fontSize: 12)),
                        SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            '알레르기 테스트는 병원 진료가 가능한 평일 오전에 1꼬집/쌀 한 톨 크기의 극소량으로 시작하여 반응을 관찰하는 것이 안전해요.',
                            style: TextStyle(fontSize: 10.5, color: Color(0xFF6B21A8), height: 1.35),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),

          // 6. 영양 궁합 주의 및 스마트 대체 카드
          if (conflict != null) ...[
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFFFBEB), Color(0xFFFEF3C7)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFFDE68A)),
                boxShadow: const [
                  BoxShadow(color: Color(0x08000000), blurRadius: 4, offset: Offset(0, 1)),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text('⚠️', style: TextStyle(fontSize: 15)),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          '영양 궁합 주의: ${conflict.title}',
                          style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: Color(0xFF92400E)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    conflict.reason,
                    style: const TextStyle(fontSize: 11, color: Color(0xFF78350F), height: 1.35),
                  ),
                  const SizedBox(height: 8),
                  if (repCube != null && clashCube != null) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFFCD34D)),
                      ),
                      child: Row(
                        children: [
                          Text(getFoodEmoji(repCube.name), style: const TextStyle(fontSize: 18)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      '보유 큐브 교체: ${repCube.displayName}',
                                      style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: Color(0xFF92400E)),
                                    ),
                                    const SizedBox(width: 4),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                                      decoration: BoxDecoration(color: const Color(0xFFFEF3C7), borderRadius: BorderRadius.circular(4)),
                                      child: Text('잔여 ${repCube.quantity}개', style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Color(0xFFB45309))),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 1),
                                Text(
                                  conflict.tip,
                                  style: const TextStyle(fontSize: 10, color: Color(0xFFB45309)),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 6),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFF59E0B),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                              visualDensity: VisualDensity.compact,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            onPressed: () {
                              setState(() {
                                _selectedQuantities.remove(clashCube.id);
                                _selectedQuantities[repCube.id] = (_selectedQuantities[repCube.id] ?? 0) + 1;
                              });
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('✨ 영양 찰떡궁합! ${repCube.displayName}(으)로 안전하게 교체되었습니다.'),
                                  backgroundColor: appPrimaryColor,
                                ),
                              );
                            },
                            child: const Text('원클릭 교체', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                  ],
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Row(
                      children: [
                        const Text('💡', style: TextStyle(fontSize: 13)),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            '$currentStage 추천: ${conflict.recommendedNewIngredients.join(", ")} 큐브를 새로 제작해보세요.',
                            style: const TextStyle(fontSize: 10.5, color: Color(0xFF475569)),
                          ),
                        ),
                        InkWell(
                          onTap: () {
                            final newName = conflict.recommendedNewIngredients.first;
                            final newCube = CubeItem(
                              id: DateTime.now().millisecondsSinceEpoch.toString(),
                              name: newName,
                              category: guessCategoryByName(newName),
                              unitWeight: 10,
                              quantity: 0,
                              madeDate: DateTime.now(),
                              expireDate: DateTime.now().add(const Duration(days: 14)),
                              isPlannedOnly: true,
                            );
                            widget.onAddCubeToStock(newCube);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('🥣 \'$newName\'이(가) [큐브보관함 ➔ 제작 필요]에 등록되었습니다!'),
                                backgroundColor: appPrimaryColor,
                              ),
                            );
                          },
                          borderRadius: BorderRadius.circular(6),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                            child: Text('+ 제작 필요 추가', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: appPrimaryColor)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],

          // 7. 메모 입력
          TextField(
            controller: _reactionController,
            style: const TextStyle(fontSize: 12),
            decoration: InputDecoration(
              hintText: '식단 계획 / 아기 상태 메모 입력',
              hintStyle: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: appPrimaryColor, width: 1.5)),
            ),
          ),
          const SizedBox(height: 14),

          // 8. 저장 버튼
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: appPrimaryColor,
                foregroundColor: Colors.white,
                elevation: 2,
                shadowColor: appPrimaryColor.withOpacity(0.4),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              onPressed: () {
                if (_selectedQuantities.isEmpty && !_isAllergyTest) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('최소 1개 이상의 큐브 또는 알레르기 테스트를 선택해 주세요.')),
                  );
                  return;
                }
                final dt = DateTime(_startDate.year, _startDate.month, _startDate.day, _selectedTime.hour, _selectedTime.minute);
                Map<CubeItem, int> selected = {};
                for (var c in widget.cubes) {
                  if (_selectedQuantities.containsKey(c.id)) selected[c] = _selectedQuantities[c.id]!;
                }

                String? allergyItemStr;
                if (_isAllergyTest) {
                  final cleanName = _selectedAllergen == '직접 입력'
                      ? _customAllergenController.text.trim()
                      : _selectedAllergen.replaceAll(RegExp(r'[\u{1F300}-\u{1F9FF}]\s*', unicode: true), '').trim();
                  if (cleanName.isNotEmpty) {
                    final dose = _selectedAllergyDose == '직접 입력'
                        ? _customDoseController.text.trim()
                        : _selectedAllergyDose;
                    allergyItemStr = '$cleanName ($dose)';
                  }
                }

                widget.onSaveMeal(
                  mealType: _selectedMealType,
                  startDate: dt,
                  repeatDays: _repeatDays,
                  selectedCubes: selected,
                  selectedWeights: Map<String, int>.from(_selectedWeights),
                  reaction: _reactionController.text.trim(),
                  allergyTestItem: allergyItemStr,
                );
                setState(() {
                  _selectedQuantities.clear();
                  _selectedWeights.clear();
                  _openWeightPickerCubeId = null;
                  _reactionController.clear();
                  _endDate = _startDate;
                  _isAllergyTest = false;
                });
              },
              child: Text(
                _repeatDays > 1
                    ? '$_repeatDays일 연속 식단 저장하기 ($totalG g)'
                    : '${_startDate.month}월 ${_startDate.day}일 ${_selectedMealType.label} 식단 계획 저장하기 ($totalG g)',
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

// ==========================================
// 2. 캘린더 화면 (MealCalendarTab)
// ==========================================
class MealCalendarTab extends StatefulWidget {
  final List<MealLog> mealLogs;
  final List<CubeItem> cubes;
  final List<TriedIngredient> triedIngredients;
  final DateTime? birthDate;
  final DateTime? weaningStartDate;
  final Function(int) onSwitchTab;
  final Function(DateTime, MealType, CubeItem) onAddQuickRescueMeal;
  final Function(MealLog, MealType, DateTime, String, int, Map<String, int>, List<String>, [String?, Map<String, int>?]) onEditMealFull;
  final Function(MealLog) onDeleteMeal;
  final Function(MealLog) onCompleteMeal;
  final Function(MealLog)? onRevertCompletedMeal;
  final Function(MealLog, String, [int?]) onUpdateReaction;
  final Function(MealLog, String, String)? onUpdateAllergyResult;

  const MealCalendarTab({
    super.key,
    required this.mealLogs,
    required this.cubes,
    required this.triedIngredients,
    required this.birthDate,
    required this.weaningStartDate,
    required this.onSwitchTab,
    required this.onAddQuickRescueMeal,
    required this.onEditMealFull,
    required this.onDeleteMeal,
    required this.onCompleteMeal,
    this.onRevertCompletedMeal,
    required this.onUpdateReaction,
    this.onUpdateAllergyResult,
  });

  @override
  State<MealCalendarTab> createState() => _MealCalendarTabState();
}

class _MealCalendarTabState extends State<MealCalendarTab> with WidgetsBindingObserver {
  late DateTime _focusedDate;
  late DateTime _selectedDate;
  bool _isRescueDismissed = false;
  bool _wasAppPaused = false;

  final List<String> _skinTags = ['피부 정상', '입주변 붉어짐', '두드러기/발진', '눈 비빔/가려움'];
  final List<String> _stoolTags = ['황금변', '된변', '무른변', '설사', '대변 X'];
  final List<String> _attitudeTags = ['완식', '거의 다 먹음', '절반 남김', '조금 먹음', '뱉어냄'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final now = DateTime.now();
    _focusedDate = DateTime(now.year, now.month, now.day);
    _selectedDate = DateTime(now.year, now.month, now.day);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.hidden) {
      _wasAppPaused = true;
    } else if (state == AppLifecycleState.resumed && _wasAppPaused) {
      _wasAppPaused = false;
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      if (mounted) {
        setState(() {
          if (!_isSameDay(_selectedDate, today)) {
            _isRescueDismissed = false;
          }
          _focusedDate = today;
          _selectedDate = today;
        });
      }
    }
  }

  bool _isSameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

  String _getKoreanWeekday(DateTime d) => ['월', '화', '수', '목', '금', '토', '일'][d.weekday - 1];

  List<MealLog> _getLogsForDate(DateTime d) {
    final dayLogs = widget.mealLogs.where((l) => _isSameDay(l.time, d)).toList();
    int minutesOfDay(DateTime dt) => dt.hour * 60 + dt.minute;

    // 1끼·2끼·3끼는 차수 순서를 유지하고, 간식은 실제 급여 시간 순서에 맞춰 정확한 위치에 배치
    final regularMeals = dayLogs.where((l) => l.mealType != MealType.snack).toList()
      ..sort((a, b) {
        final o = a.mealType.order.compareTo(b.mealType.order);
        return o != 0 ? o : minutesOfDay(a.time).compareTo(minutesOfDay(b.time));
      });
    final snacks = dayLogs.where((l) => l.mealType == MealType.snack).toList()
      ..sort((a, b) => minutesOfDay(a.time).compareTo(minutesOfDay(b.time)));

    if (snacks.isEmpty) return regularMeals;

    final List<MealLog> result = List<MealLog>.from(regularMeals);
    for (final snack in snacks) {
      final sMin = minutesOfDay(snack.time);
      final insertIdx = result.indexWhere((m) => minutesOfDay(m.time) > sMin);
      if (insertIdx == -1) {
        result.add(snack);
      } else {
        result.insert(insertIdx, snack);
      }
    }
    return result;
  }

  List<String> _getNewIngredients(MealLog log) {
    List<String> news = [];
    final curDay = DateTime(log.time.year, log.time.month, log.time.day);

    // 1) 이 식단 이전에 진행된 모든 식단의 재료 수집
    final past = widget.mealLogs.where((l) {
      final logDay = DateTime(l.time.year, l.time.month, l.time.day);
      if (logDay.isBefore(curDay)) return true;
      if (logDay.isAtSameMomentAs(curDay)) {
        return l.mealType.index < log.mealType.index;
      }
      return false;
    }).toList();

    Set<String> pastBases = {};
    for (var pl in past) {
      for (var ing in pl.ingredients) {
        final b = getCanonicalBaseIngredient(ing);
        if (b.isNotEmpty) pastBases.add(b);
      }
    }

    Set<String> curMealIngredients = {};
    for (var ing in log.ingredients) {
      final name = ing.split(' ').first.replaceAll(RegExp(r'\(.*\)'), '').trim();
      if (name.isNotEmpty) curMealIngredients.add(name);
    }
    log.cubeUsage.forEach((id, count) {
      final match = widget.cubes.firstWhere(
        (c) => c.id == id,
        orElse: () => CubeItem(id: '', name: '', category: FoodCategory.etc, unitWeight: 0, quantity: 0, madeDate: DateTime.now(), expireDate: DateTime.now()),
      );
      if (match.name.isNotEmpty) {
        curMealIngredients.add(match.name);
      }
    });

    for (var name in curMealIngredients) {
      final base = getCanonicalBaseIngredient(name);
      if (base.isEmpty) continue;
      if (!pastBases.contains(base) && !news.contains(name)) {
        news.add(name);
      }
    }
    return news;
  }

  void _showFirstTryGuideDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.info_outline, color: Color(0xFFF59F00), size: 20),
            SizedBox(width: 8),
            Text('첫 시도 알레르기 관찰 가이드', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
          ],
        ),
        content: const Text(
          '처음 먹는 식재료는 오전 1끼에 급여하고, 식후 2~3시간 동안 아기의 반응을 주의 깊게 살펴주세요.\n\n'
          '• 입 주변 붉어짐이나 피부 발진\n'
          '• 눈 비빔 또는 가려움 증상\n'
          '• 갑작스러운 설사나 구토\n\n'
          '특이 반응 발생 시 즉시 [반응 기록]에 남겨두시면 다음 식단 계획 시 안전하게 참고할 수 있습니다.',
          style: TextStyle(fontSize: 12.5, height: 1.55),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('확인')),
        ],
      ),
    );
  }

  void _showConflictSolutionDialog(MealLog l, NutritionalConflict conflict) {
    CubeItem? ownedReplacement;
    for (var rep in conflict.goodReplacementsFor1) {
      final repBase = getCanonicalBaseIngredient(rep);
      final match = widget.cubes.firstWhere(
        (c) => !c.isPlannedOnly && c.quantity > 0 && getCanonicalBaseIngredient(c.name) == repBase,
        orElse: () => CubeItem(id: '', name: '', category: FoodCategory.etc, unitWeight: 0, quantity: 0, madeDate: DateTime.now(), expireDate: DateTime.now()),
      );
      if (match.id.isNotEmpty) {
        ownedReplacement = match;
        break;
      }
    }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Text('⚠️', style: TextStyle(fontSize: 18)),
            SizedBox(width: 8),
            Text('영양 궁합 안내 & 대체 제안', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFBEB),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFFDE68A)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(conflict.title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF92400E))),
                  const SizedBox(height: 3),
                  Text(conflict.reason, style: const TextStyle(fontSize: 11.5, height: 1.35, color: Color(0xFF78350F))),
                  if (conflict.cookingNote != null) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0FDF4),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFBBF7D0)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Text('🍳 ', style: TextStyle(fontSize: 12)),
                              Text('[이유식 안심 조리 팁] 푹 삶거나 데치면 괜찮아요!', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF15803D))),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            conflict.cookingNote!,
                            style: const TextStyle(fontSize: 10.5, color: Color(0xFF166534), height: 1.35),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 6),
                  Text('💡 ${conflict.tip}', style: const TextStyle(fontSize: 11, color: Color(0xFFB45309))),
                ],
              ),
            ),
            if (ownedReplacement != null) ...[
              const SizedBox(height: 12),
              const Text('추천 보관함 큐브', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Row(
                  children: [
                    Text(getFoodEmoji(ownedReplacement.name), style: const TextStyle(fontSize: 18)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${ownedReplacement.displayName} (${ownedReplacement.quantity}개 보유)', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                          const Text('상극 재료 대신 안전하게 교체할 수 있어요.', style: TextStyle(fontSize: 10, color: Color(0xFF64748B))),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('닫기')),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _showEditMealDialog(l);
            },
            child: const Text('직접 수정'),
          ),
          if (ownedReplacement != null)
            Builder(
              builder: (context) {
                final rep = ownedReplacement!;
                return ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFF59E0B), foregroundColor: Colors.white),
                  onPressed: () {
                    Navigator.pop(ctx);
                    final clashBase2 = getCanonicalBaseIngredient(conflict.ingredient2);
                    String? clashingCubeId;
                    l.cubeUsage.forEach((id, cnt) {
                      final c = widget.cubes.firstWhere((item) => item.id == id, orElse: () => CubeItem(id: '', name: '', category: FoodCategory.etc, unitWeight: 0, quantity: 0, madeDate: DateTime.now(), expireDate: DateTime.now()));
                      if (getCanonicalBaseIngredient(c.name) == clashBase2) {
                        clashingCubeId = id;
                      }
                    });
                    if (clashingCubeId == null) {
                      final clashBase1 = getCanonicalBaseIngredient(conflict.ingredient1);
                      l.cubeUsage.forEach((id, cnt) {
                        final c = widget.cubes.firstWhere((item) => item.id == id, orElse: () => CubeItem(id: '', name: '', category: FoodCategory.etc, unitWeight: 0, quantity: 0, madeDate: DateTime.now(), expireDate: DateTime.now()));
                        if (getCanonicalBaseIngredient(c.name) == clashBase1) {
                          clashingCubeId = id;
                        }
                      });
                    }

                    Map<String, int> newUsage = Map.from(l.cubeUsage);
                    int countToSwap = 1;
                    if (clashingCubeId != null && newUsage.containsKey(clashingCubeId)) {
                      countToSwap = newUsage.remove(clashingCubeId)!;
                    }
                    newUsage[rep.id] = (newUsage[rep.id] ?? 0) + countToSwap;

                    List<String> newIngs = [];
                    int newWeight = 0;
                    newUsage.forEach((id, cnt) {
                      final c = widget.cubes.firstWhere((item) => item.id == id, orElse: () => CubeItem(id: '', name: '', category: FoodCategory.etc, unitWeight: 10, quantity: 0, madeDate: DateTime.now(), expireDate: DateTime.now()));
                      if (c.name.trim().isNotEmpty && cnt > 0) {
                        final w = c.unitWeight * cnt;
                        newWeight += w;
                        newIngs.add('${c.displayName} ${w}g ($cnt개)');
                      }
                    });

                    widget.onEditMealFull(l, l.mealType, l.time, l.reaction, newWeight, newUsage, newIngs, l.allergyTestItem);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('✨ ${rep.displayName}(으)로 안전하게 교체되었습니다.'), backgroundColor: appPrimaryColor),
                    );
                  },
                  child: const Text('보유 큐브로 교체'),
                );
              },
            ),
        ],
      ),
    );
  }

  void _showEditMealDialog(MealLog log) {
    MealType currentType = log.mealType;
    TimeOfDay currentTime = TimeOfDay(hour: log.time.hour, minute: log.time.minute);
    final reactionController = TextEditingController(text: log.reaction);
    final allergyController = TextEditingController(text: getAllergyTestItemFromMeal(log) ?? '');
    final Map<String, int> editUsage = {};
    final Map<String, int> editWeights = Map<String, int>.from(log.cubeWeights);
    final Set<FoodCategory> expandedCats = {};
    String? openWeightCubeId;

    log.cubeUsage.forEach((cubeId, count) {
      if (widget.cubes.any((c) => c.id == cubeId && c.name.trim().isNotEmpty) && count > 0) {
        editUsage[cubeId] = count;
      }
    });

    String catEmoji(FoodCategory cat) {
      switch (cat) {
        case FoodCategory.grain: return '🌾';
        case FoodCategory.meat: return '🥩';
        case FoodCategory.vegetable: return '🥦';
        case FoodCategory.fruit: return '🍎';
        case FoodCategory.etc: return '🥄';
      }
    }

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDState) {
          int computedGrams = 0;
          List<String> editNames = [];
          editUsage.forEach((cubeId, count) {
            final c = widget.cubes.firstWhere((item) => item.id == cubeId, orElse: () => CubeItem(id: '', name: '', category: FoodCategory.etc, unitWeight: 10, quantity: 0, madeDate: DateTime.now(), expireDate: DateTime.now()));
            if (c.name.trim().isNotEmpty && count > 0) {
              final chosenW = editWeights[cubeId] ?? c.unitWeight;
              computedGrams += count * chosenW;
              editNames.add(c.name);
            }
          });
          final editConflict = checkNutritionalConflict(editNames);

          // 현재 식단에 담긴 큐브 목록 (상단 고정용)
          final pinnedCubes = widget.cubes.where((c) => (editUsage[c.id] ?? 0) > 0).toList()
            ..sort((a, b) => a.category.sortOrder.compareTo(b.category.sortOrder));

          void openCustomWeightInput(CubeItem c, int curW) {
            final wCtrl = TextEditingController(text: '$curW');
            showDialog(
              context: context,
              builder: (wCtx) => AlertDialog(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                title: Text('${c.name} 용량 입력', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                content: TextField(
                  controller: wCtrl,
                  keyboardType: TextInputType.number,
                  autofocus: true,
                  decoration: const InputDecoration(labelText: '1개 용량 (g)', suffixText: 'g'),
                ),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(wCtx), child: const Text('취소')),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: appPrimaryColor, foregroundColor: Colors.white),
                    onPressed: () {
                      final v = int.tryParse(wCtrl.text.trim());
                      if (v != null && v > 0) {
                        setDState(() {
                          editWeights[c.id] = v;
                          if ((editUsage[c.id] ?? 0) == 0) editUsage[c.id] = 1;
                          openWeightCubeId = null;
                        });
                      }
                      Navigator.pop(wCtx);
                    },
                    child: const Text('적용'),
                  ),
                ],
              ),
            );
          }

          Widget buildEditCubeRow(CubeItem c) {
            final count = editUsage[c.id] ?? 0;
            final chosenW = editWeights[c.id] ?? c.unitWeight;
            final ownedForW = c.quantityForWeight(chosenW);
            final isPlannedUpgrade = chosenW != c.unitWeight && ownedForW == 0;
            final isPickerOpen = openWeightCubeId == c.id;
            final ownedBatches = c.activeBatches;
            final quickWeights = c.category == FoodCategory.grain
                ? [30, 40, 50, 60, 70, 80]
                : [10, 15, 20, 25, 30];

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    children: [
                      Text(getFoodEmoji(c.name), style: const TextStyle(fontSize: 15)),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Wrap(
                          spacing: 4,
                          runSpacing: 2,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              c.displayName,
                              style: TextStyle(fontSize: 12, fontWeight: count > 0 ? FontWeight.bold : FontWeight.normal),
                            ),
                            InkWell(
                              onTap: () => setDState(() => openWeightCubeId = isPickerOpen ? null : c.id),
                              borderRadius: BorderRadius.circular(5),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                                decoration: BoxDecoration(
                                  color: isPlannedUpgrade ? const Color(0xFFEEF2FF) : const Color(0xFFF1F5F9),
                                  borderRadius: BorderRadius.circular(5),
                                  border: Border.all(
                                    color: isPlannedUpgrade ? const Color(0xFFC7D2FE) : const Color(0xFFCBD5E1),
                                  ),
                                ),
                                child: Text(
                                  isPlannedUpgrade ? '${chosenW}g 예정 ▾' : '${chosenW}g ▾',
                                  style: TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w800,
                                    color: isPlannedUpgrade ? const Color(0xFF4338CA) : const Color(0xFF475569),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
                        padding: EdgeInsets.zero,
                        icon: const Icon(Icons.remove_circle_outline, size: 18),
                        onPressed: count > 0
                            ? () => setDState(() {
                                  if (count == 1) {
                                    editUsage.remove(c.id);
                                  } else {
                                    editUsage[c.id] = count - 1;
                                  }
                                })
                            : null,
                      ),
                      SizedBox(
                        width: 18,
                        child: Text('$count', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5)),
                      ),
                      IconButton(
                        constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
                        padding: EdgeInsets.zero,
                        icon: Icon(Icons.add_circle_outline, size: 18, color: appPrimaryColor),
                        onPressed: () => setDState(() => editUsage[c.id] = count + 1),
                      ),
                    ],
                  ),
                ),
                if (isPickerOpen)
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 6),
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFFBEB),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFFDE68A)),
                    ),
                    child: Wrap(
                      spacing: 5,
                      runSpacing: 5,
                      children: [
                        ...ownedBatches.map((b) {
                          final isSel = chosenW == b.unitWeight;
                          return InkWell(
                            onTap: () => setDState(() {
                              editWeights[c.id] = b.unitWeight;
                              openWeightCubeId = null;
                            }),
                            borderRadius: BorderRadius.circular(6),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                              decoration: BoxDecoration(
                                color: isSel ? const Color(0xFFF59E0B) : Colors.white,
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: const Color(0xFFF59E0B)),
                              ),
                              child: Text(
                                '${b.unitWeight}g (${b.quantity}개)',
                                style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800, color: isSel ? Colors.white : const Color(0xFF92400E)),
                              ),
                            ),
                          );
                        }),
                        ...quickWeights.where((qw) => !ownedBatches.any((b) => b.unitWeight == qw)).map((qw) {
                          final isSel = chosenW == qw;
                          return InkWell(
                            onTap: () => setDState(() {
                              editWeights[c.id] = qw;
                              if ((editUsage[c.id] ?? 0) == 0) editUsage[c.id] = 1;
                              openWeightCubeId = null;
                            }),
                            borderRadius: BorderRadius.circular(6),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                              decoration: BoxDecoration(
                                color: isSel ? const Color(0xFF4F46E5) : Colors.white,
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: isSel ? const Color(0xFF4F46E5) : const Color(0xFFCBD5E1)),
                              ),
                              child: Text(
                                '${qw}g',
                                style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800, color: isSel ? Colors.white : const Color(0xFF334155)),
                              ),
                            ),
                          );
                        }),
                        InkWell(
                          onTap: () => openCustomWeightInput(c, chosenW),
                          borderRadius: BorderRadius.circular(6),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEEF2FF),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: const Color(0xFFC7D2FE)),
                            ),
                            child: const Text('+ 직접입력', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800, color: Color(0xFF4338CA))),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            );
          }

          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('식단 수정', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                Text('총 $computedGrams g', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: appPrimaryColor)),
              ],
            ),
            content: SizedBox(
              width: double.maxFinite,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. 최상단: 급여 시간 빠른 수정 (스크롤 없이 바로 변경)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.schedule_rounded, size: 17, color: Color(0xFF0F172A)),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              '급여 시간  ${currentTime.hour.toString().padLeft(2, '0')}:${currentTime.minute.toString().padLeft(2, '0')}',
                              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: Color(0xFF0F172A)),
                            ),
                          ),
                          InkWell(
                            onTap: () => setDState(() => currentTime = TimeOfDay.now()),
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                              decoration: BoxDecoration(
                                color: appLightAccentColor,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: appPrimaryColor.withOpacity(0.35)),
                              ),
                              child: Text('지금', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: appTextColor)),
                            ),
                          ),
                          const SizedBox(width: 6),
                          InkWell(
                            onTap: () async {
                              final picked = await showTimePicker(context: context, initialTime: currentTime);
                              if (picked != null) setDState(() => currentTime = picked);
                            },
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                              decoration: BoxDecoration(
                                color: appPrimaryColor,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text('시간 변경', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Colors.white)),
                            ),
                          ),
                        ],
                      ),
                    ),

                    if (editConflict != null) ...[
                      Container(
                        padding: const EdgeInsets.all(8),
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFFBEB),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFFDE68A)),
                        ),
                        child: Text(
                          '⚠️ 영양 궁합 주의: ${editConflict.title} (${editConflict.reason})',
                          style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: Color(0xFF92400E)),
                        ),
                      ),
                    ],

                    // 2. 현재 담긴 재료 상단 고정 (카테고리 열지 않고 바로 수정)
                    if (pinnedCubes.isNotEmpty) ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.fromLTRB(10, 8, 6, 6),
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF0FDF4),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFBBF7D0)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              '✅ 현재 담긴 재료 (바로 수정)',
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Color(0xFF065F46)),
                            ),
                            const SizedBox(height: 4),
                            ...pinnedCubes.map(buildEditCubeRow),
                          ],
                        ),
                      ),
                    ],

                    // 3. 다른 재료 추가 (곡류-단백질-채소-과일-기타 접기/펼치기, 기본 닫힘)
                    const Text(
                      '토핑 큐브 추가 (카테고리별 · 탭하여 열기)',
                      style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: Color(0xFF475569)),
                    ),
                    const SizedBox(height: 6),
                    ...[
                      FoodCategory.grain,
                      FoodCategory.meat,
                      FoodCategory.vegetable,
                      FoodCategory.fruit,
                      FoodCategory.etc,
                    ].map((cat) {
                      final catCubes = widget.cubes.where((c) => c.category == cat && c.name.trim().isNotEmpty).toList()
                        ..sort((a, b) {
                          final aOwned = !a.isPlannedOnly && a.quantity > 0;
                          final bOwned = !b.isPlannedOnly && b.quantity > 0;
                          if (aOwned && !bOwned) return -1;
                          if (!aOwned && bOwned) return 1;
                          return a.name.compareTo(b.name);
                        });
                      if (catCubes.isEmpty) return const SizedBox.shrink();
                      final isOpen = expandedCats.contains(cat);
                      final selCount = catCubes.where((c) => (editUsage[c.id] ?? 0) > 0).length;

                      return Container(
                        margin: const EdgeInsets.only(bottom: 6),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: isOpen ? appPrimaryColor.withOpacity(0.5) : const Color(0xFFE2E8F0)),
                        ),
                        child: Column(
                          children: [
                            InkWell(
                              onTap: () => setDState(() {
                                if (isOpen) {
                                  expandedCats.remove(cat);
                                } else {
                                  expandedCats.add(cat);
                                }
                              }),
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                decoration: BoxDecoration(
                                  color: isOpen ? appLightAccentColor.withOpacity(0.45) : const Color(0xFFF8FAFC),
                                  borderRadius: isOpen
                                      ? const BorderRadius.vertical(top: Radius.circular(11))
                                      : BorderRadius.circular(11),
                                ),
                                child: Row(
                                  children: [
                                    Text(catEmoji(cat), style: const TextStyle(fontSize: 13)),
                                    const SizedBox(width: 5),
                                    Text(cat.label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFF0F172A))),
                                    const SizedBox(width: 4),
                                    Text('${catCubes.length}종', style: const TextStyle(fontSize: 10, color: Color(0xFF64748B))),
                                    const Spacer(),
                                    if (selCount > 0)
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                                        margin: const EdgeInsets.only(right: 4),
                                        decoration: BoxDecoration(color: appLightAccentColor, borderRadius: BorderRadius.circular(999)),
                                        child: Text('$selCount개 담김', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800, color: appTextColor)),
                                      ),
                                    Icon(
                                      isOpen ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                                      size: 17,
                                      color: isOpen ? appPrimaryColor : const Color(0xFF94A3B8),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            if (isOpen)
                              Padding(
                                padding: const EdgeInsets.fromLTRB(8, 4, 4, 6),
                                child: Column(
                                  children: catCubes.map(buildEditCubeRow).toList(),
                                ),
                              ),
                          ],
                        ),
                      );
                    }),

                    const Divider(height: 18),
                    const Text('끼니 차수', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    Row(
                      children: MealType.values.map((m) {
                        final isSel = currentType == m;
                        return Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: InkWell(
                            onTap: () => setDState(() => currentType = m),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: isSel ? m.primaryColor : m.bgColor,
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: isSel ? m.primaryColor : m.primaryColor.withOpacity(0.4)),
                              ),
                              child: Text(m.label, style: TextStyle(color: isSel ? Colors.white : m.primaryColor, fontWeight: FontWeight.bold, fontSize: 12)),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: allergyController,
                      style: const TextStyle(fontSize: 12),
                      decoration: const InputDecoration(
                        labelText: '🧪 알레르기 테스트 (소량 맛보기)',
                        hintText: '예: 밀가루 (1꼬집 맛보기), 없으면 비워두기',
                        hintStyle: TextStyle(fontSize: 11, color: Colors.grey),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(controller: reactionController, decoration: const InputDecoration(labelText: '메모 / 아기 반응')),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('취소')),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: appPrimaryColor, foregroundColor: Colors.white),
                onPressed: () {
                  final newDt = DateTime(log.time.year, log.time.month, log.time.day, currentTime.hour, currentTime.minute);
                  List<String> newIngs = [];
                  final Map<String, int> finalWeights = {};
                  editUsage.forEach((id, cnt) {
                    if (cnt > 0) {
                      final c = widget.cubes.firstWhere((item) => item.id == id, orElse: () => CubeItem(id: '', name: '', category: FoodCategory.etc, unitWeight: 10, quantity: 0, madeDate: DateTime.now(), expireDate: DateTime.now()));
                      if (c.name.trim().isNotEmpty) {
                        final chosenW = editWeights[id] ?? c.unitWeight;
                        finalWeights[id] = chosenW;
                        newIngs.add('${c.displayName} ${chosenW * cnt}g ($cnt개)');
                      }
                    }
                  });

                  widget.onEditMealFull(
                    log,
                    currentType,
                    newDt,
                    reactionController.text.trim(),
                    computedGrams,
                    editUsage,
                    newIngs,
                    allergyController.text.trim(),
                    finalWeights,
                  );
                  Navigator.pop(ctx);
                },
                child: const Text('수정 완료'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showReactionDialog(MealLog log) {
    // 기존 기록에서 선택된 태그와 자유 메모 분리 파싱
    String? selectedAmount;
    final Set<String> selectedSkins = {};
    String? selectedStool;
    final List<String> extraMemoParts = [];

    if (log.reaction.trim().isNotEmpty &&
        !log.reaction.startsWith('[예정]') &&
        !log.reaction.contains('계획') &&
        log.reaction != '반응 관찰 준비 완료') {
      final tokens = log.reaction.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty);
      for (final tok in tokens) {
        final cleanedAmount = tok.replaceAll(RegExp(r'\s*\(.*?g.*?\)'), '').trim();
        if (_attitudeTags.contains(cleanedAmount)) {
          selectedAmount = cleanedAmount;
        } else if (cleanedAmount == '완식 (식사 완료)') {
          selectedAmount = '완식';
        } else if (_skinTags.contains(tok)) {
          selectedSkins.add(tok);
        } else if (_stoolTags.contains(tok)) {
          selectedStool = tok;
        } else {
          extraMemoParts.add(tok);
        }
      }
    }

    int? eatenGramsVal = log.eatenGrams;
    bool hasUserEditedEaten = log.eatenGrams != null && log.eatenGrams != log.totalGrams;
    final eatenCtrl = TextEditingController(
      text: eatenGramsVal != null ? '$eatenGramsVal' : '',
    );
    final memoCtrl = TextEditingController(text: extraMemoParts.join(', '));

    int suggestedGramsForAmount(String amount) {
      final total = log.totalGrams > 0 ? log.totalGrams : 100;
      if (amount == '완식') return total;
      if (amount == '거의 다 먹음') return ((total * 0.85) / 5).round() * 5;
      if (amount == '절반 남김') return ((total * 0.5) / 5).round() * 5;
      if (amount == '조금 먹음') return ((total * 0.25) / 5).round() * 5;
      return ((total * 0.1) / 5).round() * 5;
    }

    bool isPartialAmount(String? amount) =>
        amount != null && amount != '완식';

    bool isSkinAlertTag(String tag) => tag != '피부 정상';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDState) {
          void adjustEaten(int delta) {
            final cur = int.tryParse(eatenCtrl.text.trim()) ??
                (eatenGramsVal ?? log.totalGrams);
            final next = (cur + delta).clamp(0, log.totalGrams > 0 ? log.totalGrams + 100 : 500);
            setDState(() {
              eatenGramsVal = next;
              eatenCtrl.text = '$next';
              hasUserEditedEaten = true;
            });
          }

          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
            titlePadding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
            contentPadding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('식사량 및 반응 기록', style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.bold)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
                  decoration: BoxDecoration(
                    color: appLightAccentColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '준비 ${log.totalGrams}g',
                    style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: appTextColor),
                  ),
                ),
              ],
            ),
            content: SizedBox(
              width: double.maxFinite,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. 식사량 섹션
                    const Text(
                      '🍽️ 식사량',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: _attitudeTags.map((t) {
                        final isSel = selectedAmount == t;
                        return InkWell(
                          onTap: () {
                            setDState(() {
                              if (isSel) {
                                selectedAmount = null;
                                eatenGramsVal = null;
                                eatenCtrl.clear();
                              } else {
                                selectedAmount = t;
                                if (t == '완식') {
                                  eatenGramsVal = log.totalGrams;
                                  eatenCtrl.text = '${log.totalGrams}';
                                } else {
                                  final sug = hasUserEditedEaten && eatenGramsVal != null
                                      ? eatenGramsVal!
                                      : suggestedGramsForAmount(t);
                                  eatenGramsVal = sug;
                                  eatenCtrl.text = '$sug';
                                }
                              }
                            });
                          },
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: isSel ? appPrimaryColor : const Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isSel ? appPrimaryColor : const Color(0xFFE2E8F0),
                              ),
                            ),
                            child: Text(
                              t,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: isSel ? FontWeight.w800 : FontWeight.w600,
                                color: isSel ? Colors.white : const Color(0xFF334155),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),

                    // '거의 다 먹음' 등 부분 섭취 선택 시 실제 먹은 양(g) 기록/수정 영역
                    if (isPartialAmount(selectedAmount)) ...[
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(11),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFFBEB),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFFDE68A), width: 1.3),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  '🥄 실제 먹은 양 기록 (g)',
                                  style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: Color(0xFF92400E)),
                                ),
                                Text(
                                  '총 준비량 ${log.totalGrams}g',
                                  style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: Color(0xFFB45309)),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: eatenCtrl,
                                    keyboardType: TextInputType.number,
                                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                                    onChanged: (val) {
                                      eatenGramsVal = int.tryParse(val.trim());
                                      hasUserEditedEaten = true;
                                    },
                                    decoration: InputDecoration(
                                      isDense: true,
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                      filled: true,
                                      fillColor: Colors.white,
                                      suffixText: 'g',
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                        borderSide: const BorderSide(color: Color(0xFFFCD34D)),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                ...[-10, -5, 5, 10].map((d) => Padding(
                                  padding: const EdgeInsets.only(left: 3),
                                  child: InkWell(
                                    onTap: () => adjustEaten(d),
                                    borderRadius: BorderRadius.circular(8),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 7),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(color: const Color(0xFFFDE68A)),
                                      ),
                                      child: Text(
                                        d > 0 ? '+$d' : '$d',
                                        style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: Color(0xFF92400E)),
                                      ),
                                    ),
                                  ),
                                )),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],

                    const Divider(height: 20),

                    // 2. 피부 반응 섹션
                    const Text(
                      '🌸 피부 반응 (복수 선택 가능)',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: _skinTags.map((t) {
                        final isSel = selectedSkins.contains(t);
                        final isAlert = isSkinAlertTag(t);
                        final activeColor = isAlert ? const Color(0xFFE11D48) : const Color(0xFF16A34A);
                        return InkWell(
                          onTap: () {
                            setDState(() {
                              if (isSel) {
                                selectedSkins.remove(t);
                              } else {
                                if (t == '피부 정상') {
                                  selectedSkins.clear();
                                  selectedSkins.add(t);
                                } else {
                                  selectedSkins.remove('피부 정상');
                                  selectedSkins.add(t);
                                }
                              }
                            });
                          },
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: isSel ? activeColor : const Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isSel ? activeColor : const Color(0xFFE2E8F0),
                              ),
                            ),
                            child: Text(
                              t,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: isSel ? FontWeight.w800 : FontWeight.w600,
                                color: isSel ? Colors.white : const Color(0xFF334155),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),

                    const Divider(height: 20),

                    // 3. 변 상태 섹션
                    const Text(
                      '💩 변 상태',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: _stoolTags.map((t) {
                        final isSel = selectedStool == t;
                        final isAlert = t == '설사';
                        final activeColor = isAlert ? const Color(0xFFE11D48) : const Color(0xFFD97706);
                        return InkWell(
                          onTap: () {
                            setDState(() {
                              selectedStool = isSel ? null : t;
                            });
                          },
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: isSel ? activeColor : const Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isSel ? activeColor : const Color(0xFFE2E8F0),
                              ),
                            ),
                            child: Text(
                              t,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: isSel ? FontWeight.w800 : FontWeight.w600,
                                color: isSel ? Colors.white : const Color(0xFF334155),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 12),
                    TextField(
                      controller: memoCtrl,
                      style: const TextStyle(fontSize: 12.5),
                      decoration: InputDecoration(
                        labelText: '📝 추가 메모 (선택)',
                        hintText: '예: 잘 받아먹음, 중간에 졸려함',
                        hintStyle: const TextStyle(fontSize: 11, color: Colors.grey),
                        isDense: true,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('취소')),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: appPrimaryColor, foregroundColor: Colors.white),
                onPressed: () {
                  final List<String> parts = [];
                  int? finalEatenGrams;

                  if (selectedAmount != null) {
                    if (selectedAmount == '완식') {
                      parts.add('완식');
                      finalEatenGrams = log.totalGrams;
                    } else {
                      final parsedG = int.tryParse(eatenCtrl.text.trim());
                      finalEatenGrams = parsedG;
                      if (parsedG != null && parsedG >= 0) {
                        parts.add('$selectedAmount (${parsedG}g)');
                      } else {
                        parts.add(selectedAmount!);
                      }
                    }
                  }
                  if (selectedSkins.isNotEmpty) {
                    parts.addAll(selectedSkins);
                  }
                  if (selectedStool != null) {
                    parts.add(selectedStool!);
                  }
                  final extra = memoCtrl.text.trim();
                  if (extra.isNotEmpty) {
                    parts.add(extra);
                  }

                  widget.onUpdateReaction(log, parts.join(', '), finalEatenGrams);
                  Navigator.pop(ctx);
                },
                child: const Text('저장'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showAllergyResultDialog(MealLog log, String allergen) {
    String selectedStatus = log.allergyTestStatus ?? 'passed';
    final memoCtrl = TextEditingController(text: log.reaction == '특이사항 없음' ? '' : log.reaction);

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              const Text('🌾', style: TextStyle(fontSize: 20)),
              const SizedBox(width: 8),
              Expanded(
                child: Text('$allergen 알레르기 반응 기록', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '테스트 결과를 선택해주세요. 통과 시 안심 식재료로 자동 등록됩니다.',
                  style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                ),
                const SizedBox(height: 12),
                InkWell(
                  onTap: () => setDState(() => selectedStatus = 'passed'),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: selectedStatus == 'passed' ? const Color(0xFFF0FDF4) : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: selectedStatus == 'passed' ? const Color(0xFF22C55E) : const Color(0xFFE2E8F0),
                        width: selectedStatus == 'passed' ? 2 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        const Text('✅', style: TextStyle(fontSize: 16)),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('통과 (이상 없음)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF15803D))),
                              Text('특이 증상 없음 · 안심 식재료로 자동 등록', style: TextStyle(fontSize: 10, color: Color(0xFF16A34A))),
                            ],
                          ),
                        ),
                        if (selectedStatus == 'passed')
                          const Icon(Icons.check_circle, color: Color(0xFF22C55E), size: 18),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                InkWell(
                  onTap: () => setDState(() => selectedStatus = 'observing'),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: selectedStatus == 'observing' ? const Color(0xFFFFFBEB) : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: selectedStatus == 'observing' ? const Color(0xFFF59E0B) : const Color(0xFFE2E8F0),
                        width: selectedStatus == 'observing' ? 2 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        const Text('⚠️', style: TextStyle(fontSize: 16)),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('반응 관찰 중 (24~48시간)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFFB45309))),
                              Text('아직 관찰 기간 진행 중 · 상태 주시 필요', style: TextStyle(fontSize: 10, color: Color(0xFFD97706))),
                            ],
                          ),
                        ),
                        if (selectedStatus == 'observing')
                          const Icon(Icons.check_circle, color: Color(0xFFF59E0B), size: 18),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                InkWell(
                  onTap: () => setDState(() => selectedStatus = 'caution'),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: selectedStatus == 'caution' ? const Color(0xFFFFF1F2) : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: selectedStatus == 'caution' ? const Color(0xFFE11D48) : const Color(0xFFE2E8F0),
                        width: selectedStatus == 'caution' ? 2 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        const Text('❌', style: TextStyle(fontSize: 16)),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('알러지 반응 발생 (주의)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFFBE123C))),
                              Text('붉어짐/두드러기 등 발생 · 향후 식단 시 주의 경고', style: TextStyle(fontSize: 10, color: Color(0xFFE11D48))),
                            ],
                          ),
                        ),
                        if (selectedStatus == 'caution')
                          const Icon(Icons.check_circle, color: Color(0xFFE11D48), size: 18),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Text('빠른 증상 입력 (선택)', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF475569))),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: ['입주변 붉어짐', '두드러기/발진', '눈 비빔/가려움', '변 묽음/설사', '구토', '특이사항 없음'].map((t) => ActionChip(
                    label: Text(t, style: const TextStyle(fontSize: 10.5)),
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
                    visualDensity: VisualDensity.compact,
                    onPressed: () {
                      setDState(() {
                        if (memoCtrl.text.isEmpty) {
                          memoCtrl.text = t;
                        } else if (!memoCtrl.text.contains(t)) {
                          memoCtrl.text = '${memoCtrl.text}, $t';
                        }
                      });
                    },
                  )).toList(),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: memoCtrl,
                  decoration: const InputDecoration(
                    labelText: '상세 메모 (선택)',
                    hintText: '식후 2시간 뒤 이상 없음 등',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  ),
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('취소')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: selectedStatus == 'caution'
                    ? const Color(0xFFE11D48)
                    : (selectedStatus == 'observing' ? const Color(0xFFF59E0B) : const Color(0xFF16A34A)),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () {
                Navigator.pop(ctx);
                widget.onUpdateAllergyResult?.call(log, selectedStatus, memoCtrl.text.trim());
              },
              child: const Text('저장 완료'),
            ),
          ],
        ),
      ),
    );
  }

  // 큐브 추가 제안 배너 (노란/앰버 계열 그라데이션 + 친근한 어투 + D-3 정확한 디데이 산정)
  Widget _buildRescueBanner(List<MealLog> logs) {
    if (_isRescueDismissed) return const SizedBox.shrink();

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final selectedDay = DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day);

    // 과거 날짜는 이미 지난 식단이므로 추가 제안을 표시하지 않음
    if (selectedDay.isBefore(today)) return const SizedBox.shrink();

    // 1. 현재 실보유 중이며, '오늘' 기준으로도 만료되지 않은 유효 큐브 선별 (폐기된 것은 제안 안 함)
    final validCubes = widget.cubes.where((c) => !c.isPlannedOnly && c.quantity > 0 && c.daysRemaining >= 0).toList();
    if (validCubes.isEmpty) return const SizedBox.shrink();

    // 2. 선택된 날짜(selectedDay) 기준으로 보관기한 D-3 ~ D-0(만료일) 사이인 큐브만 제안 (만료 지난 것 diffDays < 0 과감히 폐기 제외)
    final expiringOnSelectedDay = validCubes.where((c) {
      final expireDay = DateTime(c.expireDate.year, c.expireDate.month, c.expireDate.day);
      final diffDays = expireDay.difference(selectedDay).inDays;
      return diffDays >= 0 && diffDays <= 3; // D-3, D-2, D-1, 오늘/이날 만료
    }).toList();

    if (expiringOnSelectedDay.isEmpty) return const SizedBox.shrink();

    // 3. 해당 날짜 식단(logs)에 아직 포함되지 않은 큐브 필터링
    final candidates = expiringOnSelectedDay.where((c) {
      return !logs.any((l) => l.cubeUsage.containsKey(c.id) || l.ingredients.any((ing) => ing.contains(c.name)));
    }).toList();

    if (candidates.isEmpty) return const SizedBox.shrink();

    // 선택 날짜 기준 가장 만료 임박한 큐브 우선 선택
    candidates.sort((a, b) {
      final diffA = DateTime(a.expireDate.year, a.expireDate.month, a.expireDate.day).difference(selectedDay).inDays;
      final diffB = DateTime(b.expireDate.year, b.expireDate.month, b.expireDate.day).difference(selectedDay).inDays;
      return diffA.compareTo(diffB);
    });

    final cube = candidates.first;
    final expireDay = DateTime(cube.expireDate.year, cube.expireDate.month, cube.expireDate.day);
    final diffDays = expireDay.difference(selectedDay).inDays;

    final isToday = selectedDay.isAtSameMomentAs(today);
    final dText = diffDays == 0 ? (isToday ? '오늘 만료' : '이날 만료') : '만료 ${diffDays}일 전';

    final hasMeatInLogs = logs.any((l) => l.ingredients.any((ing) => ing.contains('소고기') || ing.contains('안심') || ing.contains('우둔살') || ing.contains('닭') || ing.contains('고기')));
    String synergyHint;
    if (hasMeatInLogs && (cube.category == FoodCategory.vegetable || cube.category == FoodCategory.fruit)) {
      synergyHint = '비타민 C가 소고기의 철분 흡수를 쑥쑥 도와줘요 🌱';
    } else if (cube.category == FoodCategory.meat) {
      synergyHint = '철분과 단백질이 균형을 이뤄 흡수율이 높아져요 💪';
    } else {
      synergyHint = '영양 밸런스가 딱 맞아 아기 성장을 도와줘요 ✨';
    }

    final targetDateLabel = isToday ? '오늘' : '${_selectedDate.month}월 ${_selectedDate.day}일';
    final buttonDateLabel = isToday ? '오늘' : '${_selectedDate.day}일';

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 6),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFFBEB), Color(0xFFFEF3C7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFFDE68A)),
        boxShadow: const [
          BoxShadow(color: Color(0x06000000), blurRadius: 4, offset: Offset(0, 1)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('🥗', style: TextStyle(fontSize: 20)),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Text('큐브 추가 제안', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFF78350F))),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF59E0B),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Text('영양 찰떡궁합 ✨', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.white)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${cube.displayName}($dText)가 아직 식단에 없어요! $targetDateLabel 1끼 식단에 10g 쏙 넣어보세요. $synergyHint',
                      style: const TextStyle(fontSize: 11, color: Color(0xFF78350F), height: 1.35),
                    ),
                  ],
                ),
              ),
              InkWell(
                onTap: () => setState(() => _isRescueDismissed = true),
                borderRadius: BorderRadius.circular(10),
                child: const Padding(
                  padding: EdgeInsets.only(left: 4, top: 2),
                  child: Text('✕', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFFB45309))),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: InkWell(
              onTap: () => widget.onAddQuickRescueMeal(_selectedDate, MealType.first, cube),
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFF59E0B),
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: const [
                    BoxShadow(color: Color(0x1F000000), blurRadius: 3, offset: Offset(0, 1)),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.add, size: 14, color: Colors.white),
                    const SizedBox(width: 3),
                    Text('+ $buttonDateLabel 1끼 식단에 10g 추가', style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: Colors.white)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  ({Set<String> missingBases, List<String> missingLabels}) _getZeroStockForMeal(MealLog l) {
    final Set<String> missingBases = {};
    final List<String> missingLabels = [];
    if (!l.isPlanned) {
      return (missingBases: missingBases, missingLabels: missingLabels);
    }

    for (final ing in l.ingredients) {
      if (ing.contains('알러지') || ing.contains('알레르기')) continue;
      final base = getCanonicalBaseIngredient(ing);
      if (base.isEmpty || missingBases.contains(base)) continue;

      final matching = widget.cubes.where((c) => getCanonicalBaseIngredient(c.name) == base).toList();
      final totalOwned = matching
          .where((c) => !c.isPlannedOnly && c.daysRemaining >= 0)
          .fold(0, (sum, c) => sum + c.quantity);

      // 명시된 증량 예정 용량이 있는데 해당 용량 재고가 0개인 경우도 체크
      int? missingExplicitWeight;
      for (final mc in matching) {
        if ((l.cubeUsage[mc.id] ?? 0) > 0 && l.cubeWeights.containsKey(mc.id)) {
          final reqW = l.cubeWeights[mc.id]!;
          final ownedForW = matching
              .where((c) => !c.isPlannedOnly && c.daysRemaining >= 0)
              .fold(0, (s, c) => s + c.quantityForWeight(reqW));
          if (ownedForW <= 0) {
            missingExplicitWeight = reqW;
            break;
          }
        }
      }

      if (totalOwned <= 0) {
        missingBases.add(base);
        missingLabels.add(base);
      } else if (missingExplicitWeight != null) {
        missingBases.add(base);
        missingLabels.add('$base(${missingExplicitWeight}g)');
      }
    }

    return (missingBases: missingBases, missingLabels: missingLabels);
  }

  // 주간 스트립 캘린더 카드 (ui_redesign_preview.html 스타일 100% 구현)
  Widget _buildWeeklyStripCalendar() {
    final monday = DateTime(_focusedDate.year, _focusedDate.month, _focusedDate.day).subtract(Duration(days: _focusedDate.weekday - 1));
    final weekDays = List.generate(7, (i) => monday.add(Duration(days: i)));
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final firstDayOfMonth = DateTime(_focusedDate.year, _focusedDate.month, 1);
    final weekNumber = ((_focusedDate.day + firstDayOfMonth.weekday - 2) ~/ 7) + 1;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(color: Color(0x06000000), blurRadius: 6, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  InkWell(
                    onTap: () => setState(() => _focusedDate = _focusedDate.subtract(const Duration(days: 7))),
                    borderRadius: BorderRadius.circular(8),
                    child: const Padding(
                      padding: EdgeInsets.all(4),
                      child: Icon(Icons.chevron_left, size: 20, color: Color(0xFF64748B)),
                    ),
                  ),
                  Text(
                    '${_focusedDate.year}년 ${_focusedDate.month}월 ${weekNumber}주차',
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Color(0xFF1E293B)),
                  ),
                  InkWell(
                    onTap: () => setState(() => _focusedDate = _focusedDate.add(const Duration(days: 7))),
                    borderRadius: BorderRadius.circular(8),
                    child: const Padding(
                      padding: EdgeInsets.all(4),
                      child: Icon(Icons.chevron_right, size: 20, color: Color(0xFF64748B)),
                    ),
                  ),
                ],
              ),
              InkWell(
                onTap: () {
                  setState(() {
                    _focusedDate = today;
                    _selectedDate = today;
                  });
                },
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: appLightAccentColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: appPrimaryColor.withOpacity(0.4)),
                  ),
                  child: Text(
                    '오늘',
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: appTextColor),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: weekDays.map((d) {
              final isSelected = _isSameDay(d, _selectedDate);
              final isToday = _isSameDay(d, today);
              final dayLogs = widget.mealLogs.where((l) => _isSameDay(l.time, d)).toList();
              final hasMeal = dayLogs.isNotEmpty;
              final hasZeroStock = dayLogs.any((l) => _getZeroStockForMeal(l).missingBases.isNotEmpty);
              final hasFirstTry = dayLogs.any((l) => _getNewIngredients(l).isNotEmpty);
              final hasAllergyTest = dayLogs.any((l) => getAllergyTestItemFromMeal(l) != null);
              final weekdayName = _getKoreanWeekday(d);

              Color dayTextColor;
              if (isSelected) {
                dayTextColor = Colors.white;
              } else if (d.weekday == 7) {
                dayTextColor = const Color(0xFFEF4444);
              } else if (d.weekday == 6) {
                dayTextColor = const Color(0xFF3B82F6);
              } else {
                dayTextColor = const Color(0xFF475569);
              }

              return Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _selectedDate = d),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    decoration: BoxDecoration(
                      color: isSelected ? appPrimaryColor : Colors.transparent,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: isSelected
                          ? [BoxShadow(color: appPrimaryColor.withOpacity(0.35), blurRadius: 4, offset: const Offset(0, 2))]
                          : null,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          weekdayName,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: isSelected ? Colors.white.withOpacity(0.9) : const Color(0xFF94A3B8),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${d.day}',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: isSelected ? FontWeight.w800 : (isToday ? FontWeight.bold : FontWeight.w600),
                            color: dayTextColor,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Container(
                          width: 4.5,
                          height: 4.5,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isSelected
                                ? Colors.white
                                : (hasZeroStock
                                    ? const Color(0xFFEF4444)
                                    : (hasAllergyTest
                                        ? const Color(0xFF7C3AED)
                                        : (hasFirstTry ? const Color(0xFFF59F00) : (hasMeal ? appPrimaryColor : Colors.transparent)))),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  void _handleCompleteMealTap(MealLog l) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final mealDay = DateTime(l.time.year, l.time.month, l.time.day);
    if (mealDay.isAfter(today)) {
      final diff = mealDay.difference(today).inDays;
      final dayLabel = diff == 1 ? '내일' : '$diff일 뒤';
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('미래 날짜 식사 완료 확인', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          content: Text(
            '${l.time.month}월 ${l.time.day}일($dayLabel) ${l.mealType.label} 예정 식단입니다.\n\n실수로 누르신 게 아니라면 미리 [식사 완료] 처리하고 보관함 큐브를 차감할까요?',
            style: const TextStyle(fontSize: 13, height: 1.45),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('취소')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: appPrimaryColor, foregroundColor: Colors.white),
              onPressed: () {
                Navigator.pop(ctx);
                widget.onCompleteMeal(l);
              },
              child: const Text('식사 완료'),
            ),
          ],
        ),
      );
    } else {
      widget.onCompleteMeal(l);
    }
  }

  void _confirmRevertMeal(MealLog l) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.undo_rounded, color: Color(0xFF475569), size: 20),
            SizedBox(width: 8),
            Text('식사 완료 취소 및 복구', style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.bold)),
          ],
        ),
        content: Text(
          '${l.time.month}월 ${l.time.day}일 ${l.mealType.label}의 식사 완료 기록을 취소하고 다시 [식단 예정] 상태로 되돌릴까요?\n\n• 차감되었던 보관함 큐브 재고도 자동으로 복구됩니다.',
          style: const TextStyle(fontSize: 12.5, height: 1.5, color: Color(0xFF334155)),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('닫기')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF334155), foregroundColor: Colors.white),
            onPressed: () {
              Navigator.pop(ctx);
              widget.onRevertCompletedMeal?.call(l);
            },
            child: const Text('예정으로 복구'),
          ),
        ],
      ),
    );
  }

  // 개별 식단 카드 (상단 첫 시도 뱃지, 알레르기 테스트, 영양 궁합 주의, 그램 수, 끼니 점, 필 태그 랩핑, 하단 액션)
  Widget _buildMealCard(MealLog l, List<String> news) {
    final hasNew = news.isNotEmpty;
    final allergyItem = getAllergyTestItemFromMeal(l);
    final conflict = checkNutritionalConflict(l.ingredients);
    final zeroStock = _getZeroStockForMeal(l);
    final hasZeroStock = zeroStock.missingBases.isNotEmpty;
    final timeStr = '${l.time.hour.toString().padLeft(2, '0')}:${l.time.minute.toString().padLeft(2, '0')}';

    final alertIngredients = widget.triedIngredients.where((t) {
      if (!t.hasAlertReaction) return false;
      final tBase = getCanonicalBaseIngredient(t.name);
      return l.ingredients.any((ing) => getCanonicalBaseIngredient(ing) == tBase);
    }).toList();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: hasZeroStock
              ? const Color(0xFFEF4444)
              : ((allergyItem != null)
                  ? const Color(0xFF8B5CF6)
                  : (conflict != null
                      ? const Color(0xFFF59E0B)
                      : (hasNew
                          ? const Color(0xFFF59E0B)
                          : (alertIngredients.isNotEmpty ? const Color(0xFFEF4444) : const Color(0xFFE2E8F0))))),
          width: (hasZeroStock || allergyItem != null || conflict != null || hasNew || alertIngredients.isNotEmpty) ? 1.5 : 1.0,
        ),
        boxShadow: const [
          BoxShadow(color: Color(0x06000000), blurRadius: 6, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 0. 재고 0개 큐브 긴급 경고 배너 (예정 식단에서 준비 안 된 재료 사전 안내)
          if (hasZeroStock) ...[
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF1F2),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFFECDD3)),
              ),
              child: Row(
                children: [
                  const Text('🚨', style: TextStyle(fontSize: 12)),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '큐브 없음 (0개): ${zeroStock.missingLabels.join(", ")}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFFBE123C),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 6),
                  InkWell(
                    onTap: () => _showEditMealDialog(l),
                    borderRadius: BorderRadius.circular(6),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2.5),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: const Color(0xFFFDA4AF)),
                      ),
                      child: const Text(
                        '대체',
                        style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800, color: Color(0xFFBE123C)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  InkWell(
                    onTap: () => widget.onSwitchTab(1),
                    borderRadius: BorderRadius.circular(6),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2.5),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE11D48),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        '제작 →',
                        style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          // 1. 알레르기 테스트 컴팩트 1줄 배너 (클릭 시 전용 팝업)
          if (allergyItem != null) ...[
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: l.allergyTestStatus == 'passed'
                    ? const Color(0xFFF0FDF4)
                    : (l.allergyTestStatus == 'caution'
                        ? const Color(0xFFFFF1F2)
                        : const Color(0xFFF5F3FF)),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: l.allergyTestStatus == 'passed'
                      ? const Color(0xFFBBF7D0)
                      : (l.allergyTestStatus == 'caution'
                          ? const Color(0xFFFECDD3)
                          : const Color(0xFFDDD6FE)),
                ),
              ),
              child: Row(
                children: [
                  Text(
                    l.allergyTestStatus == 'passed'
                        ? '✅'
                        : (l.allergyTestStatus == 'caution' ? '❌' : '🌾'),
                    style: const TextStyle(fontSize: 12),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '알레르기 테스트: $allergyItem',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: l.allergyTestStatus == 'passed'
                            ? const Color(0xFF15803D)
                            : (l.allergyTestStatus == 'caution'
                                ? const Color(0xFFBE123C)
                                : const Color(0xFF6D28D9)),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 4),
                  InkWell(
                    onTap: () => _showAllergyResultDialog(l, allergyItem),
                    borderRadius: BorderRadius.circular(6),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                      decoration: BoxDecoration(
                        color: l.allergyTestStatus == 'passed'
                            ? const Color(0xFF16A34A)
                            : (l.allergyTestStatus == 'caution'
                                ? const Color(0xFFE11D48)
                                : (l.allergyTestStatus == 'observing'
                                    ? const Color(0xFFF59E0B)
                                    : const Color(0xFF7C3AED))),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        l.allergyTestStatus == 'passed'
                            ? '통과 (안심)'
                            : (l.allergyTestStatus == 'caution'
                                ? '반응 주의'
                                : (l.allergyTestStatus == 'observing' ? '관찰 중' : '결과 기록')),
                        style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          // 2. 영양 궁합 주의 1줄 배너 (클릭 시 [ℹ️ 팁 보기] 안심 조리법 팝업)
          if (conflict != null) ...[
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFBEB),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFFDE68A)),
              ),
              child: Row(
                children: [
                  const Text('⚠️', style: TextStyle(fontSize: 12)),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '궁합 주의: ${conflict.title} (삶거나 데치면 안심!)',
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFFB45309)),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 4),
                  InkWell(
                    onTap: () => _showConflictSolutionDialog(l, conflict),
                    borderRadius: BorderRadius.circular(6),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF59E0B),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('ℹ️ ', style: TextStyle(fontSize: 9)),
                          Text('팁 보기', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: Colors.white)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          // 3. 처음 시도 알레르기 관찰 Warning 배너
          if (hasNew) ...[
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF9DB),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFFFE066)),
              ),
              child: Row(
                children: [
                  const Text('⭐', style: TextStyle(fontSize: 12)),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'NEW 첫 시도: ${news.map((e) => "${getFoodEmoji(e)} $e").join(", ")}',
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFFB45309)),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  InkWell(
                    onTap: _showFirstTryGuideDialog,
                    borderRadius: BorderRadius.circular(10),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.info_outline, size: 14, color: Color(0xFFF59F00)),
                          SizedBox(width: 2),
                          Text('가이드', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFFB45309))),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          if (alertIngredients.isNotEmpty) ...[
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFFEE2E2),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFFECACA)),
              ),
              child: Row(
                children: [
                  const Text('⚠️', style: TextStyle(fontSize: 12)),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '알레르기 주의 이력: ${alertIngredients.map((a) => a.name).join(", ")} (${alertIngredients.first.lastReactionNote})',
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFFDC2626)),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ],

          // 4. 끼니 정보 및 상단 태그
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: hasNew ? const Color(0xFFF59E0B) : l.mealType.primaryColor,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    l.mealType.label,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '· $timeStr',
                    style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
                  ),
                  if (hasNew) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF59E0B),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text('첫 시도', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.white)),
                    ),
                  ],
                ],
              ),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: appLightAccentColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: appPrimaryColor.withOpacity(0.3)),
                    ),
                    child: Text(
                      (l.eatenGrams != null && l.eatenGrams != l.totalGrams)
                          ? '${l.eatenGrams}g / ${l.totalGrams}g'
                          : '${l.totalGrams}g',
                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: appTextColor),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    l.isPlanned ? '식단 예정' : '식사 완료',
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: l.isPlanned ? const Color(0xFF94A3B8) : appTextColor),
                  ),
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert, size: 16, color: Color(0xFF94A3B8)),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onSelected: (val) {
                      if (val == 'edit') {
                        _showEditMealDialog(l);
                      } else if (val == 'revert') {
                        _confirmRevertMeal(l);
                      } else if (val == 'delete') {
                        widget.onDeleteMeal(l);
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(value: 'edit', child: Text('수정', style: TextStyle(fontSize: 13))),
                      if (!l.isPlanned)
                        const PopupMenuItem(
                          value: 'revert',
                          child: Text('식사 완료 취소 (예정으로 복구)', style: TextStyle(fontSize: 13, color: Color(0xFF475569))),
                        ),
                      const PopupMenuItem(value: 'delete', child: Text('삭제', style: TextStyle(fontSize: 13, color: Colors.red))),
                    ],
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 6),

          // 5. 필 태그 랩핑 (식재료명, 용량, 알레르기 테스트 태그)
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              if (allergyItem != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3E8FF),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFD8B4FE)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('🧪', style: TextStyle(fontSize: 10)),
                      const SizedBox(width: 4),
                      Text(
                        allergyItem,
                        style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: Color(0xFF7E22CE)),
                      ),
                    ],
                  ),
                ),
              ...(() {
                final validIngs = l.ingredients.where((ing) {
                  if (ing.contains('알러지') || ing.contains('알레르기')) return false;
                  final trimmed = ing.trim();
                  final foodPart = trimmed
                      .replaceAll(RegExp(r'\s*\d+g.*$'), '')
                      .replaceAll(RegExp(r'\s*\(\d+개\)'), '')
                      .replaceAll(RegExp(r'\s*\(\d+배죽\)'), '')
                      .replaceAll(RegExp(r'\s*\d+개'), '')
                      .trim();
                  return foodPart.isNotEmpty && !RegExp(r'^\d+g').hasMatch(foodPart) && !RegExp(r'^\d+개').hasMatch(foodPart);
                }).toList();

                int getIngSortOrder(String ing) {
                  final base = getCanonicalBaseIngredient(ing);
                  final matched = widget.cubes.where((c) => getCanonicalBaseIngredient(c.name) == base);
                  if (matched.isNotEmpty) {
                    return matched.first.category.sortOrder;
                  }
                  return guessCategoryByName(base).sortOrder;
                }

                validIngs.sort((a, b) => getIngSortOrder(a).compareTo(getIngSortOrder(b)));
                return validIngs;
              })().map((ing) {
                final cleanName = ing.split(' ').first.replaceAll(RegExp(r'\(.*\)'), '').trim();
                final baseIng = getCanonicalBaseIngredient(ing);
                final isZero = zeroStock.missingBases.contains(baseIng);
                final isNew = news.contains(cleanName);
                final emoji = getFoodEmoji(cleanName);

                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(
                    color: isZero
                        ? const Color(0xFFFFF1F2)
                        : (isNew ? appLightAccentColor : const Color(0xFFF8FAFC)),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isZero
                          ? const Color(0xFFFDA4AF)
                          : (isNew ? appPrimaryColor.withOpacity(0.4) : const Color(0xFFE2E8F0)),
                    ),
                  ),
                  child: Text(
                    isZero ? '$emoji $ing · 없음' : '$emoji $ing',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: (isZero || isNew) ? FontWeight.bold : FontWeight.w500,
                      color: isZero
                          ? const Color(0xFFBE123C)
                          : (isNew ? appTextColor : const Color(0xFF334155)),
                    ),
                  ),
                );
              }).toList(),
            ],
          ),
          const SizedBox(height: 8),

          Container(
            padding: const EdgeInsets.only(top: 8),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: Color(0xFFF1F5F9))),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    l.reaction.isEmpty
                        ? (l.isPlanned
                            ? (hasNew ? '반응 관찰 준비 완료' : '식단 예정')
                            : '반응 미기록')
                        : l.reaction,
                    style: TextStyle(
                      fontSize: 10.5,
                      color: (hasNew && l.isPlanned && l.reaction.isEmpty) ? const Color(0xFFB45309) : const Color(0xFF94A3B8),
                      fontWeight: (hasNew && l.isPlanned && l.reaction.isEmpty) ? FontWeight.bold : FontWeight.normal,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    InkWell(
                      onTap: () => _showReactionDialog(l),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text('반응 기록', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF475569))),
                      ),
                    ),
                    if (allergyItem != null) ...[
                      const SizedBox(width: 6),
                      InkWell(
                        onTap: () => _showAllergyResultDialog(l, allergyItem),
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: l.allergyTestStatus == 'passed'
                                ? const Color(0xFFDCFCE7)
                                : (l.allergyTestStatus == 'caution'
                                    ? const Color(0xFFFFE4E6)
                                    : const Color(0xFFFEF3C7)),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: l.allergyTestStatus == 'passed'
                                  ? const Color(0xFF86EFAC)
                                  : (l.allergyTestStatus == 'caution'
                                      ? const Color(0xFFFDA4AF)
                                      : const Color(0xFFFCD34D)),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                l.allergyTestStatus == 'passed'
                                    ? '✅ '
                                    : (l.allergyTestStatus == 'caution' ? '❌ ' : '🌾 '),
                                style: const TextStyle(fontSize: 10),
                              ),
                              Text(
                                l.allergyTestStatus == 'passed'
                                    ? '알러지 통과'
                                    : (l.allergyTestStatus == 'caution' ? '알러지 주의' : '알러지 반응 기록'),
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: l.allergyTestStatus == 'passed'
                                      ? const Color(0xFF15803D)
                                      : (l.allergyTestStatus == 'caution' ? const Color(0xFFBE123C) : const Color(0xFFB45309)),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    if (l.isPlanned) ...[
                      const SizedBox(width: 6),
                      InkWell(
                        onTap: () => _handleCompleteMealTap(l),
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: appPrimaryColor,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text('식사 완료', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white)),
                        ),
                      ),
                    ] else ...[
                      const SizedBox(width: 6),
                      InkWell(
                        onTap: () => _confirmRevertMeal(l),
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFCBD5E1)),
                          ),
                          child: const Text('완료 취소', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF64748B))),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // 미등록 식단 슬롯 플레이스홀더 카드 (점선/연한 테두리)
  Widget _buildEmptyMealCard(MealType mealType) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0), style: BorderStyle.solid),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Text(
                mealType.label,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF475569)),
              ),
              const SizedBox(width: 6),
              const Text(
                '· (미등록)',
                style: TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
              ),
            ],
          ),
          InkWell(
            onTap: () => widget.onSwitchTab(2),
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Text(
                '+ ${mealType.label} 계획 작성',
                style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF334155)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final logs = _getLogsForDate(_selectedDate);
    final dday = calculateDdayString(_selectedDate, widget.birthDate, widget.weaningStartDate);

    // Check which meal types are registered for this day
    final registeredTypes = logs.map((l) => l.mealType).toSet();
    final missingTypes = [MealType.first, MealType.second, MealType.snack].where((m) => !registeredTypes.contains(m)).toList();

    return Column(
      children: [
        const SizedBox(height: 4),
        // 1. 큐브 추가 제안 배너 (기한 임박 큐브 발생 시 부드러운 앰버로 안내)
        _buildRescueBanner(logs),

        // 2. 주간 스트립 캘린더
        _buildWeeklyStripCalendar(),

        // 3. 식단 목록 헤더 (날짜 + 식단 계획 추가 버튼)
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${_selectedDate.month}월 ${_selectedDate.day}일 (${_getKoreanWeekday(_selectedDate)}) 식단',
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
                  ),
                  if (dday.isNotEmpty)
                    Text(
                      dday,
                      style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: appTextColor),
                    ),
                ],
              ),
              InkWell(
                onTap: () => widget.onSwitchTab(2),
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: appPrimaryColor,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(color: appPrimaryColor.withOpacity(0.3), blurRadius: 3, offset: const Offset(0, 1)),
                    ],
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.add, size: 13, color: Colors.white),
                      SizedBox(width: 3),
                      Text('식단 계획 추가', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        // 4. 식단 카드 리스트
        Expanded(
          child: ListView(
            padding: const EdgeInsets.only(top: 4, bottom: 16),
            children: [
              ...logs.map((l) => _buildMealCard(l, _getNewIngredients(l))),
              if (missingTypes.isNotEmpty && logs.isNotEmpty) ...[
                const SizedBox(height: 2),
                _buildEmptyMealCard(missingTypes.first),
              ],
              if (logs.isEmpty)
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  alignment: Alignment.center,
                  child: Column(
                    children: [
                      const Text('🥣', style: TextStyle(fontSize: 28)),
                      const SizedBox(height: 8),
                      const Text('등록된 식단이 없습니다.', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF64748B))),
                      const SizedBox(height: 4),
                      const Text('아기를 위한 새로운 토핑 식단을 계획해 보세요.', style: TextStyle(fontSize: 11, color: Color(0xFF94A3B8))),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: appPrimaryColor,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () => widget.onSwitchTab(2),
                        child: const Text('식단 계획 작성하기', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

// ==========================================
// 3. 큐브 보관함 & 제작 필요 허브 (스마트 보관함)
// ==========================================
class CubeStorageHubTab extends StatefulWidget {
  final List<CubeItem> cubes;
  final List<MealLog> mealLogs;
  final List<TriedIngredient> triedIngredients;
  final Function(CubeItem, int, [int?]) onUpdateQty;
  final Function(CubeItem) onAddCube;
  final Function(CubeItem, String, FoodCategory, int, int, DateTime, int, String, [int?]) onEditCube;
  final Function(CubeItem) onDiscardCube;
  final Function(CubeItem) onDeleteCube;
  final Function(CubeItem, int) onExtendCube;
  final Function(CubeItem, int, int, DateTime, int, String, [bool, bool]) onRestock;
  final Function(CubeItem, String, FoodCategory, int, String)? onEditPlannedTopping;
  final Function(CubeItem)? onDeletePlannedTopping;

  const CubeStorageHubTab({
    super.key,
    required this.cubes,
    required this.mealLogs,
    required this.triedIngredients,
    required this.onUpdateQty,
    required this.onAddCube,
    required this.onEditCube,
    required this.onDiscardCube,
    required this.onDeleteCube,
    required this.onExtendCube,
    required this.onRestock,
    this.onEditPlannedTopping,
    this.onDeletePlannedTopping,
  });

  @override
  State<CubeStorageHubTab> createState() => _CubeStorageHubTabState();
}

class _CubeStorageHubTabState extends State<CubeStorageHubTab> {
  int _subTabIndex = 0;

  int _computeNeededCount() {
    return RestockPlanTab.computeItems(
      cubes: widget.cubes,
      mealLogs: widget.mealLogs,
      triedIngredients: widget.triedIngredients,
    ).where((i) => i.priorityTier < 4).length;
  }

  @override
  Widget build(BuildContext context) {
    final neededCount = _computeNeededCount();
    final ownedCount = widget.cubes.where((c) => !c.isPlannedOnly && c.quantity > 0).length;

    return Column(
      children: [
        // Clean Sub-Tab Segmented Control (보관함 / 제작 필요 - ui_redesign_preview.html)
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => setState(() => _subTabIndex = 0),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: _subTabIndex == 0 ? Colors.white : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: _subTabIndex == 0 ? [const BoxShadow(color: Color(0x0C000000), blurRadius: 4, offset: Offset(0, 1))] : null,
                    ),
                    alignment: Alignment.center,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('보관함', style: TextStyle(fontSize: 12, fontWeight: _subTabIndex == 0 ? FontWeight.bold : FontWeight.w600, color: _subTabIndex == 0 ? const Color(0xFF0F172A) : const Color(0xFF64748B))),
                        const SizedBox(width: 5),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                          decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(10)),
                          child: Text('$ownedCount', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF64748B))),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                child: InkWell(
                  onTap: () => setState(() => _subTabIndex = 1),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: _subTabIndex == 1 ? Colors.white : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: _subTabIndex == 1 ? [const BoxShadow(color: Color(0x0C000000), blurRadius: 4, offset: Offset(0, 1))] : null,
                    ),
                    alignment: Alignment.center,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('제작 필요', style: TextStyle(fontSize: 12, fontWeight: _subTabIndex == 1 ? FontWeight.bold : FontWeight.w600, color: _subTabIndex == 1 ? const Color(0xFF0F172A) : const Color(0xFF64748B))),
                        if (neededCount > 0) ...[
                          const SizedBox(width: 5),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                            decoration: BoxDecoration(color: appPrimaryColor, borderRadius: BorderRadius.circular(10)),
                            child: Text('$neededCount', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white)),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: IndexedStack(
            index: _subTabIndex,
            children: [
              CubeStockTab(
                cubes: widget.cubes,
                mealLogs: widget.mealLogs,
                neededCount: neededCount,
                onGoToNeeded: () => setState(() => _subTabIndex = 1),
                onUpdateQty: widget.onUpdateQty,
                onAddCube: widget.onAddCube,
                onEditCube: widget.onEditCube,
                onDiscardCube: widget.onDiscardCube,
                onDeleteCube: widget.onDeleteCube,
                onExtendCube: widget.onExtendCube,
              ),
              RestockPlanTab(
                cubes: widget.cubes,
                mealLogs: widget.mealLogs,
                triedIngredients: widget.triedIngredients,
                onRestock: widget.onRestock,
                onEditPlannedTopping: widget.onEditPlannedTopping,
                onDeletePlannedTopping: widget.onDeletePlannedTopping,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// 2열 트레이 그리드 보관함 뷰 (CubeStockTab)
class CubeStockTab extends StatefulWidget {
  final List<CubeItem> cubes;
  final List<MealLog> mealLogs;
  final int neededCount;
  final VoidCallback onGoToNeeded;
  final Function(CubeItem, int, [int?]) onUpdateQty;
  final Function(CubeItem) onAddCube;
  final Function(CubeItem, String, FoodCategory, int, int, DateTime, int, String, [int?]) onEditCube;
  final Function(CubeItem) onDiscardCube;
  final Function(CubeItem) onDeleteCube;
  final Function(CubeItem, int) onExtendCube;

  const CubeStockTab({
    super.key,
    required this.cubes,
    required this.mealLogs,
    required this.neededCount,
    required this.onGoToNeeded,
    required this.onUpdateQty,
    required this.onAddCube,
    required this.onEditCube,
    required this.onDiscardCube,
    required this.onDeleteCube,
    required this.onExtendCube,
  });

  @override
  State<CubeStockTab> createState() => _CubeStockTabState();
}

class _CubeStockTabState extends State<CubeStockTab> {
  FoodCategory? _selCat;

  void _showAddDialog() {
    final nCtrl = TextEditingController();
    final weightCtrl = TextEditingController(text: '10');
    final qtyCtrl = TextEditingController(text: '6');
    FoodCategory cat = FoodCategory.vegetable;
    DateTime mDate = DateTime.now();
    int shelfDays = 14;
    String selectedSubOption = '';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('새 큐브 등록', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(controller: nCtrl, decoration: const InputDecoration(labelText: '식재료명 (예: 감자, 닭고기)')),
                const SizedBox(height: 10),
                DropdownButtonFormField<FoodCategory>(
                  value: cat,
                  decoration: const InputDecoration(labelText: '카테고리'),
                  items: FoodCategory.values.map((c) => DropdownMenuItem(value: c, child: Text(c.label))).toList(),
                  onChanged: (v) => setDState(() {
                    cat = v!;
                    selectedSubOption = '';
                  }),
                ),
                if (cat == FoodCategory.grain) ...[
                  const SizedBox(height: 10),
                  Text('배죽 옵션 (선택)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey.shade700)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: kGrainPorridgeOptions.map((opt) {
                      final isSel = selectedSubOption == opt;
                      return ChoiceChip(
                        label: Text(opt, style: TextStyle(fontSize: 11, fontWeight: isSel ? FontWeight.bold : FontWeight.normal, color: isSel ? Colors.white : Colors.black87)),
                        selected: isSel,
                        selectedColor: appPrimaryColor,
                        backgroundColor: const Color(0xFFF1F5F9),
                        showCheckmark: false,
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 0),
                        onSelected: (val) => setDState(() => selectedSubOption = val ? opt : ''),
                      );
                    }).toList(),
                  ),
                ] else if (cat == FoodCategory.meat) ...[
                  const SizedBox(height: 10),
                  Text('부위 옵션 (선택)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey.shade700)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: kMeatCutOptions.map((opt) {
                      final isSel = selectedSubOption == opt;
                      return ChoiceChip(
                        label: Text(opt, style: TextStyle(fontSize: 11, fontWeight: isSel ? FontWeight.bold : FontWeight.normal, color: isSel ? Colors.white : Colors.black87)),
                        selected: isSel,
                        selectedColor: appPrimaryColor,
                        backgroundColor: const Color(0xFFF1F5F9),
                        showCheckmark: false,
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 0),
                        onSelected: (val) => setDState(() => selectedSubOption = val ? opt : ''),
                      );
                    }).toList(),
                  ),
                ],
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(child: TextField(controller: weightCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: '1개 용량 (g)'))),
                    const SizedBox(width: 8),
                    Expanded(child: TextField(controller: qtyCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: '만든 개수'))),
                  ],
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<int>(
                  value: shelfDays,
                  decoration: const InputDecoration(labelText: '보관 기한'),
                  items: const [
                    DropdownMenuItem(value: 3, child: Text('3일 (냉장)')),
                    DropdownMenuItem(value: 7, child: Text('7일 (1주일 권장)')),
                    DropdownMenuItem(value: 14, child: Text('14일 (2주)')),
                  ],
                  onChanged: (v) => setDState(() => shelfDays = v!),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('제조일: ${mDate.month}.${mDate.day}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    TextButton.icon(
                      icon: const Icon(Icons.calendar_today, size: 14),
                      label: const Text('날짜 변경'),
                      onPressed: () async {
                        final p = await showDatePicker(context: context, initialDate: mDate, firstDate: DateTime.now().subtract(const Duration(days: 60)), lastDate: DateTime.now());
                        if (p != null) setDState(() => mDate = p);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('취소')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: appPrimaryColor, foregroundColor: Colors.white),
              onPressed: () {
                if (nCtrl.text.trim().isEmpty) return;
                widget.onAddCube(CubeItem(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  name: nCtrl.text.trim(),
                  category: cat,
                  unitWeight: int.tryParse(weightCtrl.text) ?? 10,
                  quantity: int.tryParse(qtyCtrl.text) ?? 6,
                  madeDate: mDate,
                  expireDate: mDate.add(Duration(days: shelfDays)),
                  subOption: selectedSubOption,
                  isPlannedOnly: false,
                ));
                Navigator.pop(ctx);
              },
              child: const Text('등록'),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditDialog(CubeItem c, {CubeBatch? targetBatch}) {
    final nCtrl = TextEditingController(text: c.name);
    final weightCtrl = TextEditingController(text: '${targetBatch?.unitWeight ?? c.unitWeight}');
    final qtyCtrl = TextEditingController(text: '${targetBatch?.quantity ?? c.quantity}');
    FoodCategory cat = c.category;
    DateTime mDate = targetBatch?.madeDate ?? c.madeDate;
    final expRef = targetBatch?.expireDate ?? c.expireDate;
    int shelfDays = expRef.difference(mDate).inDays;
    if (shelfDays < 3) shelfDays = 3;
    if (shelfDays != 3 && shelfDays != 7 && shelfDays != 14) shelfDays = 14;
    String selectedSubOption = c.subOption;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            targetBatch != null ? '${c.name} (${targetBatch.unitWeight}g 묶음) 수정' : '${c.name} 큐브 수정',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(controller: nCtrl, decoration: const InputDecoration(labelText: '식재료명')),
                const SizedBox(height: 10),
                DropdownButtonFormField<FoodCategory>(
                  value: cat,
                  decoration: const InputDecoration(labelText: '카테고리'),
                  items: FoodCategory.values.map((c) => DropdownMenuItem(value: c, child: Text(c.label))).toList(),
                  onChanged: (v) => setDState(() {
                    cat = v!;
                    selectedSubOption = '';
                  }),
                ),
                if (cat == FoodCategory.grain) ...[
                  const SizedBox(height: 10),
                  Text('배죽 옵션 (선택)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey.shade700)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: kGrainPorridgeOptions.map((opt) {
                      final isSel = selectedSubOption == opt;
                      return ChoiceChip(
                        label: Text(opt, style: TextStyle(fontSize: 11, fontWeight: isSel ? FontWeight.bold : FontWeight.normal, color: isSel ? Colors.white : Colors.black87)),
                        selected: isSel,
                        selectedColor: appPrimaryColor,
                        backgroundColor: const Color(0xFFF1F5F9),
                        showCheckmark: false,
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 0),
                        onSelected: (val) => setDState(() => selectedSubOption = val ? opt : ''),
                      );
                    }).toList(),
                  ),
                ] else if (cat == FoodCategory.meat) ...[
                  const SizedBox(height: 10),
                  Text('부위 옵션 (선택)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey.shade700)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: kMeatCutOptions.map((opt) {
                      final isSel = selectedSubOption == opt;
                      return ChoiceChip(
                        label: Text(opt, style: TextStyle(fontSize: 11, fontWeight: isSel ? FontWeight.bold : FontWeight.normal, color: isSel ? Colors.white : Colors.black87)),
                        selected: isSel,
                        selectedColor: appPrimaryColor,
                        backgroundColor: const Color(0xFFF1F5F9),
                        showCheckmark: false,
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 0),
                        onSelected: (val) => setDState(() => selectedSubOption = val ? opt : ''),
                      );
                    }).toList(),
                  ),
                ],
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(child: TextField(controller: weightCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: '1개 용량 (g)'))),
                    const SizedBox(width: 8),
                    Expanded(child: TextField(controller: qtyCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: '현재 잔여 수량'))),
                  ],
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<int>(
                  value: shelfDays,
                  decoration: const InputDecoration(labelText: '보관 기한'),
                  items: const [
                    DropdownMenuItem(value: 3, child: Text('3일 (냉장)')),
                    DropdownMenuItem(value: 7, child: Text('7일 (1주일 권장)')),
                    DropdownMenuItem(value: 14, child: Text('14일 (2주)')),
                  ],
                  onChanged: (v) => setDState(() => shelfDays = v!),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('제조일: ${mDate.month}.${mDate.day}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    TextButton.icon(
                      icon: const Icon(Icons.calendar_today, size: 14),
                      label: const Text('날짜 변경'),
                      onPressed: () async {
                        final p = await showDatePicker(context: context, initialDate: mDate, firstDate: DateTime.now().subtract(const Duration(days: 60)), lastDate: DateTime.now());
                        if (p != null) setDState(() => mDate = p);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('취소')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: appPrimaryColor, foregroundColor: Colors.white),
              onPressed: () {
                if (nCtrl.text.trim().isEmpty) return;
                widget.onEditCube(
                  c,
                  nCtrl.text.trim(),
                  cat,
                  int.tryParse(weightCtrl.text) ?? (targetBatch?.unitWeight ?? c.unitWeight),
                  int.tryParse(qtyCtrl.text) ?? (targetBatch?.quantity ?? c.quantity),
                  mDate,
                  shelfDays,
                  selectedSubOption,
                  targetBatch?.unitWeight,
                );
                Navigator.pop(ctx);
              },
              child: const Text('수정 완료'),
            ),
          ],
        ),
      ),
    );
  }

  MealLog? _getUpcomingMealIn3Days(CubeItem c) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final limit = today.add(const Duration(days: 4));
    for (final m in widget.mealLogs) {
      final mDate = DateTime(m.time.year, m.time.month, m.time.day);
      if (mDate.isAfter(today.subtract(const Duration(days: 1))) && mDate.isBefore(limit)) {
        final matchId = m.cubeUsage.containsKey(c.id);
        final baseC = getCanonicalBaseIngredient(c.name);
        final matchName = m.ingredients.any((ing) {
          final baseIng = getCanonicalBaseIngredient(ing);
          return ing.contains(c.name) || c.name.contains(ing) || (baseC.isNotEmpty && baseC == baseIng);
        });
        if (matchId || matchName) {
          return m;
        }
      }
    }
    return null;
  }

  void _showSafeDiscardDialog(CubeItem c) {
    final daysSinceMade = DateTime.now().difference(c.madeDate).inDays;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        titlePadding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
        contentPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFFFEBEE),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.warning_amber_rounded, color: Color(0xFFE53935), size: 22),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Text('안전 폐기 권장 가이드', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFFC62828))),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF1F2),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFFECDD3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${getFoodEmoji(c.name)} [${c.displayName}] 보관 기간: ${daysSinceMade}일 경과',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF9F1239)),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '제조일: ${c.madeDate.month}월 ${c.madeDate.day}일 · 잔여 수량: ${c.quantity}개',
                    style: const TextStyle(fontSize: 11, color: Color(0xFFBE123C)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              '소아청소년과 이유식 안전 지침에 따르면 영유아 냉동 큐브는 세균 번식 및 수분·영양 손실 방지를 위해 최대 14일 이내 소비가 원칙입니다.',
              style: TextStyle(fontSize: 12, color: Color(0xFF334155), height: 1.4),
            ),
            const SizedBox(height: 8),
            const Text(
              '기준일을 초과한 큐브는 아기의 소화기 건강을 위해 더 이상 기한을 연장하지 않고 즉시 폐기를 권장합니다.',
              style: TextStyle(fontSize: 11.5, color: Color(0xFFE53935), fontWeight: FontWeight.w600, height: 1.3),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('💡 ', style: TextStyle(fontSize: 12)),
                  Expanded(
                    child: Text(
                      '폐기 시 수량이 0개로 정리되며, [제작 필요] 탭에 자동 등록되어 신선한 큐브를 새로 만들 수 있도록 유도합니다.',
                      style: TextStyle(fontSize: 11, color: Color(0xFF64748B), height: 1.3),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('닫기', style: TextStyle(color: Color(0xFF64748B))),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE11D48),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            ),
            icon: const Icon(Icons.delete_sweep_rounded, size: 16),
            label: const Text('안전 폐기 후 [제작 필요] 등록', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            onPressed: () {
              Navigator.pop(ctx);
              widget.onDiscardCube(c);
            },
          ),
        ],
      ),
    );
  }

  void _showExtensionDialog(CubeItem c, MealLog? upcomingMeal) {
    final currentExp = c.expireDate;
    final extendedExp = currentExp.add(const Duration(days: 3));
    final daysSinceMade = DateTime.now().difference(c.madeDate).inDays;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        titlePadding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
        contentPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF3C7),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.hourglass_top_rounded, color: Color(0xFFD97706), size: 22),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Text('소비기한 연장 신청 (+3일)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF92400E))),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (upcomingMeal != null) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0FDF4),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFBBF7D0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.check_circle_rounded, color: Color(0xFF16A34A), size: 16),
                        const SizedBox(width: 6),
                        const Text('식단 계획 확인 완료', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF166534))),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '• 현재 기한: ${currentExp.month}월 ${currentExp.day}일 (${c.dDayText})',
                      style: const TextStyle(fontSize: 11.5, color: Color(0xFF334155)),
                    ),
                    Text(
                      '• 연장 후 기한: ${extendedExp.month}월 ${extendedExp.day}일 (+3일 연장)',
                      style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: Color(0xFF15803D)),
                    ),
                    Text(
                      '• 식단 연계: ${upcomingMeal.time.month}월 ${upcomingMeal.time.day}일 (${upcomingMeal.mealType.label}) 예정',
                      style: const TextStyle(fontSize: 11.5, color: Color(0xFF15803D)),
                    ),
                  ],
                ),
              ),
            ] else ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFBEB),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFFDE68A)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('ℹ️ 예정된 식단 안내', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF92400E))),
                    const SizedBox(height: 4),
                    const Text(
                      '3일 이내에 배정된 식단이 없으나, 급여 계획이 있으신 경우 기한을 +3일 연장할 수 있습니다.',
                      style: TextStyle(fontSize: 11.5, color: Color(0xFF78350F)),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Text(
                '💡 현재 보관일: ${daysSinceMade}일째 (소아과 권장 14일 초과 시 안전 폐기 안내가 제공됩니다)',
                style: const TextStyle(fontSize: 11, color: Color(0xFF64748B), height: 1.3),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('취소', style: TextStyle(color: Color(0xFF64748B))),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFD97706),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            ),
            icon: const Icon(Icons.update_rounded, size: 16),
            label: const Text('+3일 안심 기한 연장하기', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            onPressed: () {
              Navigator.pop(ctx);
              widget.onExtendCube(c, 3);
            },
          ),
        ],
      ),
    );
  }

  void _showCubeOptionDialog(CubeItem c) {
    final now = DateTime.now();
    final daysSinceMade = now.difference(c.madeDate).inDays;
    final isOver14Days = daysSinceMade >= 14;
    final upcomingMeal = _getUpcomingMealIn3Days(c);

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(color: const Color(0xFFCBD5E1), borderRadius: BorderRadius.circular(2)),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Text(getFoodEmoji(c.name), style: const TextStyle(fontSize: 22)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${c.displayName} 관리', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                        Text('제조: ${c.madeDate.month}월 ${c.madeDate.day}일 (${daysSinceMade}일 경과) · 기한: ${c.dDayText}',
                            style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (c.hasMultipleWeights) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '⚖️ 용량별 보유 현황 (개별 조절 가능)',
                        style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
                      ),
                      const SizedBox(height: 6),
                      ...c.activeBatches.asMap().entries.map((entry) {
                        final bIdx = entry.key;
                        final b = entry.value;
                        final isOldest = bIdx == 0;
                        return Container(
                          margin: const EdgeInsets.only(bottom: 5),
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: isOldest ? const Color(0xFFFFFBEB) : const Color(0xFFF0FDF4),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isOldest ? const Color(0xFFFDE68A) : const Color(0xFFBBF7D0),
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${b.unitWeight}g × ${b.quantity}개 (${b.unitWeight * b.quantity}g)',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                        color: isOldest ? const Color(0xFF92400E) : const Color(0xFF065F46),
                                      ),
                                    ),
                                    Text(
                                      '제조 ${b.madeDate.month}.${b.madeDate.day} · ${b.dDayText}${isOldest ? " (선입선출 우선)" : ""}',
                                      style: const TextStyle(fontSize: 10, color: Color(0xFF64748B)),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                                padding: EdgeInsets.zero,
                                icon: const Icon(Icons.remove_circle_outline, size: 18, color: Color(0xFF475569)),
                                onPressed: () {
                                  widget.onUpdateQty(c, -1, b.unitWeight);
                                  Navigator.pop(ctx);
                                },
                              ),
                              IconButton(
                                constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                                padding: EdgeInsets.zero,
                                icon: Icon(Icons.add_circle_outline, size: 18, color: appPrimaryColor),
                                onPressed: () {
                                  widget.onUpdateQty(c, 1, b.unitWeight);
                                  Navigator.pop(ctx);
                                },
                              ),
                              TextButton(
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  minimumSize: Size.zero,
                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                ),
                                onPressed: () {
                                  Navigator.pop(ctx);
                                  _showEditDialog(c, targetBatch: b);
                                },
                                child: const Text('수정', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ],
              if (c.quantity > 0 && !c.isPlannedOnly) ...[
                if (isOver14Days)
                  ListTile(
                    leading: const Icon(Icons.warning_amber_rounded, color: Color(0xFFE53935)),
                    title: const Text('소아과 기준 안전 폐기 안내', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFFE53935))),
                    subtitle: const Text('14일 초과: 아기 건강을 위해 폐기 및 신규 제작 권장', style: TextStyle(fontSize: 11)),
                    onTap: () {
                      Navigator.pop(ctx);
                      _showSafeDiscardDialog(c);
                    },
                  )
                else
                  ListTile(
                    leading: const Icon(Icons.update_rounded, color: Color(0xFFD97706)),
                    title: const Text('소비기한 +3일 안심 연장', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFFD97706))),
                    subtitle: Text(
                      upcomingMeal != null
                          ? '${upcomingMeal.time.month}월 ${upcomingMeal.time.day}일 식단 계획 확인됨 (연장 가능)'
                          : '예정 식단 연계 및 +3일 연장',
                      style: const TextStyle(fontSize: 11),
                    ),
                    onTap: () {
                      Navigator.pop(ctx);
                      _showExtensionDialog(c, upcomingMeal);
                    },
                  ),
              ],
              ListTile(
                leading: const Icon(Icons.edit_outlined, color: Color(0xFF475569)),
                title: const Text('정보 수정', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                subtitle: const Text('수량, 용량, 배죽/부위 옵션 수정', style: TextStyle(fontSize: 11)),
                onTap: () {
                  Navigator.pop(ctx);
                  _showEditDialog(c);
                },
              ),
              if (c.quantity > 0 && !c.isPlannedOnly)
                ListTile(
                  leading: const Icon(Icons.delete_sweep_outlined, color: Color(0xFFE53935)),
                  title: const Text('기한만료 폐기 (재고 0개 처리)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFFE53935))),
                  subtitle: const Text('재고를 0으로 만들고 [제작 필요]로 자동 연동', style: TextStyle(fontSize: 11)),
                  onTap: () {
                    Navigator.pop(ctx);
                    widget.onDiscardCube(c);
                  },
                ),
              ListTile(
                leading: const Icon(Icons.delete_outline, color: Colors.red),
                title: const Text('보관함에서 완전히 삭제', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.red)),
                onTap: () {
                  Navigator.pop(ctx);
                  widget.onDeleteCube(c);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 2열 트레이 그리드 카드 빌더
  Widget _buildCubeGridCard(CubeItem c) {
    final isUnownedOrDiscarded = c.isPlannedOnly || c.quantity == 0;
    final daysSinceMade = DateTime.now().difference(c.madeDate).inDays;
    final isOver14Days = !isUnownedOrDiscarded && daysSinceMade >= 14;
    final isExpiring = !isUnownedOrDiscarded && c.daysRemaining >= 0 && c.daysRemaining <= 3;
    final isLowStock = !isUnownedOrDiscarded && c.quantity <= 3;
    final hasMulti = !isUnownedOrDiscarded && c.hasMultipleWeights;
    final upcomingMeal = _getUpcomingMealIn3Days(c);
    final emoji = getFoodEmoji(c.name);

    final totalDots = (c.quantity > 6) ? c.quantity : 6;
    final filledDots = c.quantity.clamp(0, totalDots);
    final oldestBatchQty = hasMulti ? c.activeBatches.first.quantity : 0;

    return InkWell(
      onTap: () => _showCubeOptionDialog(c),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isOver14Days
              ? const Color(0xFFFFF1F2)
              : (isExpiring
                  ? const Color(0xFFFFF5F5)
                  : (hasMulti ? const Color(0xFFF0FDF4) : (isLowStock ? const Color(0xFFFFFBEB) : Colors.white))),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isOver14Days
                ? const Color(0xFFFDA4AF)
                : (isExpiring
                    ? const Color(0xFFFCA5A5)
                    : (hasMulti
                        ? appPrimaryColor.withOpacity(0.55)
                        : (isLowStock ? const Color(0xFFFDE68A) : const Color(0xFFE2E8F0)))),
            width: (isOver14Days || isExpiring || isLowStock || hasMulti) ? 1.5 : 1.0,
          ),
          boxShadow: const [
            BoxShadow(color: Color(0x06000000), blurRadius: 4, offset: Offset(0, 1)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Text(emoji, style: const TextStyle(fontSize: 16)),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              c.name,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                color: isOver14Days
                                    ? const Color(0xFF9F1239)
                                    : (isExpiring ? const Color(0xFF7F1D1D) : const Color(0xFF0F172A)),
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (isOver14Days)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFE4E6),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: const Color(0xFFFDA4AF)),
                        ),
                        child: const Text(
                          '● 14일 초과',
                          style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: Color(0xFFE11D48)),
                        ),
                      )
                    else if (isExpiring)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEE2E2),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: const Color(0xFFFECACA)),
                        ),
                        child: Text(
                          '● ${c.dDayText} 임박',
                          style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: Color(0xFFDC2626)),
                        ),
                      )
                    else if (hasMulti)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                        decoration: BoxDecoration(
                          color: const Color(0xFFD1FAE5),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '${c.activeBatches.length}종 용량',
                          style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: Color(0xFF047857)),
                        ),
                      )
                    else if (isLowStock)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF3C7),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: const Color(0xFFFDE68A)),
                        ),
                        child: Text(
                          '⚠️ 잔여 ${c.quantity}개',
                          style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: Color(0xFFB45309)),
                        ),
                      )
                    else if (c.subOption.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                        decoration: BoxDecoration(
                          color: appLightAccentColor,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: appPrimaryColor.withOpacity(0.3)),
                        ),
                        child: Text(
                          c.subOption,
                          style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: appTextColor),
                        ),
                      )
                    else
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          c.category.label,
                          style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w600, color: Color(0xFF64748B)),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                if (hasMulti) ...[
                  ...c.activeBatches.take(2).toList().asMap().entries.map((entry) {
                    final isOldest = entry.key == 0;
                    final b = entry.value;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 3),
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: isOldest ? const Color(0xFFFEF3C7) : const Color(0xFFECFDF5),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: isOldest ? const Color(0xFFFDE68A) : const Color(0xFFA7F3D0),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${b.unitWeight}g × ${b.quantity}개',
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              color: isOldest ? const Color(0xFF92400E) : const Color(0xFF065F46),
                            ),
                          ),
                          Text(
                            b.dDayText,
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              color: b.daysRemaining <= 2
                                  ? const Color(0xFFDC2626)
                                  : (isOldest ? const Color(0xFFB45309) : const Color(0xFF047857)),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                  if (c.activeBatches.length > 2)
                    Text(
                      '+${c.activeBatches.length - 2}종 더 있음 (탭하여 관리)',
                      style: const TextStyle(fontSize: 8.5, color: Color(0xFF64748B)),
                    ),
                ] else
                  Text(
                    '${c.unitWeight}g · ${c.dDayText}',
                    style: TextStyle(
                      fontSize: 10,
                      color: isOver14Days
                          ? const Color(0xFFE11D48)
                          : (isExpiring ? const Color(0xFFDC2626).withOpacity(0.85) : const Color(0xFF94A3B8)),
                      fontWeight: (isOver14Days || isExpiring) ? FontWeight.w700 : FontWeight.normal,
                    ),
                  ),
              ],
            ),

            // 트레이 시각화 도트 (다중 용량 시 기존 묶음=호박색, 신규 묶음=테마색으로 구분)
            Row(
              children: List.generate(totalDots > 8 ? 8 : totalDots, (idx) {
                final isFilled = idx < filledDots;
                final isOldDot = hasMulti && idx < oldestBatchQty;
                return Container(
                  width: 10,
                  height: 10,
                  margin: const EdgeInsets.only(right: 3),
                  decoration: BoxDecoration(
                    color: isFilled
                        ? (isOver14Days
                            ? const Color(0xFFE11D48)
                            : (isExpiring
                                ? const Color(0xFFEF4444)
                                : (isOldDot ? const Color(0xFFF59E0B) : appPrimaryColor)))
                        : const Color(0xFFE2E8F0),
                    borderRadius: BorderRadius.circular(2.5),
                  ),
                );
              }),
            ),

            // 하단: 수량 표시 및 증감 스텝퍼
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    hasMulti ? '총 ${c.quantity}개 (${c.totalGrams}g)' : '${c.quantity}개 (${c.totalGrams}g)',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      color: isOver14Days
                          ? const Color(0xFF9F1239)
                          : (isExpiring ? const Color(0xFF991B1B) : const Color(0xFF0F172A)),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (isOver14Days)
                  InkWell(
                    onTap: () => _showSafeDiscardDialog(c),
                    borderRadius: BorderRadius.circular(6),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE11D48),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text('폐기 안내', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.white)),
                    ),
                  )
                else if (isExpiring)
                  InkWell(
                    onTap: () => _showExtensionDialog(c, upcomingMeal),
                    borderRadius: BorderRadius.circular(6),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFD97706),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text('⏳ 연장', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.white)),
                    ),
                  )
                else if (isUnownedOrDiscarded)
                  InkWell(
                    onTap: () => _showEditDialog(c),
                    borderRadius: BorderRadius.circular(6),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text('관리', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Color(0xFF475569))),
                    ),
                  )
                else
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      InkWell(
                        onTap: () => widget.onUpdateQty(c, -1),
                        borderRadius: BorderRadius.circular(6),
                        child: Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          alignment: Alignment.center,
                          child: const Text('-', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF334155))),
                        ),
                      ),
                      const SizedBox(width: 4),
                      InkWell(
                        onTap: () => widget.onUpdateQty(c, 1),
                        borderRadius: BorderRadius.circular(6),
                        child: Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          alignment: Alignment.center,
                          child: const Text('+', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF334155))),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // + 새 큐브 추가 카드 (점선 그리드 아이템)
  Widget _buildAddCubeGridCard() {
    return InkWell(
      onTap: _showAddDialog,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFCBD5E1), style: BorderStyle.solid, width: 1.5),
        ),
        alignment: Alignment.center,
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('+ 새 큐브', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF334155))),
            SizedBox(height: 2),
            Text('배죽/부위 옵션', style: TextStyle(fontSize: 9.5, color: Color(0xFF94A3B8))),
          ],
        ),
      ),
    );
  }

  Widget _buildCatFilterChip(FoodCategory? cat, String label) {
    final isSel = _selCat == cat;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: InkWell(
        onTap: () => setState(() => _selCat = cat),
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: isSel ? appPrimaryColor : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: isSel ? appPrimaryColor : const Color(0xFFE2E8F0)),
            boxShadow: isSel ? [BoxShadow(color: appPrimaryColor.withOpacity(0.3), blurRadius: 4, offset: const Offset(0, 1))] : null,
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: isSel ? FontWeight.bold : FontWeight.normal,
              color: isSel ? Colors.white : const Color(0xFF475569),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // 4. 보관함 페이지에서는 현재 제작되어 실제 보유 중인 큐브(!isPlannedOnly && quantity > 0)만 노출
    // (식단계획에 있는 미제작 식재료는 보여주지 않고, 제작 완료 버튼이 눌리면 그 때 나타남)
    final ownedCubes = widget.cubes.where((c) => !c.isPlannedOnly && c.quantity > 0).toList();
    final filtered = _selCat == null ? ownedCubes : ownedCubes.where((c) => c.category == _selCat).toList();

    filtered.sort((a, b) {
      return a.daysRemaining.compareTo(b.daysRemaining);
    });

    final totalOwned = ownedCubes.length;

    return Column(
      children: [
        // 1. 제작 필요 큐브 존재 시 알림 배너
        if (widget.neededCount > 0)
          InkWell(
            onTap: widget.onGoToNeeded,
            borderRadius: BorderRadius.circular(16),
            child: Container(
              margin: const EdgeInsets.fromLTRB(16, 4, 16, 6),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: appLightAccentColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: appPrimaryColor.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${widget.neededCount}가지 큐브 제작 필요',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: appTextColor),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          '내일/모레 식단을 위해 미리 만들어두세요.',
                          style: TextStyle(fontSize: 10, color: appTextColor.withOpacity(0.8)),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: appPrimaryColor.withOpacity(0.4)),
                    ),
                    child: Text(
                      '목록 보기 →',
                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: appTextColor),
                    ),
                  ),
                ],
              ),
            ),
          ),

        // 2. 카테고리 필터 칩 (이모지 없이 미니멀한 텍스트 칩 - ui_redesign_preview.html)
        Container(
          height: 34,
          margin: const EdgeInsets.symmetric(vertical: 4),
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              _buildCatFilterChip(null, '전체 ($totalOwned)'),
              _buildCatFilterChip(FoodCategory.grain, '곡류'),
              _buildCatFilterChip(FoodCategory.meat, '육류'),
              _buildCatFilterChip(FoodCategory.vegetable, '채소'),
              _buildCatFilterChip(FoodCategory.fruit, '과일'),
              _buildCatFilterChip(FoodCategory.etc, '기타'),
            ],
          ),
        ),

        // 3. 2열 트레이 그리드 뷰 (2-Column Storage Grid)
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.84,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemCount: filtered.length + 1,
            itemBuilder: (ctx, i) {
              if (i == filtered.length) {
                return _buildAddCubeGridCard();
              }
              final c = filtered[i];
              return _buildCubeGridCard(c);
            },
          ),
        ),
      ],
    );
  }
}

// ==========================================
// 4. 제작 필요 화면 (RestockPlanTab)
// ==========================================
enum RestockFilter { all, owned, unowned, unplanned }

class RestockPlanTab extends StatefulWidget {
  final List<CubeItem> cubes;
  final List<MealLog> mealLogs;
  final List<TriedIngredient> triedIngredients;
  final Function(CubeItem, int, int, DateTime, int, String, [bool, bool]) onRestock;
  final Function(CubeItem, String, FoodCategory, int, String)? onEditPlannedTopping;
  final Function(CubeItem)? onDeletePlannedTopping;

  const RestockPlanTab({
    super.key,
    required this.cubes,
    required this.mealLogs,
    required this.triedIngredients,
    required this.onRestock,
    this.onEditPlannedTopping,
    this.onDeletePlannedTopping,
  });

  /// 제작이 급한 순서대로 제작 필요 목록 계산 (보관함 배지 개수와 100% 동일 로직 공유)
  static List<RestockPlanItem> computeItems({
    required List<CubeItem> cubes,
    required List<MealLog> mealLogs,
    required List<TriedIngredient> triedIngredients,
  }) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    // 냉동 큐브 권장 소비기한(14일) 기준: 오늘 포함 2주(14일) 이내 식단만 집계하여 과다 제작/폐기 방지
    final twoWeeksLimit = today.add(const Duration(days: 14));

    final upcomingLogs = mealLogs.where((l) {
      final logDay = DateTime(l.time.year, l.time.month, l.time.day);
      if (!logDay.isBefore(twoWeeksLimit)) return false;
      final isFutureDay = logDay.isAfter(today);
      final isTodayUncompleted = logDay.isAtSameMomentAs(today) && l.isPlanned;
      return isFutureDay || isTodayUncompleted;
    }).toList()
      ..sort((a, b) => a.time.compareTo(b.time));

    Set<String> allBases = {};
    for (var c in cubes) {
      if (c.name.contains('알러지') || c.name.contains('알레르기')) continue;
      final b = getCanonicalBaseIngredient(c.name);
      if (b.isNotEmpty) allBases.add(b);
    }
    for (var l in upcomingLogs) {
      for (var ing in l.ingredients) {
        if (ing.contains('알러지') || ing.contains('알레르기')) continue;
        final b = getCanonicalBaseIngredient(ing);
        if (b.isNotEmpty) allBases.add(b);
      }
    }

    int dayDiff(DateTime dt) => DateTime(dt.year, dt.month, dt.day).difference(today).inDays;

    List<RestockPlanItem> items = [];

    for (var base in allBases) {
      final matchingCubes = cubes.where((c) => getCanonicalBaseIngredient(c.name) == base).toList();
      final activeOwnedCubes = matchingCubes.where((c) => !c.isPlannedOnly && c.quantity > 0).toList();
      final totalOwnedQty = activeOwnedCubes
          .where((c) => c.daysRemaining >= 0)
          .fold(0, (sum, c) => sum + c.quantity);

      // 보관기간 임박/만료 체크 (실보유 큐브 중 가장 빠른 소비기한 기준)
      int? minDaysRemaining;
      for (final c in activeOwnedCubes) {
        if (c.batches.isNotEmpty) {
          for (final b in c.activeBatches) {
            final d = b.daysRemaining;
            if (minDaysRemaining == null || d < minDaysRemaining) {
              minDaysRemaining = d;
            }
          }
        } else {
          final d = c.daysRemaining;
          if (minDaysRemaining == null || d < minDaysRemaining) {
            minDaysRemaining = d;
          }
        }
      }
      final bool isExpiryUrgent = minDaysRemaining != null && minDaysRemaining <= 2;

      final List<MealLog> matchedLogs = [];
      for (var l in upcomingLogs) {
        final usesByBase = l.ingredients.any((ing) => getCanonicalBaseIngredient(ing) == base);
        final usesById = matchingCubes.any((c) => (l.cubeUsage[c.id] ?? 0) > 0);
        if (usesByBase || usesById) {
          matchedLogs.add(l);
        }
      }

      int usageInLog(MealLog l) {
        int sumUsage = 0;
        for (final mc in matchingCubes) {
          sumUsage += (l.cubeUsage[mc.id] ?? 0);
        }
        if (sumUsage > 0) return sumUsage;
        int byIng = 0;
        for (final ing in l.ingredients) {
          if (getCanonicalBaseIngredient(ing) == base) {
            final mC = RegExp(r'\((\d+)개\)').firstMatch(ing);
            byIng += mC != null ? (int.tryParse(mC.group(1)!) ?? 1) : 1;
          }
        }
        return byIng;
      }

      final isFirst = !checkIsTriedIngredient(
        name: base,
        triedIngredients: triedIngredients,
        mealLogs: mealLogs,
        cubes: cubes,
      );

      final category = matchingCubes.isNotEmpty ? matchingCubes.first.category : guessCategoryByName(base);
      final defaultWeight = matchingCubes.isNotEmpty ? matchingCubes.first.unitWeight : 10;
      final recentSubOption = matchingCubes.isNotEmpty ? matchingCubes.first.subOption : '';

      // 1) 식단 계획에서 명시적으로 지정된 '미보유 증량 용량(cubeWeights)' 감지
      final Map<int, int> explicitUpgradeNeed = {};
      final Map<int, DateTime> explicitUpgradeFirstDate = {};
      for (final l in matchedLogs) {
        for (final mc in matchingCubes) {
          final cnt = l.cubeUsage[mc.id] ?? 0;
          if (cnt > 0 && l.cubeWeights.containsKey(mc.id)) {
            final reqW = l.cubeWeights[mc.id]!;
            final ownedForW = matchingCubes
                .where((c) => !c.isPlannedOnly && c.daysRemaining >= 0)
                .fold(0, (s, c) => s + c.quantityForWeight(reqW));
            if (ownedForW == 0 && totalOwnedQty > 0) {
              explicitUpgradeNeed[reqW] = (explicitUpgradeNeed[reqW] ?? 0) + cnt;
              explicitUpgradeFirstDate.putIfAbsent(reqW, () => l.time);
            }
          }
        }
      }

      bool addedUpgrade = false;
      for (final entry in explicitUpgradeNeed.entries) {
        final reqW = entry.key;
        final needQty = entry.value;
        final firstDt = explicitUpgradeFirstDate[reqW]!;
        final d = dayDiff(firstDt);
        final dLabel = d <= 0 ? '오늘' : (d == 1 ? '내일' : 'D-$d');
        final int tier = d <= 1 ? 0 : (d == 2 ? 1 : 3);
        final bool highlight = d <= 2;
        final upgradeCube = CubeItem(
          id: matchingCubes.isNotEmpty ? matchingCubes.first.id : 'virtual_${base}_$reqW',
          name: base,
          category: category,
          unitWeight: reqW,
          quantity: 0,
          madeDate: DateTime.now(),
          expireDate: DateTime.now().add(const Duration(days: 14)),
          subOption: recentSubOption,
          isPlannedOnly: true,
        );
        items.add(RestockPlanItem(
          cube: upgradeCube,
          urgency: '📈 ${reqW}g 증량 · $dLabel',
          deadline: '${firstDt.month}월 ${firstDt.day}일 식단 (2주 이내 ${reqW}g × ${needQty}개 필요)',
          color: d <= 1 ? const Color(0xFFE53935) : const Color(0xFF4F46E5),
          priorityTier: tier,
          score: d,
          ownedQty: 0,
          isUnowned: true,
          isUrgentHighlight: highlight,
          isFirstTry: isFirst,
          suggestedQty: needQty,
        ));
        addedUpgrade = true;
      }

      // 기본 대표 용량 (미보유 시 식단에 잡힌 명시 용량 우선)
      int primaryWeight = defaultWeight;
      for (final l in matchedLogs) {
        for (final mc in matchingCubes) {
          if ((l.cubeUsage[mc.id] ?? 0) > 0 && l.cubeWeights.containsKey(mc.id)) {
            primaryWeight = l.cubeWeights[mc.id]!;
            break;
          }
        }
        if (primaryWeight != defaultWeight) break;
      }

      final representativeCube = CubeItem(
        id: matchingCubes.isNotEmpty ? matchingCubes.first.id : 'virtual_${base}_${DateTime.now().millisecondsSinceEpoch}',
        name: base,
        category: category,
        unitWeight: primaryWeight,
        quantity: totalOwnedQty,
        madeDate: DateTime.now(),
        expireDate: DateTime.now().add(const Duration(days: 14)),
        subOption: recentSubOption,
        isPlannedOnly: totalOwnedQty == 0,
      );

      // 2) 미보유(0개) — 유효 재고 0개 (보관함 만료 잔여가 있는 경우 포함)
      if (totalOwnedQty == 0) {
        final nextUse = matchedLogs.isNotEmpty ? matchedLogs.first.time : null;
        final totalNeedQty = matchedLogs.fold(0, (s, l) => s + usageInLog(l));
        final bool hasExpiredInFreezer = minDaysRemaining != null && minDaysRemaining < 0;

        if (nextUse != null) {
          final d = dayDiff(nextUse);
          final urgLabel = hasExpiredInFreezer
              ? '⏳ 기한 만료 · ${d <= 0 ? "오늘" : (d == 1 ? "내일" : "D-$d")} 필요'
              : (d <= 0 ? '🔥 오늘 필요' : (d == 1 ? '🔥 내일 필요' : '📅 D-$d 필요'));
          final int tier = (d <= 1 || hasExpiredInFreezer) ? 0 : (d == 2 ? 1 : 3);
          final bool highlight = d <= 2 || hasExpiredInFreezer;
          items.add(RestockPlanItem(
            cube: representativeCube,
            urgency: urgLabel,
            deadline: '${nextUse.month}월 ${nextUse.day}일 식단 (2주 이내 ${primaryWeight}g × ${totalNeedQty}개 필요)',
            color: (d <= 1 || hasExpiredInFreezer)
                ? const Color(0xFFE53935)
                : (d == 2 ? const Color(0xFFEA580C) : const Color(0xFF64748B)),
            priorityTier: tier,
            score: hasExpiredInFreezer ? (d < 0 ? d : 0) : d,
            ownedQty: 0,
            isUnowned: true,
            isUrgentHighlight: highlight,
            isFirstTry: isFirst,
            suggestedQty: totalNeedQty > 0 ? totalNeedQty : null,
          ));
        } else if (hasExpiredInFreezer) {
          items.add(RestockPlanItem(
            cube: representativeCube,
            urgency: '⏳ 기한 만료',
            deadline: '보관기한 만료(D+${-minDaysRemaining}) · 새로 제작 필요',
            color: const Color(0xFFE53935),
            priorityTier: 0,
            score: 0,
            ownedQty: 0,
            isUnowned: true,
            isUrgentHighlight: true,
            isFirstTry: isFirst,
          ));
        } else {
          // 계획 없으면서 큐브가 없는 항목 → 최하단 + 테두리 없음!
          items.add(RestockPlanItem(
            cube: representativeCube,
            urgency: '예정 없음',
            deadline: '재고 0개 · 예정된 식단 없음',
            color: const Color(0xFF94A3B8),
            priorityTier: 4,
            score: 9999,
            ownedQty: 0,
            isUnowned: true,
            isUrgentHighlight: false,
            isFirstTry: isFirst,
          ));
        }
        continue;
      }

      if (addedUpgrade) continue;

      // 3) 보유 중(1개 이상): 예정 식단에서 실제로 부족(< 0)이 발생하는 날 시뮬레이션
      int simulated = totalOwnedQty;
      DateTime? shortageDate;
      for (final l in matchedLogs) {
        final use = usageInLog(l);
        if (use > 0) {
          simulated -= use;
          if (simulated < 0 && shortageDate == null) {
            shortageDate = l.time;
          }
        }
      }
      final lackQty = simulated < 0 ? -simulated : 0;

      // 3-A) 보관기간 임박(D-Day ~ D-2)인 경우: 최우선(Tier 0)으로 상단 배치!
      if (isExpiryUrgent) {
        final expD = minDaysRemaining;
        final expTag = expD < 0 ? '만료(D+${-expD})' : (expD == 0 ? 'D-Day' : 'D-$expD');
        final expLabel = expD < 0 ? '⏳ 기한 만료' : (expD == 0 ? '⏳ 오늘 만료' : '⏳ 기한 D-$expD 임박');
        final shortD = shortageDate != null ? dayDiff(shortageDate) : null;
        final combinedUrg = (shortD != null && shortD <= 1)
            ? '🔥 ${shortD <= 0 ? "오늘" : "내일"} 부족 · $expTag'
            : expLabel;
        final bestScore = (shortD != null && shortD < expD) ? shortD : expD;
        final dl = shortageDate != null
            ? '보관기한 임박($expTag) · ${shortageDate.month}/${shortageDate.day} 부족 예정 (잔여 ${totalOwnedQty}개)'
            : '보관기한 임박($expTag) · 잔여 ${totalOwnedQty}개 (신선 재제작 권장)';
        items.add(RestockPlanItem(
          cube: representativeCube,
          urgency: combinedUrg,
          deadline: dl,
          color: const Color(0xFFE53935),
          priorityTier: 0,
          score: bestScore,
          ownedQty: totalOwnedQty,
          isUnowned: false,
          isUrgentHighlight: true,
          isFirstTry: isFirst,
          suggestedQty: lackQty > 0 ? lackQty : null,
        ));
        continue;
      }

      // 3-B) 예정 식단에서 실제로 부족(< 0) 발생
      if (shortageDate != null) {
        final d = dayDiff(shortageDate);
        final urgLabel = d <= 0 ? '🔥 오늘 부족' : (d == 1 ? '🔥 내일 부족' : '⚡ D-$d 부족');
        final bool isLowStock = totalOwnedQty <= 3;
        // 오늘~내일 부족: Tier 0 / 모레(D-2) 부족: Tier 1 / 잔여 3개 이하: Tier 2 / D-3+ 여유 부족: Tier 3(테두리 X)
        final int tier = d <= 1 ? 0 : (d == 2 ? 1 : (isLowStock ? 2 : 3));
        final bool highlight = d <= 2 || isLowStock;
        items.add(RestockPlanItem(
          cube: representativeCube,
          urgency: urgLabel,
          deadline: '${shortageDate.month}월 ${shortageDate.day}일 부족 (잔여 ${totalOwnedQty}개 · 2주 내 ${lackQty}개 부족)',
          color: d <= 1
              ? const Color(0xFFE53935)
              : (d == 2 ? const Color(0xFFEA580C) : (isLowStock ? const Color(0xFFD97706) : const Color(0xFF64748B))),
          priorityTier: tier,
          score: d,
          ownedQty: totalOwnedQty,
          isUnowned: false,
          isUrgentHighlight: highlight,
          isFirstTry: isFirst,
          suggestedQty: lackQty,
        ));
        continue;
      }

      // 4) 당장 식단상 부족하진 않지만 잔여 3개 이하 → 긴급(테두리 O, Tier 2)
      if (totalOwnedQty <= 3) {
        final nextUse = matchedLogs.isNotEmpty ? matchedLogs.first.time : null;
        final d = nextUse != null ? dayDiff(nextUse) : 500;
        items.add(RestockPlanItem(
          cube: representativeCube,
          urgency: '⚠️ 잔여 ${totalOwnedQty}개',
          deadline: nextUse != null
              ? '${nextUse.month}월 ${nextUse.day}일 식단 예정 (잔여 ${totalOwnedQty}개 · 미리 제작 권장)'
              : '보관함 잔여 ${totalOwnedQty}개 (미리 제작 권장)',
          color: const Color(0xFFF59E0B),
          priorityTier: 2,
          score: d,
          ownedQty: totalOwnedQty,
          isUnowned: false,
          isUrgentHighlight: true,
          isFirstTry: isFirst,
        ));
      }
      // 잔여 4개 이상이고 기한 임박/식단 부족 없는 여유 큐브는 제작 필요 목록에 표시하지 않음!
    }

    // 시급한 순서대로 정렬:
    // Tier 0: 오늘~내일 필요/부족/증량 또는 보관기한 임박(D-2 이내/만료) [테두리 O]
    // Tier 1: 모레(D-2) 필요/부족/증량 [테두리 O]
    // Tier 2: 잔여 3개 이하 [테두리 O]
    // Tier 3: D-3 이상 아직 여유 있는 필요/부족/증량 [테두리 X]
    // Tier 4: 계획 없으면서 큐브가 없는 항목 [테두리 X]
    items.sort((a, b) {
      final tierCmp = a.priorityTier.compareTo(b.priorityTier);
      if (tierCmp != 0) return tierCmp;
      final scoreCmp = a.score.compareTo(b.score);
      if (scoreCmp != 0) return scoreCmp;
      return a.ownedQty.compareTo(b.ownedQty);
    });

    return items;
  }

  @override
  State<RestockPlanTab> createState() => _RestockPlanTabState();
}

class _RestockPlanTabState extends State<RestockPlanTab> {
  RestockFilter _filter = RestockFilter.all;

  void _showRestockDialog(CubeItem c, {int? suggestedQty}) {
    final weightCtrl = TextEditingController(text: '${c.unitWeight}');
    final qtyCtrl = TextEditingController(text: '${suggestedQty != null && suggestedQty > 0 ? suggestedQty : 6}');
    DateTime mDate = DateTime.now();
    int shelfDays = 14;
    String selectedSubOption = c.subOption;
    bool replaceExisting = false;

    final baseName = getCanonicalBaseIngredient(c.name);

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDState) {
          final typedWeight = int.tryParse(weightCtrl.text.trim()) ?? c.unitWeight;
          final isGrain = c.category == FoodCategory.grain ||
              baseName == '쌀' ||
              baseName == '현미' ||
              baseName == '오트밀' ||
              baseName == '보리' ||
              baseName == '찹쌀';
          final existingOwned = widget.cubes.where((item) =>
              getCanonicalBaseIngredient(item.name) == baseName &&
              (isGrain || item.subOption == selectedSubOption) &&
              !item.isPlannedOnly &&
              item.quantity > 0).toList();
          final existingCube = existingOwned.isNotEmpty ? existingOwned.first : null;
          final hasDifferentWeightStock = existingCube != null &&
              existingCube.activeBatches.any((b) => b.unitWeight != typedWeight);

          final existingSummary = existingCube == null
              ? ''
              : existingCube.activeBatches
                  .map((b) => '${b.unitWeight}g×${b.quantity}개(${b.dDayText})')
                  .join(', ');

          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Text('${c.name} 제작 완료 등록', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    c.isPlannedOnly
                        ? '식단 계획을 위해 등록했던 재료입니다. 제작 정보를 입력하면 보관함의 실물 큐브로 등록됩니다.'
                        : '새로 제작한 정보를 입력하면 보관함 재고와 소비기한이 갱신됩니다.',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                  ),
                  const SizedBox(height: 12),
                  if (c.category == FoodCategory.meat) ...[
                    Text('부위 옵션 (선택)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey.shade700)),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: kMeatCutOptions.map((opt) {
                        final isSel = selectedSubOption == opt;
                        return ChoiceChip(
                          label: Text(opt, style: TextStyle(fontSize: 11, fontWeight: isSel ? FontWeight.bold : FontWeight.normal, color: isSel ? Colors.white : Colors.black87)),
                          selected: isSel,
                          selectedColor: appPrimaryColor,
                          backgroundColor: const Color(0xFFF1F5F9),
                          showCheckmark: false,
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 0),
                          onSelected: (val) => setDState(() => selectedSubOption = val ? opt : ''),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 10),
                  ] else if (c.category == FoodCategory.grain) ...[
                    Text('배죽 옵션 (선택)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey.shade700)),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: kGrainPorridgeOptions.map((opt) {
                        final isSel = selectedSubOption == opt;
                        return ChoiceChip(
                          label: Text(opt, style: TextStyle(fontSize: 11, fontWeight: isSel ? FontWeight.bold : FontWeight.normal, color: isSel ? Colors.white : Colors.black87)),
                          selected: isSel,
                          selectedColor: appPrimaryColor,
                          backgroundColor: const Color(0xFFF1F5F9),
                          showCheckmark: false,
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 0),
                          onSelected: (val) => setDState(() => selectedSubOption = val ? opt : ''),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 10),
                  ],
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: weightCtrl,
                          keyboardType: TextInputType.number,
                          onChanged: (_) => setDState(() {}),
                          decoration: const InputDecoration(labelText: '1개 용량 (g)'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: qtyCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: '만든 개수'),
                        ),
                      ),
                    ],
                  ),
                  if (hasDifferentWeightStock) ...[
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFBEB),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFFDE68A), width: 1.5),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '💡 기존 $existingSummary 남아 있어요',
                            style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: Color(0xFF92400E)),
                          ),
                          const SizedBox(height: 3),
                          const Text(
                            '용량이 달라졌네요! 같은 재료 카드 1개 안에 어떻게 보관할까요?',
                            style: TextStyle(fontSize: 10.5, color: Color(0xFF78350F)),
                          ),
                          const SizedBox(height: 8),
                          InkWell(
                            onTap: () => setDState(() => replaceExisting = false),
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: !replaceExisting ? const Color(0xFFECFDF5) : Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: !replaceExisting ? appPrimaryColor : const Color(0xFFE2E8F0),
                                  width: !replaceExisting ? 1.5 : 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    !replaceExisting ? Icons.radio_button_checked : Icons.radio_button_off,
                                    size: 17,
                                    color: !replaceExisting ? appPrimaryColor : const Color(0xFF94A3B8),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '기존 유지 + ${typedWeight}g 함께 보관 (추천)',
                                          style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                                        ),
                                        const Text(
                                          '카드 1개 안에 용량별로 구분 저장 · 먼저 만든 것부터 소진',
                                          style: TextStyle(fontSize: 10, color: Color(0xFF475569)),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          InkWell(
                            onTap: () => setDState(() => replaceExisting = true),
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: replaceExisting ? const Color(0xFFFFF1F2) : Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: replaceExisting ? const Color(0xFFEF4444) : const Color(0xFFE2E8F0),
                                  width: replaceExisting ? 1.5 : 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    replaceExisting ? Icons.radio_button_checked : Icons.radio_button_off,
                                    size: 17,
                                    color: replaceExisting ? const Color(0xFFEF4444) : const Color(0xFF94A3B8),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '기존 재고 비우고 ${typedWeight}g으로 교체',
                                          style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                                        ),
                                        const Text(
                                          '기존 큐브는 소진/폐기 처리하고 새 용량만 보관',
                                          style: TextStyle(fontSize: 10, color: Color(0xFF475569)),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  DropdownButtonFormField<int>(
                    value: shelfDays,
                    decoration: const InputDecoration(labelText: '보관 기한'),
                    items: const [
                      DropdownMenuItem(value: 3, child: Text('3일 (냉장)')),
                      DropdownMenuItem(value: 7, child: Text('7일 (1주일 권장)')),
                      DropdownMenuItem(value: 14, child: Text('14일 (2주)')),
                    ],
                    onChanged: (v) => setDState(() => shelfDays = v!),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('제조일: ${mDate.month}.${mDate.day}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      TextButton.icon(
                        icon: const Icon(Icons.calendar_today, size: 14),
                        label: const Text('날짜 변경'),
                        onPressed: () async {
                          final p = await showDatePicker(context: context, initialDate: mDate, firstDate: DateTime.now().subtract(const Duration(days: 30)), lastDate: DateTime.now());
                          if (p != null) setDState(() => mDate = p);
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('취소')),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: appPrimaryColor, foregroundColor: Colors.white),
                onPressed: () {
                  final w = int.tryParse(weightCtrl.text) ?? c.unitWeight;
                  final q = int.tryParse(qtyCtrl.text) ?? 6;
                  widget.onRestock(c, w, q, mDate, shelfDays, selectedSubOption, hasDifferentWeightStock ? replaceExisting : false);
                  Navigator.pop(ctx);
                },
                child: const Text('보관함에 반영'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showEditPlannedDialog(CubeItem c) {
    final nCtrl = TextEditingController(text: c.name);
    final weightCtrl = TextEditingController(text: '${c.unitWeight}');
    FoodCategory cat = c.category;
    String selectedSubOption = c.subOption;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text('${c.displayName} 수정', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(controller: nCtrl, decoration: const InputDecoration(labelText: '식재료명')),
                const SizedBox(height: 10),
                DropdownButtonFormField<FoodCategory>(
                  value: cat,
                  decoration: const InputDecoration(labelText: '카테고리'),
                  items: FoodCategory.values.map((item) => DropdownMenuItem(value: item, child: Text(item.label))).toList(),
                  onChanged: (v) => setDState(() {
                    cat = v!;
                    selectedSubOption = '';
                  }),
                ),
                if (cat == FoodCategory.grain) ...[
                  const SizedBox(height: 10),
                  Text('배죽 옵션 (선택)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey.shade700)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: kGrainPorridgeOptions.map((opt) {
                      final isSel = selectedSubOption == opt;
                      return ChoiceChip(
                        label: Text(opt, style: TextStyle(fontSize: 11, fontWeight: isSel ? FontWeight.bold : FontWeight.normal, color: isSel ? Colors.white : Colors.black87)),
                        selected: isSel,
                        selectedColor: appPrimaryColor,
                        backgroundColor: const Color(0xFFF1F5F9),
                        showCheckmark: false,
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 0),
                        onSelected: (val) => setDState(() => selectedSubOption = val ? opt : ''),
                      );
                    }).toList(),
                  ),
                ] else if (cat == FoodCategory.meat) ...[
                  const SizedBox(height: 10),
                  Text('부위 옵션 (선택)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey.shade700)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: kMeatCutOptions.map((opt) {
                      final isSel = selectedSubOption == opt;
                      return ChoiceChip(
                        label: Text(opt, style: TextStyle(fontSize: 11, fontWeight: isSel ? FontWeight.bold : FontWeight.normal, color: isSel ? Colors.white : Colors.black87)),
                        selected: isSel,
                        selectedColor: appPrimaryColor,
                        backgroundColor: const Color(0xFFF1F5F9),
                        showCheckmark: false,
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 0),
                        onSelected: (val) => setDState(() => selectedSubOption = val ? opt : ''),
                      );
                    }).toList(),
                  ),
                ],
                const SizedBox(height: 10),
                TextField(controller: weightCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: '1개 용량 (g)')),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('취소')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: appPrimaryColor, foregroundColor: Colors.white),
              onPressed: () {
                final newName = nCtrl.text.trim();
                if (newName.isEmpty) return;
                final newWeight = int.tryParse(weightCtrl.text) ?? c.unitWeight;
                widget.onEditPlannedTopping?.call(c, newName, cat, newWeight, selectedSubOption);
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('✨ $newName 정보가 수정되었습니다.'), backgroundColor: appPrimaryColor),
                );
              },
              child: const Text('수정 저장'),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDeletePlanned(CubeItem c) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('토핑 삭제', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        content: Text(
          '\'${c.displayName}\' 토핑을 삭제하시겠습니까?\n\n제작 필요 목록에서 제거되며, 예정된 식단 계획에서도 이 식재료가 함께 제외됩니다.',
          style: const TextStyle(fontSize: 13, height: 1.4),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('취소')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFEF4444), foregroundColor: Colors.white),
            onPressed: () {
              widget.onDeletePlannedTopping?.call(c);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('🗑️ ${c.displayName} 토핑이 삭제되었습니다.'), backgroundColor: const Color(0xFFEF4444)),
              );
            },
            child: const Text('삭제'),
          ),
        ],
      ),
    );
  }

  void _simulateBatchRestock(List<RestockPlanItem> items) {
    for (var item in items) {
      final qty = (item.suggestedQty != null && item.suggestedQty! > 0) ? item.suggestedQty! : 6;
      widget.onRestock(item.cube, item.cube.unitWeight, qty, DateTime.now(), 14, item.cube.subOption, false, true);
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('🎉 총 ${items.length}가지 큐브가 2주 이내 필요 수량 기준으로 일괄 등록되었습니다!'),
        backgroundColor: appPrimaryColor,
      ),
    );
  }

  Widget _buildFilterButton(String label, RestockFilter filter) {
    final isSel = _filter == filter;
    return InkWell(
      onTap: () => setState(() => _filter = filter),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSel ? appPrimaryColor : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSel ? appPrimaryColor : const Color(0xFFE2E8F0)),
          boxShadow: isSel ? [BoxShadow(color: appPrimaryColor.withOpacity(0.3), blurRadius: 4, offset: const Offset(0, 1))] : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: isSel ? FontWeight.bold : FontWeight.normal,
            color: isSel ? Colors.white : const Color(0xFF475569),
          ),
        ),
      ),
    );
  }

  void _showRestockGuideDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.info_outline_rounded, color: Color(0xFF0F766E), size: 20),
            SizedBox(width: 8),
            Text('제작 필요 정렬 & 표시 기준', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('📅 집계 범위: 2주(14일) 이내 식단 기준', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: Color(0xFF0F172A))),
            SizedBox(height: 3),
            Text('냉동 큐브 소비기한(14일) 내 먹일 수량만 계산하여 낭비를 방지합니다.', style: TextStyle(fontSize: 11.5, color: Color(0xFF475569), height: 1.4)),
            SizedBox(height: 10),
            Text('📌 시급도 정렬 순서', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: Color(0xFF0F172A))),
            SizedBox(height: 3),
            Text(
              '1. 내일 필요·부족 / 보관기한 임박 (최상단)\n'
              '2. 모레(D-2) 필요·부족 임박\n'
              '3. 보유 잔여 3개 이하\n'
              '4. D-3 이후 여유 있는 예정 식단',
              style: TextStyle(fontSize: 11.5, color: Color(0xFF475569), height: 1.5),
            ),
            SizedBox(height: 10),
            Text('🎨 테두리 강조 & 예정 없음 숨김', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: Color(0xFF0F172A))),
            SizedBox(height: 3),
            Text(
              '• 긴급 항목(오늘~D-2 임박, 기한 임박, 잔여 3개 이하)만 테두리가 표시됩니다.\n'
              '• 식단 계획이 없는 재고 0개 재료는 상단 [예정 없음] 탭에서 별도로 확인할 수 있습니다.',
              style: TextStyle(fontSize: 11.5, color: Color(0xFF475569), height: 1.45),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: appPrimaryColor, foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(ctx),
            child: const Text('확인'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = RestockPlanTab.computeItems(
      cubes: widget.cubes,
      mealLogs: widget.mealLogs,
      triedIngredients: widget.triedIngredients,
    );

    final activeItems = items.where((i) => i.priorityTier < 4).toList();
    final unplannedItems = items.where((i) => i.priorityTier == 4).toList();

    final filteredItems = _filter == RestockFilter.unplanned
        ? unplannedItems
        : activeItems.where((i) {
            if (_filter == RestockFilter.owned) return !i.isUnowned;
            if (_filter == RestockFilter.unowned) return i.isUnowned;
            return true;
          }).toList();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Filter pills (예정 없는 0개 큐브는 별도 칩으로 분리 숨김)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildFilterButton('전체', RestockFilter.all),
                const SizedBox(width: 6),
                _buildFilterButton('보유', RestockFilter.owned),
                const SizedBox(width: 6),
                _buildFilterButton('미보유', RestockFilter.unowned),
                const SizedBox(width: 6),
                _buildFilterButton(
                  unplannedItems.isNotEmpty ? '예정 없음 (${unplannedItems.length})' : '예정 없음',
                  RestockFilter.unplanned,
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // Header Box with Total Count + Info Icon & Batch Restock Button
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          _filter == RestockFilter.unplanned
                              ? '식단 예정 없는 미보유 ${filteredItems.length}가지'
                              : '총 ${filteredItems.length}가지 큐브 제작 필요',
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5, color: Color(0xFF0F172A)),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 4),
                      InkWell(
                        onTap: _showRestockGuideDialog,
                        borderRadius: BorderRadius.circular(12),
                        child: const Padding(
                          padding: EdgeInsets.all(2),
                          child: Icon(Icons.info_outline_rounded, size: 16, color: Color(0xFF64748B)),
                        ),
                      ),
                    ],
                  ),
                ),
                if (filteredItems.isNotEmpty && _filter != RestockFilter.unplanned)
                  InkWell(
                    onTap: () => _simulateBatchRestock(filteredItems),
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: const Color(0xFF334155),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text('전체 일괄 등록', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white)),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // List of Restock Items (ui_redesign_preview.html)
          Expanded(
            child: filteredItems.isEmpty
                ? const Center(child: Text('해당하는 큐브가 없습니다! 🎉', style: TextStyle(color: Colors.grey)))
                : ListView.builder(
                    itemCount: filteredItems.length,
                    itemBuilder: (ctx, i) {
                      final item = filteredItems[i];
                      final c = item.cube;
                      final emoji = getFoodEmoji(c.name);

                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: item.isUrgentHighlight && item.priorityTier == 0
                              ? item.color.withOpacity(0.04)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          // 긴급(필요 임박 오늘~D-2, 기한 임박, 잔여 3개 이하)만 테두리 강조 / 여유·계획없음은 테두리 없음!
                          border: item.isUrgentHighlight
                              ? Border.all(
                                  color: item.color.withOpacity(item.priorityTier <= 1 ? 0.65 : 0.50),
                                  width: item.priorityTier == 0 ? 1.6 : 1.3,
                                )
                              : null,
                          boxShadow: const [
                            BoxShadow(color: Color(0x0A000000), blurRadius: 5, offset: Offset(0, 1)),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Row(
                                children: [
                                  Text(emoji, style: const TextStyle(fontSize: 22)),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Wrap(
                                          spacing: 5,
                                          runSpacing: 3,
                                          crossAxisAlignment: WrapCrossAlignment.center,
                                          children: [
                                            Text(
                                              c.displayName,
                                              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: Color(0xFF0F172A)),
                                            ),
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                                              decoration: BoxDecoration(
                                                color: item.isFirstTry ? appPrimaryColor : const Color(0xFFF1F5F9),
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              child: Text(
                                                item.isFirstTry ? '첫 시도' : '기존 식재료',
                                                style: TextStyle(
                                                  fontSize: 9,
                                                  fontWeight: FontWeight.bold,
                                                  color: item.isFirstTry ? Colors.white : const Color(0xFF64748B),
                                                ),
                                              ),
                                            ),
                                            if (item.urgency != null && item.urgency!.isNotEmpty)
                                              Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                                                decoration: BoxDecoration(
                                                  color: item.color.withOpacity(0.12),
                                                  borderRadius: BorderRadius.circular(8),
                                                  border: Border.all(color: item.color.withOpacity(0.35)),
                                                ),
                                                child: Text(
                                                  item.urgency!,
                                                  style: TextStyle(
                                                    fontSize: 9,
                                                    fontWeight: FontWeight.w800,
                                                    color: item.color,
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          item.deadline,
                                          style: TextStyle(
                                            fontSize: 10.5,
                                            fontWeight: item.isUrgentHighlight ? FontWeight.bold : FontWeight.w500,
                                            color: item.isUrgentHighlight
                                                ? (item.priorityTier == 0 ? item.color : const Color(0xFF334155))
                                                : const Color(0xFF64748B),
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 6),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                InkWell(
                                  onTap: () => _showRestockDialog(c, suggestedQty: item.suggestedQty),
                                  borderRadius: BorderRadius.circular(12),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: item.isUrgentHighlight ? appPrimaryColor : const Color(0xFFF1F5F9),
                                      borderRadius: BorderRadius.circular(12),
                                      border: item.isUrgentHighlight ? null : Border.all(color: const Color(0xFFE2E8F0)),
                                      boxShadow: item.isUrgentHighlight
                                          ? [BoxShadow(color: appPrimaryColor.withOpacity(0.3), blurRadius: 4, offset: const Offset(0, 1))]
                                          : null,
                                    ),
                                    child: Text(
                                      '제작 완료',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: item.isUrgentHighlight ? Colors.white : const Color(0xFF334155),
                                      ),
                                    ),
                                  ),
                                ),
                                PopupMenuButton<String>(
                                  icon: const Icon(Icons.more_vert, size: 20, color: Color(0xFF94A3B8)),
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  onSelected: (val) {
                                    if (val == 'edit') {
                                      _showEditPlannedDialog(c);
                                    } else if (val == 'delete') {
                                      _confirmDeletePlanned(c);
                                    }
                                  },
                                  itemBuilder: (ctx) => [
                                    const PopupMenuItem(
                                      value: 'edit',
                                      child: Row(
                                        children: [
                                          Icon(Icons.edit_outlined, size: 16, color: Color(0xFF0F172A)),
                                          SizedBox(width: 8),
                                          Text('토핑 수정', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                                        ],
                                      ),
                                    ),
                                    const PopupMenuItem(
                                      value: 'delete',
                                      child: Row(
                                        children: [
                                          Icon(Icons.delete_outline, size: 16, color: Color(0xFFEF4444)),
                                          SizedBox(width: 8),
                                          Text('토핑 삭제', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFFEF4444))),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class RestockPlanItem {
  final CubeItem cube;
  final String? urgency;
  final String deadline;
  final Color color;
  final int priorityTier;
  final int score;
  final int ownedQty;
  final bool isUnowned;
  final bool isUrgentHighlight;
  final bool isFirstTry;
  final int? suggestedQty;

  RestockPlanItem({
    required this.cube,
    this.urgency,
    required this.deadline,
    required this.color,
    required this.priorityTier,
    required this.score,
    required this.ownedQty,
    required this.isUnowned,
    required this.isUrgentHighlight,
    required this.isFirstTry,
    this.suggestedQty,
  });
}
