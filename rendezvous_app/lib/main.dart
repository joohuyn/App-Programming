import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const RendezvousApp());
}

class RendezvousApp extends StatelessWidget {
  const RendezvousApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '다출발지 랑데부 & 모빌리티 최적화',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF1E40AF),
        scaffoldBackgroundColor: const Color(0xFFF6F7FB),
        fontFamily: 'Pretendard',
      ),
      builder: (context, child) {
        return IPhoneMockupFrame(child: child ?? const SizedBox.shrink());
      },
      home: const DepartureInputScreen(),
    );
  }
}

class IPhoneMockupFrame extends StatelessWidget {
  final Widget child;
  const IPhoneMockupFrame({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF12151C),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
          child: Container(
            width: 412,
            height: 856,
            decoration: BoxDecoration(
              color: const Color(0xFF1E222B),
              borderRadius: BorderRadius.circular(54),
              border: Border.all(color: const Color(0xFF3A404D), width: 3),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.55),
                  blurRadius: 36,
                  offset: const Offset(0, 18),
                ),
              ],
            ),
            padding: const EdgeInsets.all(10),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(44),
              child: Container(
                color: const Color(0xFFF6F7FB),
                child: Column(
                  children: [
                    // iOS Status Bar & Dynamic Island
                    Container(
                      height: 44,
                      color: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            '2:10',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF111827),
                              decoration: TextDecoration.none,
                            ),
                          ),
                          Container(
                            width: 112,
                            height: 28,
                            decoration: BoxDecoration(
                              color: Colors.black,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 10),
                            child: Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                color: const Color(0xFF1E293B),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: const Color(0xFF334155),
                                  width: 1.5,
                                ),
                              ),
                            ),
                          ),
                          const Row(
                            children: [
                              Text(
                                '5G',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF111827),
                                  decoration: TextDecoration.none,
                                ),
                              ),
                              SizedBox(width: 4),
                              Icon(Icons.wifi, size: 15, color: Color(0xFF111827)),
                              SizedBox(width: 4),
                              Icon(Icons.battery_full, size: 17, color: Color(0xFF111827)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    // App Content
                    Expanded(child: child),
                    // iOS Home Indicator
                    Container(
                      height: 20,
                      color: Colors.white,
                      alignment: Alignment.center,
                      child: Container(
                        width: 132,
                        height: 5,
                        decoration: BoxDecoration(
                          color: const Color(0xFF111827).withValues(alpha: 0.8),
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class DepartureInputScreen extends StatefulWidget {
  const DepartureInputScreen({super.key});

  @override
  State<DepartureInputScreen> createState() => _DepartureInputScreenState();
}

class _DepartureInputScreenState extends State<DepartureInputScreen> {
  final List<String> _departures = ['용인 기흥역', '성남 모란역'];
  final TextEditingController _departureController = TextEditingController();
  final TextEditingController _destinationController = TextEditingController();

  double _hourlyVot = 15000;
  int _varianceWeightPerMin = 300;

  final List<String> _quickDepartures = [
    '용인 기흥역',
    '송파 잠실역',
    '성남 모란역',
    '분당 서현역',
  ];

  final List<String> _quickDestinations = [
    '강릉역',
    '속초시외버스터미널',
    '춘천역',
  ];

  void _addDeparture(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return;
    if (_departures.contains(trimmed)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('이미 추가된 출발지입니다: $trimmed')),
      );
      return;
    }
    setState(() {
      _departures.add(trimmed);
      _departureController.clear();
    });
  }

  void _removeDeparture(int index) {
    setState(() {
      _departures.removeAt(index);
    });
  }

  void _runAnalysis() {
    if (_departures.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('최소 2명 이상의 출발지를 입력해 주세요.')),
      );
      return;
    }
    if (_destinationController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('최종 목적지를 입력해 주세요.')),
      );
      return;
    }

    Navigator.of(context).push(
      CupertinoPageRoute(
        builder: (_) => AnalysisResultScreen(
          departures: List<String>.from(_departures),
          destination: _destinationController.text.trim(),
          initialHourlyVot: _hourlyVot,
          varianceWeightPerMin: _varianceWeightPerMin,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _departureController.dispose();
    _destinationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          '어디서 모일까?',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: Color(0xFF111827),
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              children: [
                // 상단 핵심 안내 배너
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF1D4ED8), Color(0xFF2563EB)],
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.hub_rounded, color: Colors.white, size: 22),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '단순 요금이 아닌 이동 시간 편차와 시간가치를 반영해 최적의 합류 거점을 찾습니다.',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12.5,
                            height: 1.35,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // 출발지 목록 카드
                _SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            '출발지 목록',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF111827),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEFF6FF),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '총 ${_departures.length}명',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF1D4ED8),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ...List.generate(_departures.length, (idx) {
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 9,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF9FAFB),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: const Color(0xFFE5E7EB)),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 11,
                                backgroundColor: const Color(0xFF334155),
                                child: Text(
                                  '${idx + 1}',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  _departures[idx],
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF111827),
                                  ),
                                ),
                              ),
                              InkWell(
                                onTap: () => _removeDeparture(idx),
                                child: const Icon(
                                  Icons.close_rounded,
                                  size: 18,
                                  color: Color(0xFF9CA3AF),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _departureController,
                              onSubmitted: _addDeparture,
                              style: const TextStyle(fontSize: 13.5),
                              decoration: InputDecoration(
                                hintText: '출발지 입력 (예: 송파 잠실역)',
                                hintStyle: const TextStyle(
                                  color: Color(0xFF9CA3AF),
                                  fontSize: 13,
                                ),
                                isDense: true,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 11,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: const BorderSide(
                                    color: Color(0xFFD1D5DB),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          FilledButton(
                            onPressed: () =>
                                _addDeparture(_departureController.text),
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFF334155),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 11,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: const Text(
                              '추가',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: _quickDepartures.map((place) {
                          final selected = _departures.contains(place);
                          return InkWell(
                            onTap: () => _addDeparture(place),
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: selected
                                    ? const Color(0xFFF3F4F6)
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: const Color(0xFFD1D5DB),
                                ),
                              ),
                              child: Text(
                                selected ? '✓ $place' : '+ $place',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: selected
                                      ? const Color(0xFF6B7280)
                                      : const Color(0xFF374151),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // 최종 목적지 카드
                _SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '최종 목적지',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF111827),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _destinationController,
                        onChanged: (_) => setState(() {}),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                        decoration: InputDecoration(
                          prefixIcon: const Icon(
                            Icons.flag_rounded,
                            size: 18,
                            color: Color(0xFF334155),
                          ),
                          hintText: '목적지 입력 (예: 강릉역)',
                          hintStyle: const TextStyle(
                            color: Color(0xFF9CA3AF),
                            fontWeight: FontWeight.w400,
                            fontSize: 13.5,
                          ),
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 11,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(
                              color: Color(0xFFD1D5DB),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        children: _quickDestinations.map((dest) {
                          final isSelected =
                              _destinationController.text.trim() == dest;
                          return InkWell(
                            onTap: () {
                              setState(() {
                                _destinationController.text = dest;
                              });
                            },
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? const Color(0xFFE0E7FF)
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: isSelected
                                      ? const Color(0xFF4F46E5)
                                      : const Color(0xFFD1D5DB),
                                ),
                              ),
                              child: Text(
                                isSelected ? '✓ $dest' : dest,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: isSelected
                                      ? const Color(0xFF3730A3)
                                      : const Color(0xFF374151),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // 시간가치 및 편차 민감도 설정 카드
                _SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            '시간가치',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF111827),
                            ),
                          ),
                          Text(
                            '시간당 ${_formatWon(_hourlyVot.round())}원 (분당 ${_formatWon((_hourlyVot / 60).round())}원)',
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1D4ED8),
                            ),
                          ),
                        ],
                      ),
                      Slider(
                        value: _hourlyVot,
                        min: 5000,
                        max: 30000,
                        divisions: 25,
                        activeColor: const Color(0xFF334155),
                        onChanged: (v) => setState(() => _hourlyVot = v),
                      ),
                      const Text(
                        '이동 시간 편차 민감도',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF374151),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _buildSensitivityChip('낮음 (150원)', 150),
                          const SizedBox(width: 6),
                          _buildSensitivityChip('보통 (300원)', 300),
                          const SizedBox(width: 6),
                          _buildSensitivityChip('높음 (500원)', 500),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // 하단 실행 버튼
          Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Color(0xFFE5E7EB))),
            ),
            child: SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton.icon(
                onPressed: _runAnalysis,
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF1D4ED8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.auto_awesome, size: 18),
                label: const Text(
                  '최적의 랑데부 분석하기',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSensitivityChip(String label, int weight) {
    final selected = _varianceWeightPerMin == weight;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _varianceWeightPerMin = weight),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFFE0E7FF) : Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: selected
                  ? const Color(0xFF4F46E5)
                  : const Color(0xFFD1D5DB),
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            selected ? '✓ $label' : label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: selected
                  ? const Color(0xFF3730A3)
                  : const Color(0xFF374151),
            ),
          ),
        ),
      ),
    );
  }
}

