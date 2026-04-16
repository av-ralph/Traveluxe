import 'package:hotel_booking/models/room_model.dart';
import 'package:intl/intl.dart';

class Booking {
  final String id;
  final String userId;
  final String roomId;
  final DateTime checkIn;
  final DateTime checkOut;
  final double totalPrice;
  final String status;
  final DateTime createdAt;
  final Room? room;

  Booking({
    required this.id,
    required this.userId,
    required this.roomId,
    required this.checkIn,
    required this.checkOut,
    required this.totalPrice,
    required this.status,
    required this.createdAt,
    this.room,
  });

  factory Booking.fromJson(Map<String, dynamic> json) {
    return Booking(
      id: json['id'] ?? '',
      userId: json['user_id'] ?? '',
      roomId: json['room_id'] ?? '',
      checkIn: json['check_in'] != null ? DateTime.parse(json['check_in']) : DateTime.now(),
      checkOut: json['check_out'] != null ? DateTime.parse(json['check_out']) : DateTime.now(),
      totalPrice: (json['total_price'] ?? 0).toDouble(),
      status: json['status'] ?? 'pending',
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : DateTime.now(),
      room: json['rooms'] != null ? Room.fromJson(json['rooms']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'room_id': roomId,
      'check_in': DateFormat('yyyy-MM-dd').format(checkIn),
      'check_out': DateFormat('yyyy-MM-dd').format(checkOut),
      'total_price': totalPrice,
      'status': status,
    };
  }

  int get nights => checkOut.difference(checkIn).inDays;
}
