import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/auth_provider.dart';
import '../providers/attendance_provider.dart';
import 'map_screen.dart';
import 'history_screen.dart';
import 'profile_screen.dart';
import 'izin_screen.dart';
import 'login_screen.dart';
import '../providers/theme_provider.dart';
import '../models/attendance_model.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AuthProvider>(context, listen: false).fetchProfile();
      Provider.of<AttendanceProvider>(context, listen: false).fetchData();
    });
  }

  void _openMap(bool isCheckIn) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => MapScreen(isCheckIn: isCheckIn)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<AuthProvider>(context).user;
    final String dateStr = DateFormat('EEEE, dd MMM yyyy', 'id_ID').format(DateTime.now());

    return Scaffold(
      appBar: AppBar(
        title: const FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text('Dashboard Absensi'),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfileScreen()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const HistoryScreen()),
            ),
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            Padding(
              padding: EdgeInsets.only(
                top: MediaQuery.of(context).padding.top + 24,
                bottom: 16,
                left: 16,
                right: 16,
              ),
              child: Text(
                'Menu',
                style: TextStyle(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Theme.of(context).colorScheme.secondary
                      : Theme.of(context).primaryColor,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Consumer<ThemeProvider>(
              builder: (context, themeProvider, _) {
                return SwitchListTile(
                  title: const Text('Dark Mode'),
                  secondary: const Icon(Icons.dark_mode),
                  value: themeProvider.isDarkMode,
                  activeThumbColor: Colors.black,
                  activeTrackColor: Theme.of(context).brightness == Brightness.dark
                      ? Theme.of(context).colorScheme.secondary
                      : Theme.of(context).primaryColor,
                  onChanged: (value) {
                    themeProvider.toggleTheme();
                  },
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.assignment),
              title: const Text('Form Izin'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const IzinScreen()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Logout', style: TextStyle(color: Colors.red)),
              onTap: () {
                final auth = Provider.of<AuthProvider>(context, listen: false);
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
                );
                auth.logout();
              },
            ),
          ],
        ),
      ),
      body: Consumer<AttendanceProvider>(
        builder: (context, attendance, _) {
          if (attendance.isLoading && attendance.stats == null) {
            return const Center(child: CircularProgressIndicator());
          }

          final stats = attendance.stats;
          final today = attendance.todayAttendance;

          return RefreshIndicator(
            onRefresh: () => attendance.fetchData(),
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // --- Greeting Row ---
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              CircleAvatar(
                                radius: 26,
                                backgroundColor: (Theme.of(context).brightness == Brightness.dark
                                    ? Theme.of(context).colorScheme.secondary
                                    : Theme.of(context).primaryColor).withValues(alpha: 0.15),
                                backgroundImage: user?.profilePhoto != null
                                    ? NetworkImage(user!.profilePhoto!)
                                    : null,
                                child: user?.profilePhoto == null
                                    ? Text(
                                        (user?.name ?? 'U')[0].toUpperCase(),
                                        style: TextStyle(
                                          fontSize: 22,
                                          fontWeight: FontWeight.bold,
                                          color: Theme.of(context).brightness == Brightness.dark
                                              ? Theme.of(context).colorScheme.secondary
                                              : Theme.of(context).primaryColor,
                                        ),
                                      )
                                    : null,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Halo,',
                                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                        color: Colors.grey,
                                        fontSize: 13,
                                      ),
                                    ),
                                    Text(
                                      user?.name ?? 'User',
                                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 20,
                                        color: Theme.of(context).brightness == Brightness.dark
                                            ? Theme.of(context).colorScheme.secondary
                                            : Theme.of(context).primaryColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          // --- Stat Cards ---
                          Row(
                            children: [
                              Expanded(
                                child: _buildStatCard(
                                  context, 
                                  'Hadir', 
                                  stats?.totalMasuk.toString() ?? '0', 
                                  Theme.of(context).primaryColor, 
                                  Icons.check_circle_outline,
                                  indicator: today?.status == 'telat' 
                                      ? Container(
                                          margin: const EdgeInsets.only(top: 4),
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: Colors.orange.withValues(alpha: 0.15),
                                            borderRadius: BorderRadius.circular(4),
                                          ),
                                          child: const Text(
                                            'Telat (85%)',
                                            style: TextStyle(
                                              fontSize: 9,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.orange,
                                            ),
                                          ),
                                        )
                                      : null,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(child: _buildStatCard(context, 'Izin', stats?.totalIzin.toString() ?? '0', Colors.orange, Icons.assignment_outlined)),
                              const SizedBox(width: 12),
                              Expanded(child: _buildStatCard(context, 'Alpha', stats != null ? ((stats.totalAbsen - stats.totalMasuk - stats.totalIzin).clamp(0, 999)).toString() : '0', Colors.red, Icons.cancel_outlined)),
                            ],
                          ),
                          const SizedBox(height: 16),
                          // --- Attendance Card ---
                          Container(
                            decoration: BoxDecoration(
                              color: Theme.of(context).cardTheme.color ?? Theme.of(context).cardColor,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: Theme.of(context).brightness == Brightness.dark
                                    ? Colors.white.withValues(alpha: 0.1)
                                    : Colors.black.withValues(alpha: 0.05),
                              ),
                              boxShadow: [
                                if (Theme.of(context).brightness == Brightness.light)
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.05),
                                    blurRadius: 20,
                                    offset: const Offset(0, 10),
                                  ),
                              ],
                            ),
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              children: [
                                Text(
                                  'Absensi Hari Ini',
                                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  dateStr,
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: Theme.of(context).brightness == Brightness.dark
                                        ? Theme.of(context).colorScheme.secondary
                                        : Theme.of(context).primaryColor,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 24),
                                IntrinsicHeight(
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          children: [
                                            const Text('Check In', style: TextStyle(color: Colors.grey)),
                                            const SizedBox(height: 8),
                                            Text(
                                              today?.checkInTime ?? '--:--',
                                              style: TextStyle(
                                                fontSize: 24,
                                                fontWeight: FontWeight.bold,
                                                color: Theme.of(context).brightness == Brightness.dark
                                                    ? Theme.of(context).colorScheme.secondary
                                                    : Theme.of(context).primaryColor,
                                              ),
                                            ),
                                            const SizedBox(height: 24),
                                            SizedBox(
                                              width: double.infinity,
                                              child: ElevatedButton(
                                                onPressed: (today != null && today.checkInTime != null)
                                                    ? null
                                                    : () => _openMap(true),
                                                child: const FittedBox(
                                                  fit: BoxFit.scaleDown,
                                                  child: Text('Absen Masuk'),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      VerticalDivider(
                                        width: 32,
                                        thickness: 1,
                                        color: Theme.of(context).brightness == Brightness.dark
                                            ? Colors.grey[800]
                                            : Colors.grey[300],
                                      ),
                                      Expanded(
                                        child: Column(
                                          children: [
                                            const Text('Check Out', style: TextStyle(color: Colors.grey)),
                                            const SizedBox(height: 8),
                                            Text(
                                              today?.checkOutTime ?? '--:--',
                                              style: TextStyle(
                                                fontSize: 24,
                                                fontWeight: FontWeight.bold,
                                                color: Theme.of(context).brightness == Brightness.dark
                                                    ? Theme.of(context).colorScheme.secondary
                                                    : Theme.of(context).primaryColor,
                                              ),
                                            ),
                                            const SizedBox(height: 24),
                                            SizedBox(
                                              width: double.infinity,
                                              child: ElevatedButton(
                                                onPressed: (today != null && today.checkOutTime != null) || today == null
                                                    ? null
                                                    : () => _openMap(false),
                                                child: const FittedBox(
                                                  fit: BoxFit.scaleDown,
                                                  child: Text('Absen Pulang'),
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
                            ),
                          ),
                          const SizedBox(height: 16),
                          // --- Rekap Kehadiran ---
                          _buildAttendanceProgress(context, stats),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatCard(BuildContext context, String title, String value, Color color, IconData icon, {Widget? indicator}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xff1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: isDark
            ? []
            : [
                BoxShadow(
                  color: color.withValues(alpha: 0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
        border: Border.all(
          color: isDark ? color.withValues(alpha: 0.3) : color.withValues(alpha: 0.15),
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
          if (indicator != null) indicator,
        ],
      ),
    );
  }

  Widget _buildAttendanceProgress(BuildContext context, AttendanceStatsModel? stats) {
    const int totalDays = 45;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final int hadir = stats?.totalMasuk ?? 0;
    final int izin = stats?.totalIzin ?? 0;
    final int rawTotalAbsen = stats?.totalAbsen ?? 0;
    final int absen = (rawTotalAbsen - hadir - izin).clamp(0, 999);
    final int totalInput = hadir + izin + absen;
    
    final bool isNeutral = totalInput == 0;
    final double overallPct = totalInput > 0 ? (((hadir * 1.0) + (izin * 0.3)) / totalInput).clamp(0.0, 1.0) : 0.0;
    final Color overallColor = _getIndicatorColor(overallPct, isNeutral);
    final String overallStatus = _getStatusLabel(overallPct, isNeutral);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.06),
        ),
        boxShadow: isDark
            ? []
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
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
                  Text(
                    'Rekap Kehadiran',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: overallColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      overallStatus,
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: overallColor,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),
                ],
              ),
              Text(
                'Hari ke-$totalInput dari $totalDays',
                style: const TextStyle(fontSize: 11, color: Colors.grey),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildIndicatorRow(context, 'Hadir', hadir, totalInput, isDark, overallColor),
          const SizedBox(height: 10),
          _buildIndicatorRow(context, 'Izin', izin, totalInput, isDark, Colors.orange),
          const SizedBox(height: 10),
          _buildIndicatorRow(context, 'Alpha', absen, totalInput, isDark, Colors.red),
          const SizedBox(height: 10),
          Row(
            children: [
              _buildLegendDot(const Color(0xFF9E9E9E), 'Stable ≥65%'),
              const SizedBox(width: 12),
              _buildLegendDot(const Color(0xFFFFCC00), 'Warning 45-65%'),
              const SizedBox(width: 12),
              _buildLegendDot(Colors.red, 'High Risk <45%'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildIndicatorRow(BuildContext context, String label, int count, int total, bool isDark, Color barColor) {
    final double pct = total > 0 ? (count / total).clamp(0.0, 1.0) : 0.0;
    final String pctStr = '${(pct * 100).toStringAsFixed(0)}%';

    return Row(
      children: [
        SizedBox(
          width: 46,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white70 : Colors.black54,
            ),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: Stack(
              children: [
                Container(
                  height: 10,
                  color: isDark ? Colors.white.withValues(alpha: 0.07) : Colors.black.withValues(alpha: 0.06),
                ),
                FractionallySizedBox(
                  widthFactor: pct,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 600),
                    curve: Curves.easeOut,
                    height: 10,
                    decoration: BoxDecoration(
                      color: barColor,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 32,
          child: Text(
            pctStr,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: barColor,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLegendDot(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 9, color: Colors.grey)),
      ],
    );
  }

  Color _getIndicatorColor(double pct, bool isNeutral) {
    if (isNeutral) return const Color(0xFF9E9E9E);
    if (pct >= 0.65) return const Color(0xFF9E9E9E);
    if (pct >= 0.45) return const Color(0xFFFFCC00);
    return Colors.red;
  }

  String _getStatusLabel(double pct, bool isNeutral) {
    if (isNeutral) return 'NEUTRAL';
    if (pct >= 0.65) return 'STABLE';
    if (pct >= 0.45) return 'WARNING';
    return 'HIGH RISK';
  }
}