enum SortOption { integratedCost, directFare, minVariance }

class MobilityScenario {
  final String id;
  final String groupLabel;
  final String title;
  final String hubName;
  final String meetGuide;
  final int directFareTotal;
  final int avgMinutes;
  final int totalGroupMinutes;
  final int maxVarianceMinutes;
  final String minMaxRange;
  final int transferPenalty;
  final bool isAiRecommended;
  final List<MemberLegDetail> memberDetails;

  const MobilityScenario({
    required this.id,
    required this.groupLabel,
    required this.title,
    required this.hubName,
    required this.meetGuide,
    required this.directFareTotal,
    required this.avgMinutes,
    required this.totalGroupMinutes,
    required this.maxVarianceMinutes,
    required this.minMaxRange,
    required this.transferPenalty,
    required this.isAiRecommended,
    required this.memberDetails,
  });

  int timeCost(double hourlyVot) =>
      ((totalGroupMinutes / 60.0) * hourlyVot).round();

  int varianceCost(int varianceWeight) => maxVarianceMinutes * varianceWeight;

  int integratedCost(double hourlyVot, int varianceWeight) =>
      directFareTotal +
      timeCost(hourlyVot) +
      varianceCost(varianceWeight) +
      transferPenalty;
}

class MemberLegDetail {
  final String departure;
  final String departTime;
  final int preMeetMinutes;
  final String routeSummary;
  final int personalShare;

