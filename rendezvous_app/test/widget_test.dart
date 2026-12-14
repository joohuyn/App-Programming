import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rendezvous_app/main.dart';

void main() {
  testWidgets('iPhone 16 Pro 목업 프레임 및 정렬별 1위 역동적 재정렬 · 3단계 전체 흐름 테스트', (
    WidgetTester tester,
  ) async {
    String? copiedText;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        final args = call.arguments as Map<dynamic, dynamic>;
        copiedText = args['text'] as String?;
      }
      return null;
    });

    await tester.pumpWidget(const RendezvousApp());

    // 1단계: iOS 상태바('2:10', '5G') 및 출발지 입력 화면 확인
    expect(find.text('2:10'), findsOneWidget);
    expect(find.text('5G'), findsOneWidget);
    expect(find.text('어디서 모일까?'), findsOneWidget);
    expect(find.text('기흥 신갈오거리'), findsOneWidget);
    expect(find.text('송파 잠실역'), findsOneWidget);
    expect(find.text('성남 모란역'), findsOneWidget);
    expect(find.text('최적의 랑데부 분석하기'), findsOneWidget);

    // 스마트폰 프레임 고정 크기(412x860) 및 티타늄 곡률(52px) 확인
    final frameFinder = find.byWidgetPredicate(
      (widget) =>
          widget is Container &&
          widget.constraints?.maxWidth == 412 &&
          widget.constraints?.maxHeight == 860 &&
          widget.decoration is BoxDecoration &&
          (widget.decoration as BoxDecoration).borderRadius ==
              BorderRadius.circular(52),
    );
    expect(frameFinder, findsOneWidget);

    // 2단계: 분석 결과 화면으로 이동
    await tester.tap(find.text('최적의 랑데부 분석하기'));
    await tester.pumpAndSettle();

    expect(find.text('최적의 랑데부 분석 결과'), findsOneWidget);
    expect(find.text('AI 추천'), findsOneWidget);
    expect(find.text('모란역 집결 · 카셰어링'), findsOneWidget);
    expect(find.text('각자 대중교통 이동(KTX·시외버스)'), findsOneWidget);
    expect(find.text('송파 잠실역 합류 · 카셰어링'), findsOneWidget);
    expect(find.text('96,000원'), findsOneWidget);
    expect(find.text('1인 32,000원'), findsOneWidget);
    expect(find.text('2시간 55분'), findsOneWidget);
    expect(find.text('최대 48분'), findsOneWidget);
    expect(find.text('최대 18분'), findsOneWidget);

    // 2-1) 기본 '통합 비용순': 모란역 카드가 대중교통 카드보다 위에 위치
    expect(
      tester.getTopLeft(find.text('모란역 집결 · 카셰어링')).dy,
      lessThan(tester.getTopLeft(find.text('각자 대중교통 이동(KTX·시외버스)')).dy),
    );
    expect(find.text('선택됨'), findsOneWidget);

    // 2-2) '결제금액순' 클릭: 전원 대중교통(96,000원)이 1위로 올라오고 선택됨 표시 이동
    await tester.tap(find.text('결제금액순'));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.text('각자 대중교통 이동(KTX·시외버스)')).dy,
      lessThan(tester.getTopLeft(find.text('모란역 집결 · 카셰어링')).dy),
    );
    expect(
      tester.getTopLeft(find.text('선택됨')).dy,
      lessThan(tester.getTopLeft(find.text('모란역 집결 · 카셰어링')).dy),
    );

    // 2-3) '편차 최소순' 클릭: 송파 잠실역 합류(최대 18분)가 1위로 올라오고 선택됨 표시 이동
    await tester.tap(find.text('편차 최소순'));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.text('송파 잠실역 합류 · 카셰어링')).dy,
      lessThan(tester.getTopLeft(find.text('모란역 집결 · 카셰어링')).dy),
    );
    expect(
      tester.getTopLeft(find.text('선택됨')).dy,
      lessThan(tester.getTopLeft(find.text('모란역 집결 · 카셰어링')).dy),
    );

    // 2-4) 다시 '통합 비용순' 클릭: 모란역 집결 · 카셰어링이 1위(AI 추천 + 선택됨)로 복귀
    await tester.tap(find.text('통합 비용순'));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.text('모란역 집결 · 카셰어링')).dy,
      lessThan(tester.getTopLeft(find.text('각자 대중교통 이동(KTX·시외버스)')).dy),
    );

    // 카드 내 상세 버튼 탭하여 멤버별 이동 시간 막대 펼치기
    await tester.tap(find.text('상세').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('수인분당선 환승'), findsOneWidget);

    // 3단계: 일정 확정 및 공유 화면으로 이동
    await tester.tap(find.text('선택한 시나리오로 일정 확정하기'));
    await tester.pumpAndSettle();

    expect(find.text('일정 확정 및 공유'), findsOneWidget);
    expect(find.text('성남 모란역'), findsWidgets);
    expect(find.text('강릉역'), findsOneWidget);
    expect(find.text('성남 모란역 집결 + 카셰어링'), findsOneWidget);
    expect(find.text('08:50 성남 모란역 2번 출구'), findsOneWidget);
    expect(find.text('1인당 최종 예상 정산 금액'), findsOneWidget);
    expect(find.text('35,000원'), findsOneWidget);
    expect(find.text('출발지별 집결 가이드'), findsOneWidget);
    expect(find.text('08:23 출발'), findsOneWidget);
    expect(find.text('08:32 출발'), findsOneWidget);

    // 클립보드 복사 버튼 및 iOS 스타일 알림 배너 확인
    await tester.tap(find.text('일행에게 일정 요약 복사하기'));
    await tester.pumpAndSettle();
    expect(find.text('일행 공유용 일정 요약이 클립보드에 복사되었습니다!'), findsOneWidget);
    expect(copiedText, contains('성남 모란역'));
    expect(copiedText, contains('35,000원'));

    // 처음으로 돌아가기 버튼 확인
    await tester.tap(find.text('처음으로 돌아가기'));
    await tester.pumpAndSettle();
    expect(find.text('어디서 모일까?'), findsOneWidget);
  });

  testWidgets('출발지 추가 및 삭제 유효성 검사 테스트', (WidgetTester tester) async {
    await tester.pumpWidget(const RendezvousApp());

    final closeButtons = find.byIcon(Icons.close_rounded);
    expect(closeButtons, findsNWidgets(3));

    await tester.tap(closeButtons.first);
    await tester.pump();
    expect(find.byIcon(Icons.close_rounded), findsNWidgets(2));

    await tester.tap(find.byIcon(Icons.close_rounded).first);
    await tester.pump();
    expect(find.text('비교 분석을 위해 최소 2명의 출발지가 필요합니다.'), findsOneWidget);
  });
}
