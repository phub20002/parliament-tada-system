import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/budget_provider.dart';
import '../constants/colors.dart';
import '../constants/budget_ceilings.dart';
import '../widgets/visit_form.dart';
import '../widgets/claim_history_table.dart';

class RADashboardScreen extends StatefulWidget {
  const RADashboardScreen({super.key});

  @override
  State<RADashboardScreen> createState() => _RADashboardScreenState();
}

class _RADashboardScreenState extends State<RADashboardScreen> {
  int _selectedIndex = 0;
  bool _budgetInitialized = false;
  bool _sidebarCollapsed = false;

  final List<_NavItem> _navItems = [
    _NavItem(icon: Icons.dashboard_outlined, label: 'Dashboard'),
    _NavItem(icon: Icons.add_circle_outline, label: 'New Claim'),
    _NavItem(icon: Icons.history, label: 'Claim History'),
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_budgetInitialized) {
      final auth = context.read<AuthProvider>();
      if (auth.raId != null && auth.mpId != null) {
        context.read<BudgetProvider>().listenToRA(auth.raId!, auth.mpId!);
        _budgetInitialized = true;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final budget = context.watch<BudgetProvider>();
    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 900;

    return Scaffold(
      backgroundColor: AppColors.background,
      drawer: isMobile
          ? Drawer(child: _buildSidebar(auth, isMobile: true))
          : null,
      appBar: isMobile
          ? AppBar(
              title: Text(
                _navItems[_selectedIndex].label,
                style: const TextStyle(color: AppColors.primary),
              ),
              backgroundColor: Colors.white,
              elevation: 1,
              iconTheme: const IconThemeData(color: AppColors.primary),
              centerTitle: false,
            )
          : null,
      body: isMobile
          ? Column(
              children: [
                _buildTopBar(auth, budget, isMobile: true),
                Expanded(child: _buildPage(auth, budget)),
              ],
            )
          : Row(
              children: [
                // ── DARK SIDEBAR ──────────────────────────────────────
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  width: _sidebarCollapsed ? 70 : 240,
                  child: _buildSidebar(auth),
                ),

                // ── MAIN CONTENT ──────────────────────────────────────
                Expanded(
                  child: Column(
                    children: [
                      _buildTopBar(auth, budget),
                      Expanded(child: _buildPage(auth, budget)),
                    ],
                  ),
                ),
              ],
            ),
      bottomNavigationBar: isMobile
          ? BottomNavigationBar(
              currentIndex: _selectedIndex,
              onTap: (index) => setState(() => _selectedIndex = index),
              type: BottomNavigationBarType.fixed,
              selectedItemColor: AppColors.primary,
              unselectedItemColor: Colors.black54,
              items: _navItems
                  .map(
                    (item) => BottomNavigationBarItem(
                      icon: Icon(item.icon),
                      label: item.label,
                    ),
                  )
                  .toList(),
            )
          : null,
    );
  }