  const MemberLegDetail({
    required this.departure,
    required this.departTime,
    required this.preMeetMinutes,
    required this.routeSummary,
    required this.personalShare,
  });
}

class AnalysisResultScreen extends StatefulWidget {
  final List<String> departures;
  final String destination;
  final double initialHourlyVot;
  final int varianceWeightPerMin;

  const AnalysisResultScreen({
    super.key,
    required this.departures,
    required this.destination,
    required this.initialHourlyVot,
    required this.varianceWeightPerMin,
  });

  @override
  State<AnalysisResultScreen> createState() => _AnalysisResultScreenState();
}

class _AnalysisResultScreenState extends State<AnalysisResultScreen> {
  late double _hourlyVot;
  SortOption _sortOption = SortOption.integratedCost;
  String _selectedScenarioId = 'moran_carshare';
  final Set<String> _expandedIds = {};

  @override
  void initState() {
    super.initState();
    _hourlyVot = widget.initialHourlyVot;
  }

  List<MobilityScenario> _buildScenarios() {
    final p1 = widget.departures.isNotEmpty ? widget.departures[0] : '용인 기흥역';
    final p2 = widget.departures.length > 1 ? widget.departures[1] : '성남 모란역';
    final p3 = widget.departures.length > 2 ? widget.departures[2] : '송파 잠실역';

    final list = [
      MobilityScenario(
        id: 'moran_carshare',
        groupLabel: '대조군 2 · 모란역 집결 + 카셰어링',
        title: '모란역 집결 · 카셰어링',
        hubName: '성남 모란역',
        meetGuide: '08:50 성남 모란역 2번 출구',
        directFareTotal: 105000,
        avgMinutes: 135,
        totalGroupMinutes: 405,
        maxVarianceMinutes: 27,
        minMaxRange: '120~147분',
        transferPenalty: 0,
        isAiRecommended: true,
        memberDetails: [
          MemberLegDetail(
            departure: p1,
            departTime: '08:23 출발',
            preMeetMinutes: 27,
            routeSummary: '수인분당선 직통 → 성남 모란역',
            personalShare: 35833,
          ),
          MemberLegDetail(
            departure: p3,
            departTime: '08:32 출발',
            preMeetMinutes: 18,
            routeSummary: '지하철 8호선 직통 → 성남 모란역',
            personalShare: 35333,
          ),
          MemberLegDetail(
            departure: p2,
            departTime: '08:45 대기',
            preMeetMinutes: 0,
            routeSummary: '거점 합류 대기 (사전 이동 없음)',
            personalShare: 33834,
          ),
        ],
      ),
      MobilityScenario(
        id: 'all_transit',
        groupLabel: '대조군 1 · 전원 대중교통',
        title: '각자 대중교통 이동(KTX·시외버스)',
        hubName: '현지 목적지 개별 합류',
        meetGuide: '11:30 ${widget.destination} 광장 개별 집결',
        directFareTotal: 96000,
        avgMinutes: 175,
        totalGroupMinutes: 525,
        maxVarianceMinutes: 48,
        minMaxRange: '154~202분',
        transferPenalty: 12000,
        isAiRecommended: false,
        memberDetails: [
          MemberLegDetail(
            departure: p1,
            departTime: '08:00 출발',
            preMeetMinutes: 55,
            routeSummary: '분당선·경강선 환승 → KTX 탑승',
            personalShare: 33500,
          ),
          MemberLegDetail(
            departure: p3,
            departTime: '08:35 출발',
            preMeetMinutes: 22,
            routeSummary: '2호선 강변역/상봉역 환승 → KTX',
            personalShare: 31000,
          ),
          MemberLegDetail(
            departure: p2,
            departTime: '08:15 출발',
            preMeetMinutes: 40,
            routeSummary: '수인분당선·경강선 환승 → KTX 탑승',
            personalShare: 31500,
          ),
        ],
      ),
      MobilityScenario(
        id: 'jamsil_carshare',
        groupLabel: '대조군 3 · 편차 균형 거점 합류',
        title: '송파 잠실역 합류 · 카셰어링',
        hubName: '송파 잠실역',
        meetGuide: '08:50 송파 잠실역 4번 출구',
        directFareTotal: 118500,
        avgMinutes: 156,
        totalGroupMinutes: 468,
        maxVarianceMinutes: 18,
        minMaxRange: '147~165분',
        transferPenalty: 3000,
        isAiRecommended: false,
        memberDetails: [
          MemberLegDetail(
            departure: p1,
            departTime: '08:10 출발',
            preMeetMinutes: 40,
            routeSummary: '광역버스 직행 → 잠실역 환승센터',
            personalShare: 40500,
          ),
          MemberLegDetail(
            departure: p2,
            departTime: '08:28 출발',
            preMeetMinutes: 22,
            routeSummary: '8호선 직통 → 잠실역 합류',
            personalShare: 39500,
          ),
          MemberLegDetail(
            departure: p3,
            departTime: '08:45 대기',
            preMeetMinutes: 0,
            routeSummary: '거점 합류 대기 (사전 이동 없음)',
            personalShare: 38500,
          ),
        ],
      ),
    ];

    list.sort((a, b) {
      switch (_sortOption) {
        case SortOption.integratedCost:
          return a
              .integratedCost(_hourlyVot, widget.varianceWeightPerMin)
              .compareTo(
                  b.integratedCost(_hourlyVot, widget.varianceWeightPerMin));
        case SortOption.directFare:
          return a.directFareTotal.compareTo(b.directFareTotal);
        case SortOption.minVariance:
          return a.maxVarianceMinutes.compareTo(b.maxVarianceMinutes);
      }
    });

    return list;
  }

