import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/auth_provider.dart';
import '../constants/colors.dart';
import '../constants/budget_ceilings.dart';
import '../services/firebase_service.dart';
import '../services/report_service.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final FirebaseService _firebaseService = FirebaseService();
  String _mpFilter = '';
  String _raFilter = '';
  int _selectedTab = 0;
  bool _generatingPdf = false;
  bool _generatingExcel = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    // Removed listener to avoid conflicts with manual state updates
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 900;

    return Scaffold(
      backgroundColor: const Color(0xFFF0F2F5),
      drawer: isMobile ? Drawer(child: _buildSidebar(isMobile: true)) : null,
      appBar: isMobile
          ? AppBar(
              title: Text(
                [
                  'Overview',
                  'Members of Parliament',
                  'Research Assistants',
                ][_selectedTab],
                style: const TextStyle(color: Color(0xFF0F1923)),
              ),
              backgroundColor: Colors.white,
              elevation: 1,
              iconTheme: const IconThemeData(color: Color(0xFF0F1923)),
              centerTitle: false,
              bottom: TabBar(
                controller: _tabController,
                indicatorColor: AppColors.secondary,
                labelColor: const Color(0xFF0F1923),
                unselectedLabelColor: Colors.black54,
                tabs: const [
                  Tab(text: 'Overview'),
                  Tab(text: 'MPs'),
                  Tab(text: 'RAs'),
                ],
              ),
            )
          : null,
      body: isMobile
          ? Column(
              children: [
                _buildTopBar(isMobile: true),
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildOverviewTab(),
                      _buildMPsTab(),
                      _buildRAsTab(),
                    ],
                  ),
                ),
              ],
            )
          : Row(
              children: [
                // ── Sidebar ──────────────────────────────────────────
                _buildSidebar(isMobile: false),
                // ── Main Content ─────────────────────────────────────
                Expanded(
                  child: Column(
                    children: [
                      _buildTopBar(),
                      Expanded(
                        child: TabBarView(
                          controller: _tabController,
                          children: [
                            _buildOverviewTab(),
                            _buildMPsTab(),
                            _buildRAsTab(),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  // ─── SIDEBAR ────────────────────────────────────────────────────
  Widget _buildSidebar({bool isMobile = false}) {
    final sidebarContent = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Logo area
        Container(
          padding: const EdgeInsets.fromLTRB(20, 32, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ClipOval(
                    child: Image.asset(
                      'assets/images/na_logo.png',
                      width: 42,
                      height: 42,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Parliament',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'TADA System',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // Navigation items
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Column(
            children: [
              _navItem(
                0,
                Icons.dashboard_outlined,
                Icons.dashboard,
                'Overview',
                isMobile: isMobile,
                onDrawerClose: isMobile
                    ? () => Navigator.of(context).pop()
                    : null,
              ),
              _navItem(
                1,
                Icons.people_outline,
                Icons.people,
                'Members of Parliament',
                isMobile: isMobile,
                onDrawerClose: isMobile
                    ? () => Navigator.of(context).pop()
                    : null,
              ),
              _navItem(
                2,
                Icons.person_outline,
                Icons.person,
                'Research Assistants',
                isMobile: isMobile,
                onDrawerClose: isMobile
                    ? () => Navigator.of(context).pop()
                    : null,
              ),

              const SizedBox(height: 16),
              Container(height: 1, color: Colors.white.withValues(alpha: 0.06)),
              const SizedBox(height: 16),

              // ── Generate Report ──────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text(
                  'REPORTS',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.3),
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              _reportButton(
                icon: Icons.picture_as_pdf_outlined,
                label: 'Download PDF',
                sublabel: 'Full expenditure report',
                color: const Color(0xFFE53E3E),
                loading: _generatingPdf,
                onTap: _generatePdfReport,
              ),
              const SizedBox(height: 8),
              _reportButton(
                icon: Icons.table_chart_outlined,
                label: 'Download Excel',
                sublabel: 'Data workbook (4 sheets)',
                color: const Color(0xFF2E7D32),
                loading: _generatingExcel,
                onTap: _generateExcelReport,
              ),

              if (!isMobile) const Spacer() else const SizedBox(height: 20),

              Container(height: 1, color: Colors.white.withValues(alpha: 0.06)),

              // Admin info + logout
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.4),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.admin_panel_settings,
                            color: AppColors.secondary,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Administrator',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                'Parliament IT',
                                style: TextStyle(
                                  color: Colors.white38,
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    InkWell(
                      onTap: () => _confirmLogout(context),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.08),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.logout,
                              color: Colors.white.withValues(alpha: 0.5),
                              size: 14,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Sign Out',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.5),
                                fontSize: 12,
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
          ),
        ),
      ],
    );

    return Container(
      width: isMobile ? null : 220,
      height: double.infinity,
      decoration: const BoxDecoration(
        color: Color(0xFF0F1923),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 12,
            offset: Offset(3, 0),
          ),
        ],
      ),
      child: SingleChildScrollView(child: sidebarContent),
    );
  }

  Widget _navItem(
    int index,
    IconData icon,
    IconData activeIcon,
    String label, {
    bool isMobile = false,
    VoidCallback? onDrawerClose,
  }) {
    final isSelected = _selectedTab == index;
    return InkWell(
      onTap: () {
        setState(() => _selectedTab = index);
        _tabController.index = index;
        if (isMobile && onDrawerClose != null) {
          onDrawerClose(); // Close the drawer on mobile
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.secondary.withValues(alpha: 0.12)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected
                ? AppColors.secondary.withValues(alpha: 0.3)
                : Colors.transparent,
          ),
        ),
        child: Row(
          children: [
            Icon(
              isSelected ? activeIcon : icon,
              color: isSelected ? AppColors.secondary : Colors.white38,
              size: 18,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.white54,
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (isSelected)
              Container(
                width: 4,
                height: 4,
                decoration: const BoxDecoration(
                  color: AppColors.secondary,
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ─── REPORT BUTTON ──────────────────────────────────────────────
  Widget _reportButton({
    required IconData icon,
    required String label,
    required String sublabel,
    required Color color,
    required bool loading,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: loading ? null : onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            loading
                ? SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      color: color,
                      strokeWidth: 2,
                    ),
                  )
                : Icon(icon, color: color, size: 16),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      color: color,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    sublabel,
                    style: const TextStyle(color: Colors.white38, fontSize: 9),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── REPORT GENERATION ──────────────────────────────────────────
  Future<void> _generatePdfReport() async {
    setState(() => _generatingPdf = true);
    try {
      // Fetch live data from Firestore
      final mpSnap = await FirebaseFirestore.instance
          .collection('members')
          .get();
      final raSnap = await FirebaseFirestore.instance.collection('ras').get();
      final clSnap = await FirebaseFirestore.instance
          .collection('claims')
          .get();
      final mpData = mpSnap.docs
          .map(
            (d) => {
              'name': d['name'],
              'constituency': d['constituency'],
              'taDAUsed': (d['taDAUsed'] ?? 0.0).toDouble(),
              'heUsed': (d['heUsed'] ?? 0.0).toDouble(),
            },
          )
          .toList();
      final raData = raSnap.docs
          .map(
            (d) => {
              'name': d['name'],
              'assignedMpName': d['assignedMpName'],
              'constituency': d['constituency'],
              'taDAUsed': (d['taDAUsed'] ?? 0.0).toDouble(),
            },
          )
          .toList();
      final claims = clSnap.docs.map((d) => d.data()).toList();

      final bytes = await ReportService.generatePDF(
        mpData: mpData,
        raData: raData,
        claims: claims,
      );
      final now = DateTime.now();
      final fname =
          'Parliament_TADA_Report_${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}.pdf';
      await ReportService.downloadPDF(bytes, fname);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white, size: 18),
                const SizedBox(width: 8),
                Text('PDF report downloaded: $fname'),
              ],
            ),
            backgroundColor: const Color(0xFF2E7D32),
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.all(16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to generate PDF: $e'),
            backgroundColor: Colors.red.shade700,
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.all(16),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _generatingPdf = false);
    }
  }

  Future<void> _generateExcelReport() async {
    setState(() => _generatingExcel = true);
    try {
      final mpSnap = await FirebaseFirestore.instance
          .collection('members')
          .get();
      final raSnap = await FirebaseFirestore.instance.collection('ras').get();
      final clSnap = await FirebaseFirestore.instance
          .collection('claims')
          .get();
      final mpData = mpSnap.docs
          .map(
            (d) => {
              'name': d['name'],
              'constituency': d['constituency'],
              'taDAUsed': (d['taDAUsed'] ?? 0.0).toDouble(),
              'heUsed': (d['heUsed'] ?? 0.0).toDouble(),
            },
          )
          .toList();
      final raData = raSnap.docs
          .map(
            (d) => {
              'name': d['name'],
              'assignedMpName': d['assignedMpName'],
              'constituency': d['constituency'],
              'taDAUsed': (d['taDAUsed'] ?? 0.0).toDouble(),
            },
          )
          .toList();
      final claims = clSnap.docs.map((d) => d.data()).toList();

      final bytes = await ReportService.generateExcel(
        mpData: mpData,
        raData: raData,
        claims: claims,
      );
      final now = DateTime.now();
      final fname =
          'Parliament_TADA_Report_${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}.xlsx';
      await ReportService.downloadExcel(bytes, fname);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white, size: 18),
                const SizedBox(width: 8),
                Text('Excel report downloaded: $fname'),
              ],
            ),
            backgroundColor: const Color(0xFF2E7D32),
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.all(16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to generate Excel: $e'),
            backgroundColor: Colors.red.shade700,
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.all(16),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _generatingExcel = false);
    }
  }

  // ─── TOP BAR ────────────────────────────────────────────────────
  Widget _buildTopBar({bool isMobile = false}) {
    final tabs = ['Overview', 'Members of Parliament', 'Research Assistants'];
    final titleSection = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          tabs[_selectedTab],
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Color(0xFF0F1923),
            letterSpacing: -0.3,
          ),
        ),
        Text(
          _tabSubtitle(_selectedTab),
          style: const TextStyle(fontSize: 12, color: AppColors.textLight),
        ),
      ],
    );

    final dateChip = Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F2F5),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.calendar_today_outlined,
            size: 14,
            color: AppColors.textLight,
          ),
          const SizedBox(width: 6),
          Text(
            _todayFormatted(),
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textLight,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: isMobile
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [titleSection, const SizedBox(height: 12), dateChip],
            )
          : Row(
              children: [
                Flexible(child: titleSection),
                const SizedBox(width: 16),
                dateChip,
              ],
            ),
    );
  }

  String _tabSubtitle(int i) {
    switch (i) {
      case 0:
        return 'Real-time budget utilisation across all MPs and RAs';
      case 1:
        return 'Individual MP expenditure tracking and claim history';
      case 2:
        return 'RA TA/DA usage and claim submissions';
      default:
        return '';
    }
  }

  String _todayFormatted() {
    final now = DateTime.now();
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
    return '${now.day} ${months[now.month - 1]} ${now.year}';
  }

  // ─── OVERVIEW TAB ───────────────────────────────────────────────
  Widget _buildOverviewTab() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('claims').snapshots(),
      builder: (context, snapshot) {
        double mpTADAUsed = 0;
        double raTADAUsed = 0;
        double mpHEUsed = 0;
        List<Map<String, dynamic>> allClaims = [];

        if (snapshot.hasData) {
          for (var doc in snapshot.data!.docs) {
            final data = doc.data() as Map<String, dynamic>;
            final type = data['claimType'] ?? '';
            final amount = (data['amount'] ?? 0).toDouble();
            if (type == 'MP_TADA') mpTADAUsed += amount;
            if (type == 'RA_TADA') raTADAUsed += amount;
            if (type == 'MP_HE') mpHEUsed += amount;
            allClaims.add({...data, 'id': doc.id});
          }
          allClaims.sort((a, b) {
            final aDate = a['createdAt'];
            final bDate = b['createdAt'];
            if (aDate == null || bDate == null) return 0;
            return (bDate as Timestamp).compareTo(aDate as Timestamp);
          });
        }

        final totalBudget =
            BudgetCeilings.totalMpTADA +
            BudgetCeilings.totalRaTADA +
            BudgetCeilings.totalMpHE;
        final totalUsed = mpTADAUsed + raTADAUsed + mpHEUsed;

        final width = MediaQuery.of(context).size.width;
        final isMobile = width < 900;
        final double cardWidth = isMobile ? width - 48 : 260;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── KPI Row ──────────────────────────────────────
              Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  SizedBox(
                    width: cardWidth,
                    child: _kpiCard(
                      'Total Budget',
                      'Nu ${_fmt(totalBudget)}',
                      Icons.account_balance_wallet_outlined,
                      AppColors.primary,
                      null,
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: _kpiCard(
                      'Total Disbursed',
                      'Nu ${_fmt(totalUsed)}',
                      Icons.trending_up,
                      AppColors.warning,
                      '${(totalUsed / totalBudget * 100).toStringAsFixed(1)}% used',
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: _kpiCard(
                      'Remaining',
                      'Nu ${_fmt(totalBudget - totalUsed)}',
                      Icons.savings_outlined,
                      AppColors.success,
                      null,
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: _kpiCard(
                      'Total Claims',
                      '${allClaims.length}',
                      Icons.receipt_long_outlined,
                      const Color(0xFF7B2D8B),
                      'submissions',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // ── Budget Cards ─────────────────────────────────
              Text(
                'Budget Allocation & Usage',
                style: TextStyle(
                  fontSize: isMobile ? 17 : 15,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0F1923),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  SizedBox(
                    width: isMobile ? double.infinity : 340,
                    child: _buildBudgetCard(
                      'MP TA/DA',
                      mpTADAUsed,
                      BudgetCeilings.totalMpTADA,
                      '35 MPs · Nu 180,000 each',
                      Icons.flight_takeoff,
                      AppColors.primary,
                    ),
                  ),
                  SizedBox(
                    width: isMobile ? double.infinity : 340,
                    child: _buildBudgetCard(
                      'RA TA/DA',
                      raTADAUsed,
                      BudgetCeilings.totalRaTADA,
                      '35 RAs · Nu 75,771 each',
                      Icons.directions_walk,
                      AppColors.success,
                    ),
                  ),
                  SizedBox(
                    width: isMobile ? double.infinity : 340,
                    child: _buildBudgetCard(
                      'MP H&E',
                      mpHEUsed,
                      BudgetCeilings.totalMpHE,
                      '35 MPs · Nu 160,000 each',
                      Icons.restaurant,
                      const Color(0xFF7B2D8B),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),

              // ── Recent Claims ─────────────────────────────────
              Row(
                children: [
                  Text(
                    'Recent Claims',
                    style: TextStyle(
                      fontSize: isMobile ? 17 : 15,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF0F1923),
                    ),
                  ),
                  const SizedBox(width: 10),
                  _pill('${allClaims.length} total', AppColors.primary),
                ],
              ),
              const SizedBox(height: 12),
              if (allClaims.isEmpty)
                _emptyState('No claims submitted yet', Icons.inbox_outlined)
              else
                ...allClaims.map((claim) => _buildClaimCard(claim)),
            ],
          ),
        );
      },
    );
  }

  Widget _kpiCard(
    String label,
    String value,
    IconData icon,
    Color color,
    String? sub,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textLight,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(icon, color: color, size: 16),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: color,
              letterSpacing: -0.5,
            ),
          ),
          if (sub != null) ...[
            const SizedBox(height: 4),
            Text(
              sub,
              style: const TextStyle(fontSize: 11, color: AppColors.textLight),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBudgetCard(
    String title,
    double used,
    double total,
    String subtitle,
    IconData icon,
    Color accent,
  ) {
    final percent = total > 0 ? used / total : 0.0;
    final remaining = total - used;
    Color barColor = accent;
    if (percent > 0.9) {
      barColor = AppColors.danger;
    } else if (percent > 0.7) {
      barColor = AppColors.warning;
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: accent, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF0F1923),
                      ),
                    ),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppColors.textLight,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${(percent * 100).toStringAsFixed(1)}%',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: barColor,
                  letterSpacing: -0.5,
                ),
              ),
              Text(
                'of Nu ${_fmt(total)}',
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textLight,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: percent.clamp(0.0, 1.0),
              backgroundColor: const Color(0xFFF0F2F5),
              valueColor: AlwaysStoppedAnimation<Color>(barColor),
              minHeight: 6,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _miniStat('Used', 'Nu ${_fmt(used)}', AppColors.textDark),
              _miniStat('Remaining', 'Nu ${_fmt(remaining)}', barColor),
            ],
          ),
        ],
      ),
    );
  }

  Widget _miniStat(String label, String value, Color valueColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            color: AppColors.textLight,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: valueColor,
          ),
        ),
      ],
    );
  }

  // ─── CLAIM CARD ─────────────────────────────────────────────────
  Widget _buildClaimCard(Map<String, dynamic> claim) {
    final type = claim['claimType'] ?? '';
    final amount = (claim['amount'] ?? 0).toDouble();
    final destination = claim['destination'] ?? '—';
    final purpose = claim['purpose'] ?? '—';
    final raName = claim['raName'] ?? '—';
    final mpName = claim['mpName'] ?? '—';
    final docs = List<String>.from(claim['documentURLs'] ?? []);
    final createdAt = claim['createdAt'] as Timestamp?;

    Color typeColor;
    String typeLabel;
    IconData typeIcon;
    switch (type) {
      case 'MP_TADA':
        typeColor = AppColors.primary;
        typeLabel = 'MP TA/DA';
        typeIcon = Icons.flight_takeoff;
        break;
      case 'RA_TADA':
        typeColor = AppColors.success;
        typeLabel = 'RA TA/DA';
        typeIcon = Icons.directions_walk;
        break;
      case 'MP_HE':
        typeColor = const Color(0xFF7B2D8B);
        typeLabel = 'MP H&E';
        typeIcon = Icons.restaurant;
        break;
      default:
        typeColor = AppColors.textLight;
        typeLabel = type;
        typeIcon = Icons.receipt;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border(left: BorderSide(color: typeColor, width: 3)),
        boxShadow: [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: typeColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(typeIcon, color: typeColor, size: 18),
        ),
        title: Row(
          children: [
            _pill(typeLabel, typeColor),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                destination,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF0F1923),
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 3),
          child: Row(
            children: [
              Icon(Icons.person_outline, size: 12, color: AppColors.textLight),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  '$raName → $mpName',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textLight,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Nu ${_fmt(amount)}',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: typeColor,
                ),
              ),
            ],
          ),
        ),
        children: [
          Divider(color: const Color(0xFFF0F2F5), thickness: 1),
          const SizedBox(height: 8),
          Wrap(
            spacing: 24,
            runSpacing: 8,
            children: [
              _detailItem('Purpose', purpose),
              _detailItem(
                'Submitted',
                createdAt != null ? _formatDate(createdAt.toDate()) : '—',
              ),
              _detailItem('Amount', 'Nu ${_fmt(amount)}'),
            ],
          ),
          if (docs.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Text(
              'Documents',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppColors.textLight,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: docs.map((url) => _buildDocChip(url)).toList(),
            ),
          ] else ...[
            const SizedBox(height: 8),
            const Text(
              'No documents attached',
              style: TextStyle(fontSize: 11, color: AppColors.textLight),
            ),
          ],
        ],
      ),
    );
  }

  // ─── MPs TAB ────────────────────────────────────────────────────
  Widget _buildMPsTab() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firebaseService.getMembersStream(),
      builder: (context, mpSnapshot) {
        if (mpSnapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!mpSnapshot.hasData || mpSnapshot.data!.docs.isEmpty) {
          return _emptyState('No MP data available yet', Icons.people_outline);
        }

        return StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('claims')
              .where('claimType', whereIn: ['MP_TADA', 'MP_HE'])
              .snapshots(),
          builder: (context, claimSnapshot) {
            Map<String, List<Map<String, dynamic>>> claimsByMp = {};
            if (claimSnapshot.hasData) {
              for (var doc in claimSnapshot.data!.docs) {
                final data = doc.data() as Map<String, dynamic>;
                final mpId = data['mpId'] ?? '';
                claimsByMp.putIfAbsent(mpId, () => []);
                claimsByMp[mpId]!.add({...data, 'id': doc.id});
              }
            }

            final docs = mpSnapshot.data!.docs;
            final filtered = _mpFilter.isEmpty
                ? docs
                : docs.where((d) {
                    final data = d.data() as Map<String, dynamic>;
                    return (data['name'] ?? '')
                            .toString()
                            .toLowerCase()
                            .contains(_mpFilter.toLowerCase()) ||
                        (data['constituency'] ?? '')
                            .toString()
                            .toLowerCase()
                            .contains(_mpFilter.toLowerCase());
                  }).toList();

            final width = MediaQuery.of(context).size.width;
            final isMobile = width < 900;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Search + count row
                  Wrap(
                    spacing: 16,
                    runSpacing: 12,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _pill('${filtered.length} MPs', AppColors.primary),
                      SizedBox(
                        width: isMobile ? width - 48 : 260,
                        child: TextField(
                          decoration: InputDecoration(
                            hintText: 'Search by name or constituency...',
                            hintStyle: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textLight,
                            ),
                            prefixIcon: const Icon(
                              Icons.search,
                              size: 18,
                              color: AppColors.textLight,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(
                                color: Color(0xFFE0E0E0),
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(
                                color: Color(0xFFE0E0E0),
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(
                                color: AppColors.primary,
                                width: 1.5,
                              ),
                            ),
                          ),
                          style: const TextStyle(fontSize: 13),
                          onChanged: (v) => setState(() => _mpFilter = v),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ...filtered.map((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    final mpId = doc.id;
                    final taDAUsed = (data['taDAUsed'] ?? 0).toDouble();
                    final heUsed = (data['heUsed'] ?? 0).toDouble();
                    final claims = claimsByMp[mpId] ?? [];
                    claims.sort((a, b) {
                      final aDate = a['createdAt'];
                      final bDate = b['createdAt'];
                      if (aDate == null || bDate == null) return 0;
                      return (bDate as Timestamp).compareTo(aDate as Timestamp);
                    });
                    return _buildMPCard(data, mpId, taDAUsed, heUsed, claims);
                  }),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildMPCard(
    Map<String, dynamic> data,
    String mpId,
    double taDAUsed,
    double heUsed,
    List<Map<String, dynamic>> claims,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        leading: _avatar((data['name'] ?? 'M'), AppColors.primary),
        title: Text(
          data['name'] ?? '—',
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: Color(0xFF0F1923),
          ),
        ),
        subtitle: Row(
          children: [
            const Icon(
              Icons.location_on_outlined,
              size: 11,
              color: AppColors.textLight,
            ),
            const SizedBox(width: 3),
            Flexible(
              child: Text(
                data['constituency'] ?? '—',
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textLight,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _pill('${claims.length}', AppColors.primary),
            const SizedBox(width: 4),
            const Icon(Icons.expand_more, color: AppColors.textLight, size: 20),
          ],
        ),
        children: [
          Divider(color: const Color(0xFFF0F2F5), thickness: 1),
          const SizedBox(height: 12),
          // Budget Overview
          const Text(
            'Budget Overview',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Color(0xFF0F1923),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _buildMiniBudgetCard(
                  'TADA Remaining',
                  BudgetCeilings.mpTADA - taDAUsed,
                  Icons.flight_takeoff,
                  AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildMiniBudgetCard(
                  'H&E Remaining',
                  BudgetCeilings.mpHE - heUsed,
                  Icons.restaurant,
                  const Color(0xFF7B2D8B),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Text(
                'TADA Claims',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF0F1923),
                ),
              ),
              const SizedBox(width: 8),
              _pill('${claims.length}', AppColors.primary),
            ],
          ),
          const SizedBox(height: 8),
          if (claims.isEmpty)
            const Text(
              'No claims submitted yet.',
              style: TextStyle(fontSize: 12, color: AppColors.textLight),
            )
          else
            ...claims.map((c) => _buildSubClaimRow(c)),
        ],
      ),
    );
  }

  // ─── RAs TAB ────────────────────────────────────────────────────
  Widget _buildRAsTab() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firebaseService.getRAsStream(),
      builder: (context, raSnapshot) {
        if (raSnapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!raSnapshot.hasData || raSnapshot.data!.docs.isEmpty) {
          return _emptyState('No RA data available yet', Icons.person_outline);
        }

        return StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('claims')
              .where('claimType', isEqualTo: 'RA_TADA')
              .snapshots(),
          builder: (context, claimSnapshot) {
            Map<String, List<Map<String, dynamic>>> claimsByRa = {};
            if (claimSnapshot.hasData) {
              for (var doc in claimSnapshot.data!.docs) {
                final data = doc.data() as Map<String, dynamic>;
                final raId = data['raId'] ?? '';
                claimsByRa.putIfAbsent(raId, () => []);
                claimsByRa[raId]!.add({...data, 'id': doc.id});
              }
            }

            final docs = raSnapshot.data!.docs;
            final filtered = _raFilter.isEmpty
                ? docs
                : docs.where((d) {
                    final data = d.data() as Map<String, dynamic>;
                    return (data['name'] ?? '')
                            .toString()
                            .toLowerCase()
                            .contains(_raFilter.toLowerCase()) ||
                        (data['assignedMpName'] ?? '')
                            .toString()
                            .toLowerCase()
                            .contains(_raFilter.toLowerCase());
                  }).toList();

            final width = MediaQuery.of(context).size.width;
            final isMobile = width < 900;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 16,
                    runSpacing: 12,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _pill('${filtered.length} RAs', AppColors.success),
                      SizedBox(
                        width: isMobile ? width - 48 : 260,
                        child: TextField(
                          decoration: InputDecoration(
                            hintText: 'Search by name or MP...',
                            hintStyle: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textLight,
                            ),
                            prefixIcon: const Icon(
                              Icons.search,
                              size: 18,
                              color: AppColors.textLight,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(
                                color: Color(0xFFE0E0E0),
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(
                                color: Color(0xFFE0E0E0),
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(
                                color: AppColors.success,
                                width: 1.5,
                              ),
                            ),
                          ),
                          style: const TextStyle(fontSize: 13),
                          onChanged: (v) => setState(() => _raFilter = v),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ...filtered.map((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    final raId = doc.id;
                    final taDAUsed = (data['taDAUsed'] ?? 0).toDouble();
                    final claims = claimsByRa[raId] ?? [];
                    claims.sort((a, b) {
                      final aDate = a['createdAt'];
                      final bDate = b['createdAt'];
                      if (aDate == null || bDate == null) return 0;
                      return (bDate as Timestamp).compareTo(aDate as Timestamp);
                    });
                    return _buildRACard(data, raId, taDAUsed, claims);
                  }),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildRACard(
    Map<String, dynamic> data,
    String raId,
    double taDAUsed,
    List<Map<String, dynamic>> claims,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        leading: _avatar((data['name'] ?? 'R'), AppColors.success),
        title: Text(
          data['name'] ?? '—',
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: Color(0xFF0F1923),
          ),
        ),
        subtitle: Row(
          children: [
            const Icon(
              Icons.person_outline,
              size: 11,
              color: AppColors.textLight,
            ),
            const SizedBox(width: 3),
            Expanded(
              child: Text(
                '${data['assignedMpName'] ?? '—'} · ${data['constituency'] ?? '—'}',
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textLight,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _pill('${claims.length}', AppColors.success),
            const SizedBox(width: 4),
            const Icon(Icons.expand_more, color: AppColors.textLight, size: 20),
          ],
        ),
        children: [
          Divider(color: const Color(0xFFF0F2F5), thickness: 1),
          const SizedBox(height: 12),
          // Budget Overview
          const Text(
            'Budget Overview',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Color(0xFF0F1923),
            ),
          ),
          const SizedBox(height: 8),
          _buildMiniBudgetCard(
            'TADA Remaining',
            BudgetCeilings.raTADA - taDAUsed,
            Icons.directions_walk,
            AppColors.success,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Text(
                'TADA Claims',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF0F1923),
                ),
              ),
              const SizedBox(width: 8),
              _pill('${claims.length}', AppColors.success),
            ],
          ),
          const SizedBox(height: 8),
          if (claims.isEmpty)
            const Text(
              'No claims submitted yet.',
              style: TextStyle(fontSize: 12, color: AppColors.textLight),
            )
          else
            ...claims.map((c) => _buildSubClaimRow(c)),
        ],
      ),
    );
  }

  // ─── SUB CLAIM ROW ───────────────────────────────────────────────
  Widget _buildSubClaimRow(Map<String, dynamic> claim) {
    final type = claim['claimType'] ?? '';
    final amount = (claim['amount'] ?? 0).toDouble();
    final destination = claim['destination'] ?? '—';
    final purpose = claim['purpose'] ?? '—';
    final docs = List<String>.from(claim['documentURLs'] ?? []);
    final createdAt = claim['createdAt'] as Timestamp?;

    Color typeColor;
    String typeLabel;
    switch (type) {
      case 'MP_TADA':
        typeColor = AppColors.primary;
        typeLabel = 'MP TA/DA';
        break;
      case 'RA_TADA':
        typeColor = AppColors.success;
        typeLabel = 'RA TA/DA';
        break;
      case 'MP_HE':
        typeColor = const Color(0xFF7B2D8B);
        typeLabel = 'MP H&E';
        break;
      default:
        typeColor = AppColors.textLight;
        typeLabel = type;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FB),
        borderRadius: BorderRadius.circular(8),
        border: Border(left: BorderSide(color: typeColor, width: 2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _pill(typeLabel, typeColor),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  destination,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF0F1923),
                  ),
                ),
              ),
              Text(
                'Nu ${_fmt(amount)}',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: typeColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 16,
            children: [
              _inlineDetail('Purpose', purpose),
              if (createdAt != null)
                _inlineDetail('Submitted', _formatDate(createdAt.toDate())),
            ],
          ),
          if (docs.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: docs.map((url) => _buildDocChip(url)).toList(),
            ),
          ] else ...[
            const SizedBox(height: 4),
            const Text(
              'No documents attached',
              style: TextStyle(fontSize: 11, color: AppColors.textLight),
            ),
          ],
        ],
      ),
    );
  }

  // ─── SHARED WIDGETS ──────────────────────────────────────────────
  Widget _avatar(String name, Color color) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(
        child: Text(
          name.substring(0, 1).toUpperCase(),
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.w800,
            fontSize: 16,
          ),
        ),
      ),
    );
  }

  Widget _pill(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          color: color,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _buildMiniBudgetCard(
    String title,
    double remaining,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: color),
              const SizedBox(width: 6),
              Text(
                title,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Nu ${_fmt(remaining)}',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Color(0xFF0F1923),
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            color: AppColors.textLight,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFF0F1923),
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _inlineDetail(String label, String value) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$label: ',
          style: const TextStyle(fontSize: 11, color: AppColors.textLight),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 11,
            color: Color(0xFF0F1923),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildDocChip(String url) {
    final fileName = url.split('/').last.split('?').first;
    final ext = fileName.split('.').last.toLowerCase();
    IconData icon;
    Color color;
    switch (ext) {
      case 'pdf':
        icon = Icons.picture_as_pdf;
        color = Colors.red;
        break;
      case 'jpg':
      case 'jpeg':
      case 'png':
        icon = Icons.image;
        color = Colors.blue;
        break;
      case 'docx':
      case 'doc':
        icon = Icons.description;
        color = Colors.indigo;
        break;
      case 'xlsx':
      case 'xls':
        icon = Icons.table_chart;
        color = Colors.green;
        break;
      default:
        icon = Icons.attach_file;
        color = AppColors.textLight;
    }
    return InkWell(
      onTap: () => _openDocument(url, ext),
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: color.withValues(alpha: 0.25)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 5),
            Text(
              _truncateFileName(fileName),
              style: TextStyle(
                fontSize: 11,
                color: color,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.open_in_new,
              size: 10,
              color: color.withValues(alpha: 0.6),
            ),
          ],
        ),
      ),
    );
  }

  Widget _emptyState(String message, IconData icon) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 48, color: AppColors.divider),
          const SizedBox(height: 12),
          Text(
            message,
            style: const TextStyle(fontSize: 14, color: AppColors.textLight),
          ),
        ],
      ),
    );
  }

  Future<void> _openDocument(String url, String ext) async {
    String finalUrl = url;
    if (ext == 'docx' || ext == 'doc' || ext == 'xlsx' || ext == 'xls') {
      finalUrl =
          'https://docs.google.com/viewer?url=${Uri.encodeComponent(url)}&embedded=false';
    }
    final uri = Uri.parse(finalUrl);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  String _truncateFileName(String name) {
    if (name.length > 20) return '${name.substring(0, 17)}...';
    return name;
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Text(
          'Sign Out',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        content: const Text(
          'Are you sure you want to sign out of the admin panel?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await context.read<AuthProvider>().logout();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0F1923),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              'Sign Out',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  String _fmt(double n) {
    return n
        .toStringAsFixed(0)
        .replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (m) => '${m[1]},',
        );
  }

  String _formatDate(DateTime d) {
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
  }
}
