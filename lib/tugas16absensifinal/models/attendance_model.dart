class AttendanceModel {
  final int id;
  final String? date;
  final String? checkInTime;
  final String? checkOutTime;
  final String? checkInAddress;
  final String? checkOutAddress;
  final String status;
  final double? checkInLat;
  final double? checkInLng;
  final double? checkOutLat;
  final double? checkOutLng;

  AttendanceModel({
    required this.id,
    this.date,
    this.checkInTime,
    this.checkOutTime,
    this.checkInAddress,
    this.checkOutAddress,
    required this.status,
    this.checkInLat,
    this.checkInLng,
    this.checkOutLat,
    this.checkOutLng,
  });

  factory AttendanceModel.fromJson(Map<String, dynamic> json) {
    // API sometimes returns 'attendance_date', sometimes 'check_in' with full timestamp
    String? parsedDate = json['attendance_date'];
    if (parsedDate == null && json['check_in'] != null) {
      parsedDate = json['check_in'].toString().split(' ')[0];
    }
    
    // API sometimes returns 'check_in_time', sometimes it's inside 'check_in' timestamp
    String? parsedCheckIn = json['check_in_time'];
    if (parsedCheckIn == null && json['check_in'] != null) {
      var parts = json['check_in'].toString().split(' ');
      if (parts.length > 1) parsedCheckIn = parts[1];
    }
    
    String? parsedCheckOut = json['check_out_time'];
    if (parsedCheckOut == null && json['check_out'] != null) {
      var parts = json['check_out'].toString().split(' ');
      if (parts.length > 1) parsedCheckOut = parts[1];
    }

    return AttendanceModel(
      id: json['id'] ?? 0,
      date: parsedDate,
      checkInTime: parsedCheckIn,
      checkOutTime: parsedCheckOut,
      checkInAddress: json['check_in_address'],
      checkOutAddress: json['check_out_address'],
      status: json['status'] ?? 'unknown',
      checkInLat: json['check_in_lat'] != null ? double.tryParse(json['check_in_lat'].toString()) : null,
      checkInLng: json['check_in_lng'] != null ? double.tryParse(json['check_in_lng'].toString()) : null,
      checkOutLat: json['check_out_lat'] != null ? double.tryParse(json['check_out_lat'].toString()) : null,
      checkOutLng: json['check_out_lng'] != null ? double.tryParse(json['check_out_lng'].toString()) : null,
    );
  }
}

class AttendanceStatsModel {
  final int totalAbsen;
  final int totalMasuk;
  final int totalIzin;
  final bool sudahAbsenHariIni;

  AttendanceStatsModel({
    required this.totalAbsen,
    required this.totalMasuk,
    required this.totalIzin,
    required this.sudahAbsenHariIni,
  });

  factory AttendanceStatsModel.fromJson(Map<String, dynamic> json) {
    return AttendanceStatsModel(
      totalAbsen: json['total_absen'] ?? 0,
      totalMasuk: json['total_masuk'] ?? 0,
      totalIzin: json['total_izin'] ?? 0,
      sudahAbsenHariIni: json['sudah_absen_hari_ini'] ?? false,
    );
  }
}