  @override
  Widget build(BuildContext context) {
    final scenarios = _buildScenarios();
    final selectedScenario = scenarios.firstWhere(
      (s) => s.id == _selectedScenarioId,
      orElse: () => scenarios.first,
    );

    final moranScenario =
        scenarios.firstWhere((s) => s.id == 'moran_carshare');
    final transitScenario = scenarios.firstWhere((s) => s.id == 'all_transit');
    final savedIntegrated =
        transitScenario.integratedCost(_hourlyVot, widget.varianceWeightPerMin) -
            moranScenario.integratedCost(_hourlyVot, widget.varianceWeightPerMin);

    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF111827)),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          '최적의 랑데부 분석 결과',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: Color(0xFF111827),
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
              children: [
                // 최적 합류지 요약 배너
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF1D4ED8), Color(0xFF2563EB)],
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${widget.departures.join(' · ')} → ${widget.destination}',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFACC15),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              '최적 합류지',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF111827),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            '성남 모란역',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '대중교통 대비 30분 단축 · 시간·편차 포함 통합 비용 ${_formatWon(savedIntegrated)}원 우위',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          height: 1.35,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),

                // 시간가치 & 정렬 필터 카드
                _SectionCard(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const Text(
                            '시간가치',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF374151),
                            ),
                          ),
                          Expanded(
                            child: Slider(
                              value: _hourlyVot,
                              min: 5000,
                              max: 30000,
                              divisions: 25,
                              activeColor: const Color(0xFF334155),
                              onChanged: (v) => setState(() => _hourlyVot = v),
                            ),
                          ),
                          Text(
                            '${_formatWon(_hourlyVot.round())}원/시',
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF1D4ED8),
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          const Text(
                            '정렬',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                          const SizedBox(width: 8),
                          _buildSortTab('통합 비용순', SortOption.integratedCost),
                          const SizedBox(width: 5),
                          _buildSortTab('결제금액순', SortOption.directFare),
                          const SizedBox(width: 5),
                          _buildSortTab('편차 최소순', SortOption.minVariance),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),

                // 대조군 비교 카드 리스트
                ...scenarios.map((scenario) {
                  final isSelected = scenario.id == _selectedScenarioId;
                  final isExpanded = _expandedIds.contains(scenario.id);
                  final totalIntCost = scenario.integratedCost(
                    _hourlyVot,
                    widget.varianceWeightPerMin,
                  );
                  final perPersonFare =
                      (scenario.directFareTotal / widget.departures.length)
                          .round();

                  return GestureDetector(
                    onTap: () =>
                        setState(() => _selectedScenarioId = scenario.id),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: scenario.isAiRecommended
                              ? const Color(0xFF1D4ED8)
                              : isSelected
                                  ? const Color(0xFF059669)
                                  : const Color(0xFFE5E7EB),
                          width: (scenario.isAiRecommended || isSelected)
                              ? 2.4
                              : 1.0,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Wrap(
                                  spacing: 6,
                                  runSpacing: 4,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    if (scenario.isAiRecommended)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF1D4ED8),
                                          borderRadius:
                                              BorderRadius.circular(20),
                                        ),
                                        child: const Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              Icons.auto_awesome,
                                              color: Colors.white,
                                              size: 11,
                                            ),
                                            SizedBox(width: 3),
                                            Text(
                                              'AI 추천',
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 11,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF3F4F6),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        scenario.groupLabel,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFF374151),
                                        ),
                                      ),
                                    ),
                                    if (isSelected)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 7,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFDBEAFE),
                                          borderRadius:
                                              BorderRadius.circular(20),
                                        ),
                                        child: const Text(
                                          '✓ 선택됨',
                                          style: TextStyle(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w800,
                                            color: Color(0xFF1D4ED8),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  const Text(
                                    '통합 비용',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      color: Color(0xFF6B7280),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    '${_formatWon(totalIntCost)}원',
                                    style: TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w800,
                                      color: scenario.isAiRecommended
                                          ? const Color(0xFF1D4ED8)
                                          : const Color(0xFF111827),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            scenario.title,
                            style: const TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF111827),
                            ),
                          ),
                          const SizedBox(height: 10),
                          // 3열 핵심 지표 박스
                          Container(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF9FAFB),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              children: [
                                _MetricCol(
                                  label: '단순 결제금액',
                                  mainValue:
                                      '${_formatWon(scenario.directFareTotal)}원',
                                  subValue: '1인 ${_formatWon(perPersonFare)}원',
                                ),
                                Container(
                                  width: 1,
                                  height: 32,
                                  color: const Color(0xFFE5E7EB),
                                ),
                                _MetricCol(
                                  label: '평균 소요',
                                  mainValue:
                                      '${scenario.avgMinutes ~/ 60}시간 ${scenario.avgMinutes % 60}분',
                                  subValue: '총 ${scenario.totalGroupMinutes}분',
                                ),
                                Container(
                                  width: 1,
                                  height: 32,
                                  color: const Color(0xFFE5E7EB),
                                ),
                                _MetricCol(
                                  label: '시간 편차',
                                  mainValue:
                                      '최대 ${scenario.maxVarianceMinutes}분',
                                  subValue: scenario.minMaxRange,
                                  highlightColor:
                                      scenario.maxVarianceMinutes <= 30
                                          ? const Color(0xFF059669)
                                          : const Color(0xFFD97706),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '결제 ${_formatWon(scenario.directFareTotal)}원 + 시간 ${_formatWon(scenario.timeCost(_hourlyVot))}원 + 편차 ${_formatWon(scenario.varianceCost(widget.varianceWeightPerMin))}원${scenario.transferPenalty > 0 ? ' + 환승 ${_formatWon(scenario.transferPenalty)}원' : ''}',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Color(0xFF4B5563),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              InkWell(
                                onTap: () {
                                  setState(() {
                                    if (isExpanded) {
                                      _expandedIds.remove(scenario.id);
                                    } else {
                                      _expandedIds.add(scenario.id);
                                    }
                                  });
                                },
                                child: Row(
                                  children: [
                                    const Text(
                                      '상세',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF1D4ED8),
                                      ),
                                    ),
                                    Icon(
                                      isExpanded
                                          ? Icons.keyboard_arrow_up
                                          : Icons.keyboard_arrow_down,
                                      size: 16,
                                      color: const Color(0xFF1D4ED8),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          if (isExpanded) ...[
                            const Divider(height: 16),
                            ...scenario.memberDetails.map(
                              (m) => Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '• ${m.departure} (${m.preMeetMinutes}분)',
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Text(
                                      m.routeSummary,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: Color(0xFF6B7280),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),

          // 하단 일정 확정 버튼
          Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Color(0xFFE5E7EB))),
            ),
            child: SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    CupertinoPageRoute(
                      builder: (_) => TripConfirmScreen(
                        scenario: selectedScenario,
                        destination: widget.destination,
                        memberCount: widget.departures.length,
                        hourlyVot: _hourlyVot,
                        varianceWeight: widget.varianceWeightPerMin,
                      ),
                    ),
                  );
                },
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF1D4ED8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.check_circle_outline, size: 18),
                label: const Text(
                  '선택한 시나리오로 일정 확정하기',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSortTab(String label, SortOption option) {
    final active = _sortOption == option;
    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() {
            _sortOption = option;
            final sorted = _buildScenarios();
            if (sorted.isNotEmpty) {
              _selectedScenarioId = sorted.first.id;
            }
          });
        },
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 6),
          decoration: BoxDecoration(
            color: active ? const Color(0xFFE0E7FF) : Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color:
                  active ? const Color(0xFF4F46E5) : const Color(0xFFD1D5DB),
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            active ? '✓ $label' : label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color:
                  active ? const Color(0xFF3730A3) : const Color(0xFF4B5563),
            ),
          ),
        ),
      ),
    );
  }
}