  // ── SIDEBAR ───────────────────────────────────────────────────
  Widget _buildSidebar(AuthProvider auth, {bool isMobile = false}) {
    return Container(
      width: isMobile ? null : null,
      decoration: const BoxDecoration(
        color: Color(0xFF0D1B2A),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 10,
            offset: Offset(2, 0),
          ),
        ],
      ),
      child: Column(
        children: [
          // Logo area
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: _sidebarCollapsed ? 10 : 16,
              vertical: 24,
            ),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Colors.white12, width: 1),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ClipOval(
                  child: Image.asset(
                    'assets/images/na_logo.png',
                    width: 42,
                    height: 42,
                    fit: BoxFit.cover,
                  ),
                ),
                if (!_sidebarCollapsed) ...[
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Parliament',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'of Bhutan',
                          style: TextStyle(color: Colors.white60, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),

          // RA Info card
          if (!_sidebarCollapsed) ...[
            Container(
              margin: const EdgeInsets.all(12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 18,
                        backgroundColor: AppColors.secondary,
                        child: Text(
                          (auth.fullName ?? 'R').substring(0, 1).toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              auth.fullName ?? '—',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              'ID: ${auth.employeeId ?? '—'}',
                              style: const TextStyle(
                                color: Colors.white54,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const Divider(color: Colors.white12),
                  const SizedBox(height: 6),
                  _sidebarInfoRow(
                    Icons.how_to_vote,
                    auth.assignedMpName ?? '—',
                  ),
                  const SizedBox(height: 4),
                  _sidebarInfoRow(
                    Icons.location_on_outlined,
                    auth.constituency ?? '—',
                  ),
                ],
              ),
            ),
          ],

          if (_sidebarCollapsed) const SizedBox(height: 12),

          // Nav items
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              child: Column(
                children: _navItems.asMap().entries.map((e) {
                  final selected = _selectedIndex == e.key;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: InkWell(
                      onTap: () => setState(() => _selectedIndex = e.key),
                      borderRadius: BorderRadius.circular(8),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: EdgeInsets.symmetric(
                          horizontal: _sidebarCollapsed ? 16 : 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.secondary.withValues(alpha: 0.15)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: selected
                                ? AppColors.secondary.withValues(alpha: 0.4)
                                : Colors.transparent,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: _sidebarCollapsed
                              ? MainAxisAlignment.center
                              : MainAxisAlignment.start,
                          children: [
                            Icon(
                              e.value.icon,
                              color: selected
                                  ? AppColors.secondary
                                  : Colors.white54,
                              size: 20,
                            ),
                            if (!_sidebarCollapsed) ...[
                              const SizedBox(width: 12),
                              Text(
                                e.value.label,
                                style: TextStyle(
                                  color: selected
                                      ? AppColors.secondary
                                      : Colors.white70,
                                  fontSize: 13,
                                  fontWeight: selected
                                      ? FontWeight.w600
                                      : FontWeight.normal,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

          // Logout
          Container(
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: Colors.white12)),
            ),
            child: InkWell(
              onTap: () => _confirmLogout(context),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
                child: Row(
                  mainAxisAlignment: _sidebarCollapsed
                      ? MainAxisAlignment.center
                      : MainAxisAlignment.start,
                  children: [
                    const Icon(Icons.logout, color: Colors.white38, size: 18),
                    if (!_sidebarCollapsed) ...[
                      const SizedBox(width: 12),
                      const Text(
                        'Logout',
                        style: TextStyle(color: Colors.white38, fontSize: 13),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sidebarInfoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 12, color: AppColors.secondary),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(color: Colors.white60, fontSize: 11),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  // ── TOP BAR ───────────────────────────────────────────────────
  Widget _buildTopBar(
    AuthProvider auth,
    BudgetProvider budget, {
    bool isMobile = false,
  }) {
    final titleSection = Text(
      _navItems[_selectedIndex].label,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: AppColors.primary,
      ),
    );

    final pills = [
      _budgetPill(
        'MP TA/DA',
        BudgetCeilings.mpTADA - budget.mpTADAUsed,
        budget.mpTADAPercent,
      ),
      _budgetPill(
        'RA TA/DA',
        BudgetCeilings.raTADA - budget.raTADAUsed,
        budget.raTADAPercent,
      ),
      _budgetPill(
        'MP H&E',
        BudgetCeilings.mpHE - budget.mpHEUsed,
        budget.mpHEPercent,
      ),
    ];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: isMobile
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                titleSection,
                const SizedBox(height: 12),
                Wrap(spacing: 8, runSpacing: 8, children: pills),
              ],
            )
          : Row(
              children: [
                IconButton(
                  icon: Icon(
                    _sidebarCollapsed ? Icons.menu_open : Icons.menu,
                    color: AppColors.primary,
                  ),
                  onPressed: () =>
                      setState(() => _sidebarCollapsed = !_sidebarCollapsed),
                ),
                const SizedBox(width: 8),
                titleSection,
                const Spacer(),
                Flexible(child: pills[0]),
                const SizedBox(width: 6),
                Flexible(child: pills[1]),
                const SizedBox(width: 6),
                Flexible(child: pills[2]),
              ],
            ),
    );
  }

  Widget _budgetPill(String label, double remaining, double percent) {
    Color color = AppColors.success;
    if (percent > 0.9) {
      color = AppColors.danger;
    } else if (percent > 0.7) {
      color = AppColors.warning;
      }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
              Text(
                'Nu ${_fmt(remaining)}',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── PAGES ─────────────────────────────────────────────────────
  Widget _buildPage(AuthProvider auth, BudgetProvider budget) {
    switch (_selectedIndex) {
      case 0:
        return _buildDashboardPage(auth, budget);
      case 1:
        return _buildNewClaimPage(auth);
      case 2:
        return _buildHistoryPage(auth);
      default:
        return _buildDashboardPage(auth, budget);
    }
  }

  // ── DASHBOARD PAGE ────────────────────────────────────────────
  Widget _buildDashboardPage(AuthProvider auth, BudgetProvider budget) {
    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 900;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Welcome banner
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0D1B2A), Color(0xFF1A3A6B)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: AppColors.secondary.withValues(alpha: 0.3),
                  child: Text(
                    (auth.fullName ?? 'R').substring(0, 1).toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 24,
                    ),
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Welcome, ${auth.fullName ?? ''}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Research Assistant  •  ${auth.constituency ?? ''}',
                        style: const TextStyle(
                          color: Colors.white60,
                          fontSize: 12,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Assigned MP: ${auth.assignedMpName ?? ''}',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.secondary.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AppColors.secondary.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Text(
                    'ID: ${auth.employeeId ?? '—'}',
                    style: const TextStyle(
                      color: AppColors.secondary,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Budget cards
          Text(
            'Budget Overview',
            style: TextStyle(
              fontSize: isMobile ? 18 : 16,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              SizedBox(
                width: isMobile ? double.infinity : 300,
                child: _buildBudgetCard(
                  'MP TA/DA',
                  budget.mpTADAUsed,
                  BudgetCeilings.mpTADA,
                  budget.mpTADAPercent,
                  Icons.flight_takeoff,
                  AppColors.primary,
                ),
              ),
              SizedBox(
                width: isMobile ? double.infinity : 300,
                child: _buildBudgetCard(
                  'RA TA/DA',
                  budget.raTADAUsed,
                  BudgetCeilings.raTADA,
                  budget.raTADAPercent,
                  Icons.directions_walk,
                  AppColors.success,
                ),
              ),
              SizedBox(
                width: isMobile ? double.infinity : 300,
                child: _buildBudgetCard(
                  'MP H&E',
                  budget.mpHEUsed,
                  BudgetCeilings.mpHE,
                  budget.mpHEPercent,
                  Icons.restaurant,
                  const Color(0xFF7B2D8B),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Quick actions
          Text(
            'Quick Actions',
            style: TextStyle(
              fontSize: isMobile ? 18 : 16,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              SizedBox(
                width: isMobile ? double.infinity : 300,
                child: _buildQuickAction(
                  Icons.add_circle_outline,
                  'New Claim',
                  'Submit a new TA/DA or H&E claim',
                  AppColors.primary,
                  () => setState(() => _selectedIndex = 1),
                  isMobile,
                ),
              ),
              SizedBox(
                width: isMobile ? double.infinity : 300,
                child: _buildQuickAction(
                  Icons.history,
                  'Claim History',
                  'View, edit or delete past claims',
                  AppColors.success,
                  () => setState(() => _selectedIndex = 2),
                  isMobile,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBudgetCard(
    String title,
    double used,
    double ceiling,
    double percent,
    IconData icon,
    Color color,
  ) {
    final remaining = ceiling - used;
    Color barColor = AppColors.success;
    if (percent > 0.9) {
      barColor = AppColors.danger;
    } else if (percent > 0.7) {
      barColor = AppColors.warning;
      }

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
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
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textDark,
                  ),
                ),
              ),
              Text(
                '${(percent * 100).toStringAsFixed(0)}%',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: barColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: percent.clamp(0.0, 1.0),
              backgroundColor: AppColors.divider,
              valueColor: AlwaysStoppedAnimation<Color>(barColor),
              minHeight: 6,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Used',
                    style: TextStyle(fontSize: 10, color: AppColors.textLight),
                  ),
                  Text(
                    'Nu ${_fmt(used)}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textDark,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    'Remaining',
                    style: TextStyle(fontSize: 10, color: AppColors.textLight),
                  ),
                  Text(
                    'Nu ${_fmt(remaining)}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: barColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickAction(
    IconData icon,
    String title,
    String subtitle,
    Color color,
    VoidCallback onTap,
    bool isMobile,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.2)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: isMobile ? 16 : 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: isMobile ? 14 : 12,
                      color: AppColors.textLight,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, size: 14, color: color),
          ],
        ),
      ),
    );
  }

  // ── NEW CLAIM PAGE ────────────────────────────────────────────
  Widget _buildNewClaimPage(AuthProvider auth) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: VisitForm(
        raId: auth.raId ?? '',
        mpId: auth.mpId ?? '',
        raName: auth.fullName ?? '',
        mpName: auth.assignedMpName ?? '',
      ),
    );
  }

  // ── HISTORY PAGE ──────────────────────────────────────────────
  Widget _buildHistoryPage(AuthProvider auth) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: ClaimHistoryTable(raId: auth.raId ?? '', mpId: auth.mpId ?? ''),
    );
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<AuthProvider>().logout();
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            child: const Text('Logout', style: TextStyle(color: Colors.white)),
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
}

class _NavItem {
  final IconData icon;
  final String label;
  const _NavItem({required this.icon, required this.label});
}
