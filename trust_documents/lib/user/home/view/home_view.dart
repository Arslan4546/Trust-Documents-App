import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:trust_documents/user/home/viewModel/controller/dashboard_controller.dart';
import 'package:trust_documents/utils/theme.dart';

/// Home view — light blue-white themed, fully responsive
class HomeView extends StatefulWidget {
  final UserDashboardController controller;

  const HomeView({required this.controller, super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double w = MediaQuery.of(context).size.width;
    final double h = MediaQuery.of(context).size.height;
    final double u = w / 100;

    return Obx(() {
      return RefreshIndicator(
        onRefresh: () async => widget.controller.onInit(),
        color: AppColors.blue,
        backgroundColor: AppColors.surface,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          slivers: [
            SliverToBoxAdapter(child: SizedBox(height: h * 0.015)),

            // Stats strip
            if (widget.controller.documents.isNotEmpty)
              SliverToBoxAdapter(child: _buildStatsRow(u)),

            // Section header
            if (widget.controller.documents.isNotEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(u * 4, u * 3.5, u * 4, u * 2),
                  child: _buildSectionHeader(u),
                ),
              ),

            // Document list
            if (widget.controller.documents.isNotEmpty)
              SliverPadding(
                padding: EdgeInsets.fromLTRB(u * 4, 0, u * 4, u * 4),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final doc = widget.controller.documents[index];
                    final data = doc.data() as Map<String, dynamic>;
                    return _AnimatedDocCard(
                      index: index,
                      doc: doc,
                      data: data,
                      controller: widget.controller,
                      animController: _animController,
                      u: u,
                    );
                  }, childCount: widget.controller.documents.length),
                ),
              )
            else if (!widget.controller.isLoading.value)
              SliverFillRemaining(
                hasScrollBody: false,
                child: _buildEmptyState(u, h),
              ),

            if (widget.controller.isLoading.value)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.blue),
                ),
              ),
          ],
        ),
      );
    });
  }

  // ── Stats Row ───────────────────────────────────────────────
  Widget _buildStatsRow(double u) {
    return Obx(() {
      final docs = widget.controller.documents;
      final total = docs.length;
      final approved = docs
          .where(
            (d) =>
                ((d.data() as Map<String, dynamic>)['status'] ?? '') ==
                'approved',
          )
          .length;
      final pending = docs
          .where(
            (d) =>
                ((d.data() as Map<String, dynamic>)['status'] ?? '') ==
                'pending',
          )
          .length;

      return Padding(
        padding: EdgeInsets.symmetric(horizontal: u * 4),
        child: Row(
          children: [
            _buildStatCard(
              'Total',
              '$total',
              AppColors.blue,
              Icons.folder_rounded,
              u,
            ),
            SizedBox(width: u * 2),
            _buildStatCard(
              'Approved',
              '$approved',
              AppColors.green,
              Icons.check_circle_rounded,
              u,
            ),
            SizedBox(width: u * 2),
            _buildStatCard(
              'Pending',
              '$pending',
              AppColors.amber,
              Icons.hourglass_top_rounded,
              u,
            ),
          ],
        ),
      );
    });
  }

  Widget _buildStatCard(
    String label,
    String value,
    Color color,
    IconData icon,
    double u,
  ) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(vertical: u * 2.2, horizontal: u * 1.5),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(u * 2.5),
          border: Border.all(color: AppColors.border, width: 1),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.08),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: (u * 4.5).clamp(15.0, 21.0)),
            SizedBox(height: u * 1),
            Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: (u * 4.5).clamp(15.0, 21.0),
                fontWeight: FontWeight.w800,
                height: 1,
              ),
            ),
            SizedBox(height: u * 0.8),
            Text(
              label,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: (u * 2.4).clamp(8.0, 11.0),
                fontWeight: FontWeight.w500,
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Section Header ──────────────────────────────────────────
  Widget _buildSectionHeader(double u) {
    return Row(
      children: [
        Container(
          width: (u * 0.8).clamp(2.5, 4.0),
          height: (u * 3.8).clamp(13.0, 18.0),
          decoration: BoxDecoration(
            color: AppColors.blue,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        SizedBox(width: u * 2),
        Text(
          'Your Documents',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: (u * 3.5).clamp(13.0, 17.0),
            fontWeight: FontWeight.w700,
            letterSpacing: 0.2,
          ),
        ),
        const Spacer(),
        Obx(
          () => Text(
            '${widget.controller.documents.length} files',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: (u * 2.5).clamp(9.0, 12.0),
            ),
          ),
        ),
      ],
    );
  }

  // ── Empty State ─────────────────────────────────────────────
  Widget _buildEmptyState(double u, double h) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: (u * 18).clamp(64.0, 90.0),
            height: (u * 18).clamp(64.0, 90.0),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.surface2,
              border: Border.all(color: AppColors.border, width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: AppColors.blue.withValues(alpha: 0.12),
                  blurRadius: 22,
                  spreadRadius: 3,
                ),
              ],
            ),
            child: Icon(
              Icons.folder_open_rounded,
              size: (u * 8).clamp(28.0, 42.0),
              color: AppColors.blue,
            ),
          ),
          SizedBox(height: h * 0.024),
          Text(
            'No documents yet',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: (u * 4).clamp(14.0, 18.0),
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: h * 0.01),
          Text(
            'Tap the upload button below\nto add your first document',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: (u * 2.8).clamp(10.0, 13.0),
              height: 1.55,
            ),
          ),
          SizedBox(height: h * 0.03),
          Icon(
            Icons.arrow_downward_rounded,
            color: AppColors.textMuted,
            size: (u * 5).clamp(18.0, 24.0),
          ),
        ],
      ),
    );
  }
}

