import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/attendance_provider.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AttendanceProvider>(context, listen: false).fetchHistory();
    });
  }

  void _deleteAbsen(int id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Absen?'),
        content: const Text('Apakah Anda yakin ingin menghapus data absensi ini?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Provider.of<AttendanceProvider>(context, listen: false).deleteAttendance(id);
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  bool _canDelete(dynamic item) {
    if (item.date == null || item.checkInTime == null) return false;
    try {
      String timeStr = item.checkInTime;
      if (timeStr.length <= 5) {
        timeStr += ':00';
      }
      String dateTimeStr = '${item.date} $timeStr';
      DateTime checkInDate = DateTime.parse(dateTimeStr);
      return DateTime.now().difference(checkInDate).inMinutes <= 5;
    } catch (e) {
      return false; 
    }
  }

  Widget _timeChip(BuildContext context, String label, String? time, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(label == 'Masuk' ? Icons.login : Icons.logout, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            '$label: ${time ?? '-'}',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Absensi')),
      body: Consumer<AttendanceProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.history.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.history.isEmpty) {
            return const Center(child: Text('Tidak ada riwayat absensi'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(24),
            itemCount: provider.history.length,
            itemBuilder: (context, index) {
              final item = provider.history[index];
              final accentColor = Theme.of(context).brightness == Brightness.dark
                  ? Theme.of(context).colorScheme.secondary
                  : Theme.of(context).primaryColor;
              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.calendar_today, size: 14, color: accentColor),
                          const SizedBox(width: 6),
                          Text(
                            item.date ?? 'Tanggal Tidak Diketahui',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: accentColor),
                          ),
                          const Spacer(),
                          if (_canDelete(item))
                            GestureDetector(
                              onTap: () => _deleteAbsen(item.id),
                              child: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          _timeChip(context, 'Masuk', item.checkInTime, accentColor),
                          const SizedBox(width: 8),
                          _timeChip(context, 'Keluar', item.checkOutTime, accentColor),
                        ],
                      ),
                      if (item.checkInAddress != null) ...[
                        const SizedBox(height: 8),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.location_on_outlined, size: 14, color: Colors.grey),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                item.checkInAddress!,
                                style: const TextStyle(fontSize: 12, color: Colors.grey),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
