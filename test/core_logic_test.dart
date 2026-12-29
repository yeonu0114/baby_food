import 'package:flutter_test/flutter_test.dart';
import 'package:baby_food/main.dart';

void main() {
  group('식재료 표준화 및 곡류 분리 검증', () {
    test('현미, 오트밀, 쌀, 완두콩이 서로 섞이지 않고 잔여 괄호와 빈 식재료가 정제된다', () {
      expect(getCanonicalBaseIngredient('현미)'), '현미');
      expect(getCanonicalBaseIngredient('현미(7배죽)'), '현미');
      expect(getCanonicalBaseIngredient('현미미음 30g (1개)'), '현미');
      expect(getCanonicalBaseIngredient('오트밀미음 40g (1개)'), '오트밀');
      expect(getCanonicalBaseIngredient('오트밀(7배죽)'), '오트밀');
      expect(getCanonicalBaseIngredient('쌀미음 50g (1개)'), '쌀');
      expect(getCanonicalBaseIngredient('쌀죽(10배죽) 50g (1개)'), '쌀');
      expect(getCanonicalBaseIngredient('완두콩 10g (1개)'), '완두콩');
      expect(getCanonicalBaseIngredient('대두 10g (1개)'), '완두콩');
      expect(getCanonicalBaseIngredient(' 10g (1개)'), '');
      expect(getCanonicalBaseIngredient('10g'), '');
    });
  });

  group('단일 카드 다중 용량(CubeBatch) 및 선입선출 검증', () {
    test('용량이 다를 때만 묶음 구분하고 기존 용량 소진 시 자동으로 단일 카드 전환된다', () {
      final now = DateTime.now();
      final cube = CubeItem(
        id: 'beef_1',
        name: '소고기',
        category: FoodCategory.meat,
        unitWeight: 10,
        quantity: 2,
        madeDate: now.subtract(const Duration(days: 10)),
        expireDate: now.add(const Duration(days: 3)),
      );

      // 다른 용량(15g) 추가 -> 2종 용량 구분 보관
      cube.addOrMergeBatch(15, 6, now, now.add(const Duration(days: 14)));
      expect(cube.hasMultipleWeights, isTrue);
      expect(cube.quantity, 8);
      expect(cube.totalGrams, 2 * 10 + 6 * 15);
      expect(cube.quantityForWeight(10), 2);
      expect(cube.quantityForWeight(15), 6);

      // 같은 용량(15g) 추가 -> 별도 묶음 생성 없이 15g 묶음에 합산
      cube.addOrMergeBatch(15, 2, now, now.add(const Duration(days: 14)));
      expect(cube.activeBatches.length, 2);
      expect(cube.quantityForWeight(15), 8);

      // 선입선출(FIFO) 차감 2회 -> 10g 소진 후 15g 단일 카드로 자동 전환
      cube.adjustQuantity(-1);
      expect(cube.quantityForWeight(10), 1);
      cube.adjustQuantity(-1);
      expect(cube.quantityForWeight(10), 0);
      expect(cube.hasMultipleWeights, isFalse);
      expect(cube.unitWeight, 15);
      expect(cube.quantity, 8);
    });
  });

  group('제작 필요 2주(14일) 집계 및 시급도 정렬·테두리 기준 검증', () {
    test('2주 이후 식단은 집계하지 않고, 시급한 순서대로 정렬하며 긴급 항목만 테두리 강조된다', () {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);

      final cubes = [
        // 1) 여유 큐브(보유 6개, 2주 내 4개만 사용 + 3주차에 4개 더 사용 -> 2주 기준 여유이므로 미노출)
        CubeItem(
          id: 'c_carrot',
          name: '당근',
          category: FoodCategory.vegetable,
          unitWeight: 15,
          quantity: 6,
          madeDate: now,
          expireDate: today.add(const Duration(days: 12)),
        ),
        // 2) 내일 필요한데 미보유 (Tier 0, 테두리 O)
        CubeItem(
          id: 'c_onion',
          name: '양파',
          category: FoodCategory.vegetable,
          unitWeight: 15,
          quantity: 0,
          madeDate: now,
          expireDate: today.add(const Duration(days: 14)),
        ),
        // 3) 보관기간 D-1 임박 (Tier 0, 테두리 O)
        CubeItem(
          id: 'c_broccoli',
          name: '브로콜리',
          category: FoodCategory.vegetable,
          unitWeight: 15,
          quantity: 5,
          madeDate: now.subtract(const Duration(days: 12)),
          expireDate: today.add(const Duration(days: 1)),
        ),
        // 4) 잔여 2개 (Tier 2, 테두리 O)
        CubeItem(
          id: 'c_beef',
          name: '소고기',
          category: FoodCategory.meat,
          unitWeight: 15,
          quantity: 2,
          madeDate: now,
          expireDate: today.add(const Duration(days: 10)),
        ),
        // 5) 5일 뒤 필요 미보유 (Tier 3, 여유 있음 -> 테두리 X)
        CubeItem(
          id: 'c_pumpkin',
          name: '단호박',
          category: FoodCategory.vegetable,
          unitWeight: 15,
          quantity: 0,
          madeDate: now,
          expireDate: today.add(const Duration(days: 14)),
        ),
        // 6) 계획 없는 0개 (Tier 4, 예정 없음 별도 칩 -> 테두리 X)
        CubeItem(
          id: 'c_apple',
          name: '사과',
          category: FoodCategory.fruit,
          unitWeight: 15,
          quantity: 0,
          madeDate: now,
          expireDate: today.add(const Duration(days: 14)),
        ),
      ];

      final mealLogs = [
        // 당근: 2주 내 4개 + 16일 뒤 4개 (2주 내 4개 <= 보유 6개 -> 제작 필요 제외!)
        for (int d in [1, 3, 5, 7, 16, 17, 18, 19])
          MealLog(
            id: 'm_carrot_$d',
            mealType: MealType.first,
            time: today.add(Duration(days: d, hours: 10)),
            ingredients: ['당근 15g (1개)'],
            cubeUsage: {'c_carrot': 1},
            totalGrams: 15,
            reaction: '',
            isPlanned: true,
          ),
        // 양파: 내일 필요 (2주 내 2개 + 20일 뒤 3개 -> suggestedQty는 2개여야 함!)
        for (int d in [1, 4, 20, 21, 22])
          MealLog(
            id: 'm_onion_$d',
            mealType: MealType.second,
            time: today.add(Duration(days: d, hours: 16)),
            ingredients: ['양파 15g (1개)'],
            cubeUsage: {'c_onion': 1},
            totalGrams: 15,
            reaction: '',
            isPlanned: true,
          ),
        // 단호박: 5일 뒤 필요
        MealLog(
          id: 'm_pumpkin',
          mealType: MealType.first,
          time: today.add(const Duration(days: 5, hours: 10)),
          ingredients: ['단호박 15g (1개)'],
          cubeUsage: {'c_pumpkin': 1},
          totalGrams: 15,
          reaction: '',
          isPlanned: true,
        ),
      ];

      final items = RestockPlanTab.computeItems(
        cubes: cubes,
        mealLogs: mealLogs,
        triedIngredients: [],
      );

      // 당근은 2주 내 여유 있으므로 목록에 없어야 함
      expect(items.any((i) => i.cube.name == '당근'), isFalse);

      // 양파는 2주 내 2개만 필요로 집계 (20일 이후 3개 제외!)
      final onionItem = items.firstWhere((i) => i.cube.name == '양파');
      expect(onionItem.suggestedQty, 2);
      expect(onionItem.priorityTier, 0);
      expect(onionItem.isUrgentHighlight, isTrue);

      // 브로콜리(기한 D-1)는 Tier 0 + 테두리 O
      final broccoliItem = items.firstWhere((i) => i.cube.name == '브로콜리');
      expect(broccoliItem.priorityTier, 0);
      expect(broccoliItem.isUrgentHighlight, isTrue);

      // 소고기(잔여 2개)는 Tier 2 + 테두리 O
      final beefItem = items.firstWhere((i) => i.cube.name == '소고기');
      expect(beefItem.priorityTier, 2);
      expect(beefItem.isUrgentHighlight, isTrue);

      // 단호박(D-5 여유)은 Tier 3 + 테두리 X
      final pumpkinItem = items.firstWhere((i) => i.cube.name == '단호박');
      expect(pumpkinItem.priorityTier, 3);
      expect(pumpkinItem.isUrgentHighlight, isFalse);

      // 사과(계획 없음 0개)는 Tier 4 + 테두리 X
      final appleItem = items.firstWhere((i) => i.cube.name == '사과');
      expect(appleItem.priorityTier, 4);
      expect(appleItem.isUrgentHighlight, isFalse);

      // 정렬 순서 확인: Tier 0 -> Tier 2 -> Tier 3 -> Tier 4
      final order = items.map((i) => i.cube.name).toList();
      expect(order.indexOf('양파') < order.indexOf('소고기'), isTrue);
      expect(order.indexOf('브로콜리') < order.indexOf('소고기'), isTrue);
      expect(order.indexOf('소고기') < order.indexOf('단호박'), isTrue);
      expect(order.indexOf('단호박') < order.indexOf('사과'), isTrue);
    });
  });

  group('이유식 단계별 볼 채우기 권장량 검증', () {
    test('단계 및 간식별 권장량이 정확히 반환된다', () {
      expect(getRecommendedBowlGrams('초기 1단계', MealType.first).rangeLabel, '50~80g');
      expect(getRecommendedBowlGrams('초기 2단계', MealType.first).rangeLabel, '70~100g');
      expect(getRecommendedBowlGrams('중기', MealType.first).rangeLabel, '100~120g');
      expect(getRecommendedBowlGrams('후기', MealType.first).rangeLabel, '130~150g');
      expect(getRecommendedBowlGrams('완료기', MealType.first).rangeLabel, '150~180g');
      expect(getRecommendedBowlGrams('중기', MealType.snack).rangeLabel, '30~50g');
    });
  });
}