// ── Animated Document Card ──────────────────────────────────
class _AnimatedDocCard extends StatelessWidget {
  final int index;
  final dynamic doc;
  final Map<String, dynamic> data;
  final UserDashboardController controller;
  final AnimationController animController;
  final double u;

  const _AnimatedDocCard({
    required this.index,
    required this.doc,
    required this.data,
    required this.controller,
    required this.animController,
    required this.u,
  });

  @override
  Widget build(BuildContext context) {
    final delay = (index * 0.07).clamp(0.0, 0.7);
    final animation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: animController,
        curve: Interval(
          delay,
          (delay + 0.45).clamp(0.0, 1.0),
          curve: Curves.easeOutCubic,
        ),
      ),
    );
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) => Opacity(
        opacity: animation.value,
        child: Transform.translate(
          offset: Offset(0, 20 * (1 - animation.value)),
          child: child,
        ),
      ),
      child: _buildCard(context),
    );
  }

  Widget _buildCard(BuildContext context) {
    final fileName = data['title'] ?? 'Unknown';
    final fileType = data['fileType'] ?? 'unknown';
    final fileSize = (data['fileSize'] as String?) ?? 'Unknown';
    final filePath = data['file'] ?? '';
    final status = data['status'] ?? 'pending';
    final isPdf = fileType.toString().toLowerCase() == 'pdf';

    return Padding(
      padding: EdgeInsets.only(bottom: u * 2.5),
      child: GestureDetector(
        onTap: () => controller.openDocument(
          fileType: fileType,
          fileName: fileName,
          filePath: filePath,
          fileSize: fileSize,
        ),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(u * 2.5),
            border: Border.all(color: AppColors.border, width: 1),
            boxShadow: [
              BoxShadow(
                color: AppColors.blue.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.all(u * 2.8),
            child: Row(
              children: [
                _buildFileIconBox(isPdf),
                SizedBox(width: u * 2.8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              fileName,
                              style: TextStyle(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w600,
                                fontSize: (u * 3.2).clamp(11.0, 14.0),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          SizedBox(width: u * 1.5),
                          _buildStatusBadge(status),
                        ],
                      ),
                      SizedBox(height: u * 1.2),
                      Row(
                        children: [
                          Icon(
                            Icons.schedule_rounded,
                            size: (u * 2.5).clamp(9.0, 12.0),
                            color: AppColors.textSecondary,
                          ),
                          SizedBox(width: u * 0.8),
                          Text(
                            _formatDate(data['uploadedAt']),
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: (u * 2.4).clamp(8.0, 11.0),
                            ),
                          ),
                          SizedBox(width: u * 2.5),
                          Icon(
                            Icons.data_usage_rounded,
                            size: (u * 2.5).clamp(9.0, 12.0),
                            color: AppColors.textSecondary,
                          ),
                          SizedBox(width: u * 0.8),
                          Text(
                            fileSize,
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: (u * 2.4).clamp(8.0, 11.0),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                _buildMenu(context, doc.id, filePath, fileName),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFileIconBox(bool isPdf) {
    final color = isPdf ? AppColors.red : AppColors.blue;
    return Container(
      width: (u * 10).clamp(36.0, 48.0),
      height: (u * 10).clamp(36.0, 48.0),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(u * 2),
        border: Border.all(color: color.withValues(alpha: 0.2), width: 1),
      ),
      child: Icon(
        isPdf ? Icons.picture_as_pdf_rounded : Icons.image_rounded,
        color: color,
        size: (u * 5).clamp(17.0, 24.0),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    final isApproved = status == 'approved';
    final isRejected = status == 'rejected';
    final Color c = isApproved
        ? AppColors.green
        : isRejected
        ? AppColors.red
        : AppColors.amber;
    final IconData ic = isApproved
        ? Icons.check_rounded
        : isRejected
        ? Icons.close_rounded
        : Icons.hourglass_top_rounded;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: u * 1.8, vertical: u * 0.6),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(u * 1.2),
        border: Border.all(color: c.withValues(alpha: 0.3), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(ic, color: c, size: (u * 2.2).clamp(8.0, 11.0)),
          SizedBox(width: u * 0.8),
          Text(
            status,
            style: TextStyle(
              fontSize: (u * 2.2).clamp(8.0, 10.0),
              color: c,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenu(
    BuildContext context,
    String docId,
    String filePath,
    String fileName,
  ) {
    return PopupMenuButton<String>(
      icon: Icon(
        Icons.more_vert_rounded,
        color: AppColors.textMuted,
        size: (u * 4).clamp(15.0, 19.0),
      ),
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(u * 2.5),
        side: BorderSide(color: AppColors.border),
      ),
      onSelected: (value) {
        if (value == 'delete')
          _showDeleteDialog(context, docId, filePath, fileName);
      },
      itemBuilder: (context) => [
        PopupMenuItem<String>(
          value: 'delete',
          child: Row(
            children: [
              Icon(
                Icons.delete_rounded,
                color: AppColors.red,
                size: (u * 3.8).clamp(13.0, 17.0),
              ),
              SizedBox(width: u * 2),
              Text(
                'Delete',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: (u * 3).clamp(11.0, 13.0),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showDeleteDialog(
    BuildContext context,
    String docId,
    String filePath,
    String fileName,
  ) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(u * 3),
          side: BorderSide(color: AppColors.border),
        ),
        child: Padding(
          padding: EdgeInsets.all(u * 5),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: (u * 12).clamp(42.0, 54.0),
                height: (u * 12).clamp(42.0, 54.0),
                decoration: BoxDecoration(
                  color: AppColors.red.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.red.withValues(alpha: 0.25),
                    width: 1,
                  ),
                ),
                child: Icon(
                  Icons.delete_rounded,
                  color: AppColors.red,
                  size: (u * 5.5).clamp(20.0, 28.0),
                ),
              ),
              SizedBox(height: u * 3),
              Text(
                'Delete Document?',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: (u * 3.8).clamp(13.0, 17.0),
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: u * 1.5),
              Text(
                'Are you sure you want to delete\n"$fileName"? This cannot be undone.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: (u * 2.8).clamp(10.0, 12.0),
                  height: 1.5,
                ),
              ),
              SizedBox(height: u * 4.5),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: AppColors.border, width: 1.5),
                        foregroundColor: AppColors.textSecondary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(u * 2),
                        ),
                        padding: EdgeInsets.symmetric(vertical: u * 2.5),
                      ),
                      child: Text(
                        'Cancel',
                        style: TextStyle(fontSize: (u * 3).clamp(11.0, 13.0)),
                      ),
                    ),
                  ),
                  SizedBox(width: u * 2.5),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        controller.deleteDocument(docId, filePath);
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.red,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(u * 2),
                        ),
                        padding: EdgeInsets.symmetric(vertical: u * 2.5),
                      ),
                      child: Text(
                        'Delete',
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

  String _formatDate(dynamic uploadedAt) {
    if (uploadedAt == null) return 'Unknown date';
    try {
      final dt = (uploadedAt as dynamic).toDate();
      const months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
      ];
      return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
    } catch (_) {
      return 'Unknown date';
    }
  }
}
