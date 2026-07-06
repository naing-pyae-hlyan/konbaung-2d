import 'package:flutter/material.dart';
import 'package:shwebo2d_v2/core/_exp.dart';
import 'package:shwebo2d_v2/features/_exp.dart';
import 'package:shwebo2d_v2/features/ranking/presentation/widgets/ranking_view.dart';

class PodiumPlayer {
  final String name;
  final String score;
  final int rank;
  final String avatarUrl;

  PodiumPlayer({
    required this.name,
    required this.score,
    required this.rank,
    required this.avatarUrl,
  });
}

class HomeRankingScreen extends StatefulWidget {
  const HomeRankingScreen({super.key});

  @override
  State<HomeRankingScreen> createState() => _HomeRankingScreenState();
}

class _HomeRankingScreenState extends State<HomeRankingScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _tabBarViews = <Widget>[
    RankingView(status: RankingStatus.twoD),
    RankingView(status: RankingStatus.threeD),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabBarViews.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final player1 = PodiumPlayer(
      name: "မောင်တူး",
      score: "5308",
      rank: 1,
      avatarUrl:
          "https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?auto=format&fit=crop&w=150&q=80",
    );
    final player2 = PodiumPlayer(
      name: "ဘလွန်ဒီ",
      score: "5156",
      rank: 2,
      avatarUrl:
          "https://images.unsplash.com/photo-1570295999919-56ceb5ecca61?auto=format&fit=crop&w=150&q=80",
    );
    final player3 = PodiumPlayer(
      name: "ဦးဇီ",
      score: "5154",
      rank: 3,
      avatarUrl:
          "https://images.unsplash.com/photo-1494790108377-be9c29b29330?auto=format&fit=crop&w=150&q=80",
    );
    final players = [player1, player2, player3];
    return Scaffold(
      backgroundColor: primaryColor,
      appBar: MyAppBar(
        title: "Ranking",
        automaticallyImplyLeading: true,
        centerTitle: false,
        elevation: 0,
      ),
      body: RankingView(status: RankingStatus.twoD),
      // DefaultTabController(
      //   length: _tabBarViews.length,
      //   child: Column(
      //     children: [
      //       Material(
      //         child: Container(
      //           height: 56,
      //           color: scaffoldBackgroundColor,
      //           child: TabBar(
      //             controller: _tabController,
      //             isScrollable: false,
      //             padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      //             indicatorSize: TabBarIndicatorSize.tab,
      //             labelPadding: EdgeInsets.zero,
      //             dividerColor: Colors.transparent,
      //             indicator: BoxDecoration(
      //               color: primaryColor,
      //               borderRadius: BorderRadius.circular(32),
      //             ),
      //             labelColor: Colors.white,
      //             unselectedLabelColor: primaryColor,
      //             labelStyle: const TextStyle(
      //               fontSize: 15,
      //               fontFamily: "Roboto",
      //               fontWeight: FontWeight.bold,
      //             ),
      //             tabs: const [
      //               Tab(text: "2D"),
      //               Tab(text: "3D"),
      //             ],
      //           ),
      //         ),
      //       ),
      //       Expanded(
      //         child: Padding(
      //           padding: const EdgeInsets.symmetric(horizontal: 8),
      //           child: TabBarView(
      //             controller: _tabController,
      //             physics: const NeverScrollableScrollPhysics(),
      //             children: _tabBarViews,
      //           ),
      //         ),
      //       ),
      //     ],
      //   ),
      // ),
    );

    return Scaffold(
      appBar: MyAppBar(
        title: "Ranking",
        automaticallyImplyLeading: true,
        centerTitle: false,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF101828), Color(0xFF23395D), Color(0xFF0F766E)],
          ),
        ),
        child: Stack(
          children: [
            const Positioned.fill(
              child: CustomPaint(painter: _LeaderboardBackdropPainter()),
            ),
            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isShort = constraints.maxHeight < 640;
                  final verticalPadding = isShort ? 42.0 : 64.0;
                  final minHeight = constraints.maxHeight > verticalPadding
                      ? constraints.maxHeight - verticalPadding
                      : 0.0;

                  return SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      18,
                      isShort ? 20 : 30,
                      18,
                      isShort ? 22 : 34,
                    ),
                    physics: const BouncingScrollPhysics(),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: minHeight),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _buildHeader(players),
                          SizedBox(height: isShort ? 28 : 42),
                          CustomPodium(
                            firstPlace: player1,
                            secondPlace: player2,
                            thirdPlace: player3,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(List<PodiumPlayer> players) {
    final totalScore = players.fold<int>(
      0,
      (total, player) => total + (int.tryParse(player.score) ?? 0),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 76,
          height: 76,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFFFE38A), Color(0xFFFFA726)],
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFFFC857).withValues(alpha: 0.32),
                blurRadius: 28,
                spreadRadius: 3,
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.18),
                blurRadius: 18,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: const Icon(
            Icons.emoji_events_rounded,
            color: Color(0xFF6D3D00),
            size: 38,
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          "အဆင့်သတ်မှတ်ချက်များ",
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 28,
            height: 1.18,
            fontWeight: FontWeight.w900,
            color: Colors.white,
            fontFamily: 'Pyidaungsu',
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.leaderboard_rounded,
                color: Color(0xFFFFD56B),
                size: 18,
              ),
              const SizedBox(width: 7),
              Text(
                "TOP 3 | $totalScore pts",
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.86),
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LeaderboardBackdropPainter extends CustomPainter {
  const _LeaderboardBackdropPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = Colors.white.withValues(alpha: 0.055);

    for (var i = 0; i < 8; i++) {
      final y = 74.0 + (i * 82.0);
      canvas.drawLine(
        Offset(-size.width * 0.18, y),
        Offset(size.width * 1.12, y - 148),
        linePaint,
      );
    }

    final goldArcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 24
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFFFFC857).withValues(alpha: 0.08);
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(size.width * 0.86, size.height * 0.18),
        width: size.width * 0.68,
        height: size.width * 0.68,
      ),
      2.14,
      1.32,
      false,
      goldArcPaint,
    );

    final tealArcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 18
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFF63E6BE).withValues(alpha: 0.075);
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(size.width * 0.08, size.height * 0.84),
        width: size.width * 0.78,
        height: size.width * 0.78,
      ),
      -0.42,
      1.5,
      false,
      tealArcPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class CustomPodium extends StatelessWidget {
  final PodiumPlayer firstPlace;
  final PodiumPlayer secondPlace;
  final PodiumPlayer thirdPlace;

  const CustomPodium({
    super.key,
    required this.firstPlace,
    required this.secondPlace,
    required this.thirdPlace,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 380;
        final gap = compact ? 6.0 : 10.0;
        final firstHeight = compact ? 208.0 : 236.0;
        final secondHeight = compact ? 178.0 : 202.0;
        final thirdHeight = compact ? 160.0 : 182.0;
        final championAvatarSize = compact ? 76.0 : 92.0;
        final podiumHeight = firstHeight + (championAvatarSize * 0.72) + 28;

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: podiumHeight,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: _buildPodiumColumn(
                      player: secondPlace,
                      height: secondHeight,
                      avatarSize: compact ? 68 : 78,
                      primaryColor: const Color(0xFFAEBFD2),
                      accentColor: const Color(0xFFEAF0F7),
                      surfaceColor: const Color(0xFFF7FAFE),
                      compact: compact,
                    ),
                  ),
                  SizedBox(width: gap),
                  Expanded(
                    child: _buildPodiumColumn(
                      player: firstPlace,
                      height: firstHeight,
                      avatarSize: championAvatarSize,
                      primaryColor: const Color(0xFFFFC83D),
                      accentColor: const Color(0xFFFFF1A8),
                      surfaceColor: const Color(0xFFFFFAEA),
                      compact: compact,
                      isChampion: true,
                    ),
                  ),
                  SizedBox(width: gap),
                  Expanded(
                    child: _buildPodiumColumn(
                      player: thirdPlace,
                      height: thirdHeight,
                      avatarSize: compact ? 68 : 78,
                      primaryColor: const Color(0xFFD28C45),
                      accentColor: const Color(0xFFFFD2A4),
                      surfaceColor: const Color(0xFFFFF6EF),
                      compact: compact,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              height: compact ? 13 : 16,
              margin: EdgeInsets.symmetric(horizontal: compact ? 14 : 22),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                gradient: LinearGradient(
                  colors: [
                    Colors.black.withValues(alpha: 0.18),
                    Colors.black.withValues(alpha: 0.04),
                    Colors.black.withValues(alpha: 0.18),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildPodiumColumn({
    required PodiumPlayer player,
    required double height,
    required double avatarSize,
    required Color primaryColor,
    required Color accentColor,
    required Color surfaceColor,
    required bool compact,
    bool isChampion = false,
  }) {
    final totalHeight = height + (avatarSize * 0.72) + 28;
    final rankBadgeSize = compact ? 30.0 : 34.0;
    final overlap = avatarSize * 0.43;

    return SizedBox(
      height: totalHeight,
      child: Stack(
        alignment: Alignment.bottomCenter,
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: height,
            child: _buildPodiumBase(
              player: player,
              primaryColor: primaryColor,
              accentColor: accentColor,
              surfaceColor: surfaceColor,
              rankBadgeSize: rankBadgeSize,
              compact: compact,
              isChampion: isChampion,
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: height - overlap,
            child: _buildAvatarCluster(
              player: player,
              avatarSize: avatarSize,
              primaryColor: primaryColor,
              accentColor: accentColor,
              isChampion: isChampion,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPodiumBase({
    required PodiumPlayer player,
    required Color primaryColor,
    required Color accentColor,
    required Color surfaceColor,
    required double rankBadgeSize,
    required bool compact,
    required bool isChampion,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.white.withValues(alpha: 0.98), surfaceColor],
        ),
        border: Border.all(color: Colors.white.withValues(alpha: 0.76)),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withValues(alpha: isChampion ? 0.34 : 0.24),
            blurRadius: isChampion ? 32 : 24,
            spreadRadius: isChampion ? 2 : 0,
            offset: const Offset(0, 12),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 22,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              height: compact ? 15 : 18,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [accentColor, primaryColor, accentColor],
                ),
              ),
            ),
          ),
          Positioned(
            right: -6,
            bottom: -18,
            child: Text(
              "${player.rank}",
              style: TextStyle(
                color: primaryColor.withValues(alpha: 0.13),
                fontSize: isChampion
                    ? (compact ? 116 : 134)
                    : (compact ? 94 : 108),
                height: 0.82,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              compact ? 7 : 9,
              isChampion ? (compact ? 58 : 68) : (compact ? 50 : 58),
              compact ? 7 : 9,
              compact ? 12 : 16,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: Alignment.center,
                  child: _buildRankBadge(
                    player.rank,
                    primaryColor,
                    rankBadgeSize,
                  ),
                ),
                SizedBox(height: compact ? 7 : 9),
                Text(
                  player.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: isChampion
                        ? (compact ? 15 : 17)
                        : (compact ? 13 : 15),
                    height: 1.25,
                    fontWeight: FontWeight.w900,
                    color: const Color(0xFF253247),
                    fontFamily: 'Pyidaungsu',
                  ),
                ),
                SizedBox(height: compact ? 7 : 9),
                Align(
                  alignment: Alignment.center,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: _buildScoreChip(player.score, primaryColor, compact),
                  ),
                ),
                const Spacer(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatarCluster({
    required PodiumPlayer player,
    required double avatarSize,
    required Color primaryColor,
    required Color accentColor,
    required bool isChampion,
  }) {
    return Center(
      child: SizedBox(
        width: avatarSize + 34,
        height: avatarSize + (isChampion ? 34 : 18),
        child: Stack(
          alignment: Alignment.bottomCenter,
          clipBehavior: Clip.none,
          children: [
            Container(
              width: avatarSize + 18,
              height: avatarSize + 18,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    accentColor.withValues(alpha: 0.9),
                    primaryColor.withValues(alpha: 0.22),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
            Container(
              width: avatarSize,
              height: avatarSize,
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Colors.white, accentColor],
                ),
                border: Border.all(color: primaryColor, width: 3),
                boxShadow: [
                  BoxShadow(
                    color: primaryColor.withValues(alpha: 0.36),
                    blurRadius: 18,
                    spreadRadius: 2,
                  ),
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.18),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: CircleAvatar(
                backgroundImage: NetworkImage(player.avatarUrl),
                backgroundColor: const Color(0xFFE5E7EB),
              ),
            ),
            if (isChampion)
              Positioned(
                top: 0,
                child: Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2B1A05).withValues(alpha: 0.88),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFFFFE38A),
                      width: 1.4,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFFC83D).withValues(alpha: 0.4),
                        blurRadius: 12,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.workspace_premium_rounded,
                    color: Color(0xFFFFD56B),
                    size: 24,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildScoreChip(String score, Color color, bool compact) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 5 : 6,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.86),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.26)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.bolt_rounded, size: compact ? 14 : 16, color: color),
          const SizedBox(width: 4),
          Text(
            score,
            style: TextStyle(
              fontSize: compact ? 12 : 13,
              height: 1,
              fontWeight: FontWeight.w900,
              color: const Color(0xFF253247),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRankBadge(int rank, Color color, double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color.withValues(alpha: 0.82), color],
        ),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.9),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.34),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.16),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Center(
        child: Text(
          "$rank",
          style: TextStyle(
            color: rank == 2 ? const Color(0xFF243042) : Colors.white,
            fontWeight: FontWeight.w900,
            fontSize: size * 0.46,
            height: 1,
          ),
        ),
      ),
    );
  }
}