class TripConfirmScreen extends StatelessWidget {
  final MobilityScenario scenario;
  final String destination;
  final int memberCount;
  final double hourlyVot;
  final int varianceWeight;

  const TripConfirmScreen({
    super.key,
    required this.scenario,
    required this.destination,
    required this.memberCount,
    required this.hourlyVot,
    required this.varianceWeight,
  });

  @override
  Widget build(BuildContext context) {
    final perPersonShare = (scenario.directFareTotal / memberCount).round();
    final integratedTotal =
        scenario.integratedCost(hourlyVot, varianceWeight);

    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF111827)),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          '일정 확정 및 공유',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: Color(0xFF111827),
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: [
                // 티켓 카드
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFE5E7EB)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // 티켓 상단 헤더
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Color(0xFF1D4ED8), Color(0xFF2563EB)],
                          ),
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(17),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Row(
                              children: [
                                Icon(
                                  Icons.confirmation_number_rounded,
                                  color: Colors.white,
                                  size: 18,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  '랑데부 모빌리티 확정 티켓',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFACC15),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Text(
                                '일정 확정',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF111827),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            // 합류 거점 -> 목적지 박스
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF9FAFB),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        '확정 합류 거점',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: Color(0xFF6B7280),
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        scenario.hubName,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w800,
                                          color: Color(0xFF1D4ED8),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const Icon(
                                    Icons.arrow_forward_rounded,
                                    color: Color(0xFF1D4ED8),
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      const Text(
                                        '최종 목적지',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: Color(0xFF6B7280),
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        destination,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w800,
                                          color: Color(0xFF111827),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                            _InfoRow(
                              label: '선택한 이동 방식',
                              value: scenario.title,
                            ),
                            const SizedBox(height: 6),
                            _InfoRow(
                              label: '집결 장소 및 시각',
                              value: scenario.meetGuide,
                            ),
                            const SizedBox(height: 12),
                            // 1인당 최종 정산 하이라이트 박스
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: const Color(0xFFECFDF5),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: const Color(0xFFA7F3D0),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text(
                                        '1인당 최종 예상 정산 금액',
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w800,
                                          color: Color(0xFF065F46),
                                        ),
                                      ),
                                      Text(
                                        '${_formatWon(perPersonShare)}원',
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w900,
                                          color: Color(0xFF059669),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '대여료·완전자차·주행요금·통행료 1/N 정산 (총 ${_formatWon(scenario.directFareTotal)}원) · 통합 비용 ${_formatWon(integratedTotal)}원',
                                    style: const TextStyle(
                                      fontSize: 10.5,
                                      color: Color(0xFF047857),
                                      height: 1.35,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Divider(height: 24),
                            // 출발지별 집결 가이드
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Row(
                                  children: [
                                    Icon(
                                      Icons.directions_transit_rounded,
                                      size: 16,
                                      color: Color(0xFF1D4ED8),
                                    ),
                                    SizedBox(width: 6),
                                    Text(
                                      '출발지별 집결 가이드',
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w800,
                                        color: Color(0xFF111827),
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  '편차 최대 ${scenario.maxVarianceMinutes}분',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF059669),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            ...scenario.memberDetails.map((detail) {
                              return Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF9FAFB),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: const Color(0xFFE5E7EB),
                                  ),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: detail.preMeetMinutes == 0
                                            ? const Color(0xFFD1FAE5)
                                            : const Color(0xFFDBEAFE),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        detail.departTime,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                          color: detail.preMeetMinutes == 0
                                              ? const Color(0xFF065F46)
                                              : const Color(0xFF1D4ED8),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            '${detail.departure} ${detail.departTime} (${detail.preMeetMinutes}분) → ${scenario.meetGuide}',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                              color: Color(0xFF111827),
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            '${detail.routeSummary} · 예상 개인 부담 ${_formatWon(detail.personalShare)}원',
                                            style: const TextStyle(
                                              fontSize: 11,
                                              color: Color(0xFF6B7280),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // 하단 공유 & 처음으로 버튼
          Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Color(0xFFE5E7EB))),
            ),
            child: Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: FilledButton.icon(
                    onPressed: () {
                      final summary = '''[랑데부 모빌리티 일정 확정 안내]
• 확정 합류지: ${scenario.meetGuide}
• 최종 목적지: $destination
• 이동 방식: ${scenario.title}
• 1인당 예상 정산 금액: ${_formatWon(perPersonShare)}원''';
                      Clipboard.setData(ClipboardData(text: summary));
                      showDialog(
                        context: context,
                        barrierColor: Colors.transparent,
                        builder: (ctx) {
                          Future.delayed(const Duration(milliseconds: 1400), () {
                            if (ctx.mounted) Navigator.of(ctx).pop();
                          });
                          return Align(
                            alignment: Alignment.bottomCenter,
                            child: Container(
                              width: 350,
                              margin: const EdgeInsets.only(bottom: 135),
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                              decoration: BoxDecoration(
                                color: const Color(0xFF111827),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Row(
                                children: [
                                  Icon(Icons.check_circle, color: Color(0xFF34D399), size: 18),
                                  SizedBox(width: 8),
                                  Text(
                                    '일행 공유용 일정 요약이 복사되었습니다!',
                                    style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700, decoration: TextDecoration.none),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF1D4ED8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.copy_rounded, size: 18),
                    label: const Text(
                      '일행에게 일정 요약 복사하기',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  height: 42,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(context).popUntil((route) => route.isFirst);
                    },
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFFD1D5DB)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(
                      Icons.home_rounded,
                      size: 18,
                      color: Color(0xFF374151),
                    ),
                    label: const Text(
                      '처음으로 돌아가기',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF374151),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const _SectionCard({
    required this.child,
    this.padding = const EdgeInsets.all(14),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: child,
    );
  }
}

class _MetricCol extends StatelessWidget {
  final String label;
  final String mainValue;
  final String subValue;
  final Color? highlightColor;

  const _MetricCol({
    required this.label,
    required this.mainValue,
    required this.subValue,
    this.highlightColor,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 10.5,
              color: Color(0xFF6B7280),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            mainValue,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              color: highlightColor ?? const Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subValue,
            style: const TextStyle(
              fontSize: 10,
              color: Color(0xFF6B7280),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12.5,
            color: Color(0xFF6B7280),
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            color: Color(0xFF111827),
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

String _formatWon(int amount) {
  final str = amount.toString();
  final buffer = StringBuffer();
  for (int i = 0; i < str.length; i++) {
    if (i > 0 && (str.length - i) % 3 == 0) {
      buffer.write(',');
    }
    buffer.write(str[i]);
  }
  return buffer.toString();
}
