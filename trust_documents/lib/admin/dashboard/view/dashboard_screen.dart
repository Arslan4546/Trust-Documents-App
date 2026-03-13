import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:trust_documents/user/profile/controller/profile_controller.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:trust_documents/admin/dashboard/controller/dashboard_controller.dart';
import 'package:trust_documents/admin/documaent/view/document_screen.dart';
import 'package:trust_documents/admin/user%20screen/view/user_screen.dart';
import 'package:trust_documents/utils/theme.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with SingleTickerProviderStateMixin {
  final ProfileController controller = Get.put(ProfileController());
  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
    );
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.put(DashboardController());
    final double w = MediaQuery.of(context).size.width;
    final double h = MediaQuery.of(context).size.height;
    final double u = w / 100;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: FadeTransition(
        opacity: _fadeAnim,
        child: Column(
          children: [
            _buildHeader(u, h, ctrl),
            Expanded(
              child: Obx(() {
                if (ctrl.isLoading.value) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(color: AppColors.blue),
                        SizedBox(height: u * 3),
                        Text(
                          'Loading dashboard…',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: (u * 3).clamp(10.0, 13.0),
                          ),
                        ),
                      ],
                    ),
                  );
                }
                return _buildBody(ctrl, u, h);
              }),
            ),
          ],
        ),
      ),
    );
  }

  // ── Gradient hero header ─────────────────────────────────────
  Widget _buildHeader(double u, double h, DashboardController ctrl) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1A56DB), Color(0xFF2D8EFF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.blue.withValues(alpha: 0.32),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            // Decorative circles
            Positioned(
              right: -u * 7,
              top: -u * 7,
              child: Container(
                width: u * 34,
                height: u * 34,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.05),
                ),
              ),
            ),
            Positioned(
              right: u * 4,
              bottom: -u * 5,
              child: Container(
                width: u * 18,
                height: u * 18,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.07),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(u * 4, u * 3, u * 4, u * 4.5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top row
                  Row(
                    children: [
                      Container(
                        width: (u * 9.5).clamp(34.0, 43.0),
                        height: (u * 9.5).clamp(34.0, 43.0),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(u * 2.5),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.2),
                          ),
                        ),
                        child: Icon(
                          Icons.admin_panel_settings_rounded,
                          color: Colors.white,
                          size: (u * 4.5).clamp(16.0, 22.0),
                        ),
                      ),
                      SizedBox(width: u * 2.5),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Welcome back,',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.75),
                              fontSize: (u * 2.6).clamp(9.0, 11.0),
                            ),
                          ),
                          Text(
                            'Administrator',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: (u * 4.2).clamp(15.0, 19.0),
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.3,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: u * 2.5,
                          vertical: u * 1.2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.25),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: const BoxDecoration(
                                color: Color(0xFF4ADE80),
                                shape: BoxShape.circle,
                              ),
                            ),
                            SizedBox(width: u * 1.2),
                            Text(
                              'Live',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: (u * 2.4).clamp(8.0, 11.0),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: u * 4),
                  // Summary strip
                  Obx(
                    () => Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _headerStat('Users', ctrl.totalUsers.value, u),
                        _vDivider(),
                        _headerStat('Docs', ctrl.totalDocuments.value, u),
                        _vDivider(),
                        _headerStat('Pending', ctrl.pendingCount.value, u),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _headerStat(String label, int value, double u) => Column(
    children: [
      Text(
        '$value',
        style: TextStyle(
          color: Colors.white,
          fontSize: (u * 5).clamp(17.0, 22.0),
          fontWeight: FontWeight.w800,
        ),
      ),
      Text(
        label,
        style: TextStyle(
          color: Colors.white.withValues(alpha: 0.7),
          fontSize: (u * 2.4).clamp(8.0, 11.0),
          fontWeight: FontWeight.w500,
        ),
      ),
    ],
  );

  Widget _vDivider() => Container(
    width: 1,
    height: 26,
    color: Colors.white.withValues(alpha: 0.2),
  );

  // ── Body ─────────────────────────────────────────────────────
  Widget _buildBody(DashboardController ctrl, double u, double h) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.fromLTRB(u * 4, u * 4.5, u * 4, u * 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionLabel('Document Status', u),
          SizedBox(height: u * 2.5),
          _buildChartCard(ctrl, u),
          SizedBox(height: u * 5),
          _sectionLabel('Stats Overview', u),
          SizedBox(height: u * 2.5),
          _buildStatGrid(ctrl, u),
          SizedBox(height: u * 5),

          SizedBox(height: u * 5),
          _sectionLabel('Quick Actions', u),
          SizedBox(height: u * 2.5),
          _buildQuickActions(u),
          SizedBox(height: u * 10),
          _buildDangerButton(u),
        ],
      ),
    );
  }

  Widget _sectionLabel(String text, double u) => Row(
    children: [
      Container(
        width: (u * 0.85).clamp(2.5, 3.5),
        height: (u * 3.8).clamp(13.0, 17.0),
        decoration: BoxDecoration(
          color: AppColors.blue,
          borderRadius: BorderRadius.circular(4),
        ),
      ),
      SizedBox(width: u * 2),
      Text(
        text,
        style: TextStyle(
          color: AppColors.textPrimary,
          fontSize: (u * 3.5).clamp(12.0, 15.0),
          fontWeight: FontWeight.w800,
          letterSpacing: -0.2,
        ),
      ),
    ],
  );

  Widget _buildDangerButton(double u) {
    return SizedBox(
      width: double.infinity,
      height: (u * 11).clamp(42.0, 50.0),
      child: OutlinedButton.icon(
        onPressed: _showLogoutDialog,
        icon: Icon(
          Icons.logout_rounded,
          color: AppColors.red,
          size: (u * 4).clamp(14.0, 18.0),
        ),
        label: Text(
          'Logout',
          style: TextStyle(
            color: AppColors.red,
            fontSize: (u * 3.3).clamp(12.0, 15.0),
            fontWeight: FontWeight.w700,
          ),
        ),
        style: OutlinedButton.styleFrom(
          side: BorderSide(
            color: AppColors.red.withValues(alpha: 0.5),
            width: 1.5,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(u * 2.5),
          ),
        ),
      ),
    );
  }

  // ── Logout Dialog ──────────────────────────────────────────
  void _showLogoutDialog() {
    final double w = MediaQuery.of(context).size.width;
    final double u = w / 100;

    Get.dialog(
      Dialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(u * 4),
          side: BorderSide(color: AppColors.border),
        ),
        child: Padding(
          padding: EdgeInsets.all(u * 5),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: (u * 12).clamp(44.0, 56.0),
                height: (u * 12).clamp(44.0, 56.0),
                decoration: BoxDecoration(
                  color: AppColors.red.withValues(alpha: 0.08),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.red.withValues(alpha: 0.2),
                    width: 1.5,
                  ),
                ),
                child: Icon(
                  Icons.logout_rounded,
                  color: AppColors.red,
                  size: (u * 5.5).clamp(20.0, 28.0),
                ),
              ),
              SizedBox(height: u * 3),
              Text(
                'Sign Out',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: (u * 4.2).clamp(15.0, 19.0),
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: u * 1.5),
              Text(
                'Are you sure you want to sign out?\nYou will need to log in again.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: (u * 2.8).clamp(10.0, 12.0),
                  height: 1.55,
                ),
              ),
              SizedBox(height: u * 4.5),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Get.back(),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: AppColors.border, width: 1.5),
                        foregroundColor: AppColors.textSecondary,
                        padding: EdgeInsets.symmetric(vertical: u * 2.5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(u * 2),
                        ),
                      ),
                      child: Text(
                        'Cancel',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: (u * 3).clamp(11.0, 13.0),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: u * 2.5),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Get.back();
                        controller.logout();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.red,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: EdgeInsets.symmetric(vertical: u * 2.5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(u * 2),
                        ),
                      ),
                      child: Text(
                        'Sign Out',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: (u * 3).clamp(11.0, 13.0),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Stat grid ─────────────────────────────────────────────────
  Widget _buildStatGrid(DashboardController ctrl, double u) {
    return Obx(() {
      final items = [
        _CardData(
          'Total Users',
          ctrl.totalUsers.value,
          Icons.people_alt_rounded,
          AppColors.blue,
          'Registered accounts',
          () => Get.to(() => UsersManagementScreen()),
        ),
        _CardData(
          'All Documents',
          ctrl.totalDocuments.value,
          Icons.folder_copy_rounded,
          const Color(0xFF7C3AED),
          'Total uploaded',
          () => Get.to(() => const DocumentListScreen()),
        ),
        _CardData(
          'Approved',
          ctrl.approvedCount.value,
          Icons.check_circle_rounded,
          const Color(0xFF16A34A),
          'Verified docs',
          null,
        ),
        _CardData(
          'Pending',
          ctrl.pendingCount.value,
          Icons.hourglass_top_rounded,
          const Color(0xFFD97706),
          'Awaiting review',
          null,
        ),
        _CardData(
          'Rejected',
          ctrl.rejectedCount.value,
          Icons.cancel_rounded,
          const Color(0xFFDC2626),
          'Declined',
          null,
        ),
      ];

      final rows = <Widget>[];
      for (int i = 0; i < items.length; i += 2) {
        rows.add(
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _StatGridCard(data: items[i], u: u),
                ),
                SizedBox(width: u * 3),
                i + 1 < items.length
                    ? Expanded(
                        child: _StatGridCard(data: items[i + 1], u: u),
                      )
                    : const Expanded(child: SizedBox()),
              ],
            ),
          ),
        );
        if (i + 2 < items.length) rows.add(SizedBox(height: u * 3));
      }
      return Column(children: rows);
    });
  }

  // ── Chart card ───────────────────────────────────────────────
  Widget _buildChartCard(DashboardController ctrl, double u) {
    return Obx(() {
      final pieData = [
        _PieData('Approved', ctrl.approvedCount.value, const Color(0xFF16A34A)),
        _PieData('Pending', ctrl.pendingCount.value, const Color(0xFFD97706)),
        _PieData('Rejected', ctrl.rejectedCount.value, const Color(0xFFDC2626)),
      ];
      return Container(
        width: double.infinity,
        padding: EdgeInsets.all(u * 4),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(u * 3),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: AppColors.blue.withValues(alpha: 0.05),
              blurRadius: 16,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(u * 1.8),
                  decoration: BoxDecoration(
                    color: AppColors.blue.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(u * 1.8),
                  ),
                  child: Icon(
                    Icons.pie_chart_rounded,
                    color: AppColors.blue,
                    size: (u * 4).clamp(14.0, 18.0),
                  ),
                ),
                SizedBox(width: u * 2.5),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Status Distribution',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: (u * 3.2).clamp(11.0, 14.0),
                      ),
                    ),
                    Text(
                      'Real-time breakdown',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: (u * 2.4).clamp(8.0, 11.0),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(height: u * 1.5),
            Divider(color: AppColors.border),
            SizedBox(
              height: (u * 46).clamp(170.0, 220.0),
              child: SfCircularChart(
                margin: EdgeInsets.zero,
                legend: Legend(
                  isVisible: true,
                  position: LegendPosition.bottom,
                  textStyle: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: (u * 2.5).clamp(9.0, 11.0),
                  ),
                ),
                series: <PieSeries<_PieData, String>>[
                  PieSeries<_PieData, String>(
                    explode: false,
                    explodeIndex: 0,
                    dataSource: pieData,
                    xValueMapper: (_PieData d, _) => d.label,
                    yValueMapper: (_PieData d, _) => d.value,
                    pointColorMapper: (_PieData d, _) => d.color,
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }

  // ── Quick actions ────────────────────────────────────────────
  Widget _buildQuickActions(double u) {
    return Row(
      children: [
        _ActionTile(
          icon: Icons.people_alt_rounded,
          label: 'Manage\nUsers',
          color: AppColors.blue,
          u: u,
          onTap: () => Get.to(() => UsersManagementScreen()),
        ),
        SizedBox(width: u * 3),
        _ActionTile(
          icon: Icons.folder_copy_rounded,
          label: 'Manage\nDocuments',
          color: const Color(0xFF7C3AED),
          u: u,
          onTap: () => Get.to(() => const DocumentListScreen()),
        ),
      ],
    );
  }
}

// ── Card data model ────────────────────────────────────────────
class _CardData {
  _CardData(
    this.label,
    this.value,
    this.icon,
    this.accent,
    this.subtitle,
    this.onTap,
  );
  final String label;
  final int value;
  final IconData icon;
  final Color accent;
  final String subtitle;
  final VoidCallback? onTap;
}

// ── Vertical stat grid card ────────────────────────────────────
class _StatGridCard extends StatelessWidget {
  final _CardData data;
  final double u;
  const _StatGridCard({required this.data, required this.u});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: data.onTap,
      child: Container(
        padding: EdgeInsets.all((u * 3.2).clamp(10.0, 15.0)),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular((u * 3.2).clamp(10.0, 15.0)),
          border: Border.all(
            color: data.accent.withValues(alpha: 0.15),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: data.accent.withValues(alpha: 0.07),
              blurRadius: 12,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: (u * 8.5).clamp(30.0, 39.0),
              height: (u * 8.5).clamp(30.0, 39.0),
              decoration: BoxDecoration(
                color: data.accent.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular((u * 2).clamp(6.0, 10.0)),
              ),
              child: Icon(
                data.icon,
                color: data.accent,
                size: (u * 4.2).clamp(14.0, 20.0),
              ),
            ),
            SizedBox(height: (u * 2.2).clamp(6.0, 11.0)),
            Text(
              '${data.value}',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: (u * 5.5).clamp(18.0, 25.0),
                fontWeight: FontWeight.w900,
                height: 1,
              ),
            ),
            SizedBox(height: (u * 0.8).clamp(2.0, 3.5)),
            Text(
              data.label,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: (u * 2.6).clamp(9.0, 11.0),
                fontWeight: FontWeight.w700,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              data.subtitle,
              style: TextStyle(
                color: AppColors.textMuted,
                fontSize: (u * 2.2).clamp(8.0, 10.0),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            if (data.onTap != null) ...[
              SizedBox(height: (u * 1.5).clamp(4.0, 8.0)),
              Row(
                children: [
                  Text(
                    'View all',
                    style: TextStyle(
                      color: data.accent,
                      fontSize: (u * 2.2).clamp(8.0, 10.0),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(width: (u * 0.8).clamp(2.0, 3.5)),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    color: data.accent,
                    size: (u * 2).clamp(7.0, 9.0),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ── Action tile ────────────────────────────────────────────────
class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final double u;
  final VoidCallback onTap;

  const _ActionTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.u,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(vertical: u * 3.8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(u * 3),
            gradient: LinearGradient(
              colors: [color, color.withValues(alpha: 0.75)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.32),
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: (u * 10).clamp(35.0, 44.0),
                height: (u * 10).clamp(35.0, 44.0),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  color: Colors.white,
                  size: (u * 5).clamp(17.0, 22.0),
                ),
              ),
              SizedBox(height: u * 2.2),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: (u * 3).clamp(10.0, 13.0),
                  fontWeight: FontWeight.w700,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Pie chart data ─────────────────────────────────────────────
class _PieData {
  _PieData(this.label, this.value, this.color);
  final String label;
  final int value;
  final Color color;
}
