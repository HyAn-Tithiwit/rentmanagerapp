import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

// ===================== MONEY FORMAT (VN) =====================
// Dùng: 3000000.vnd()  -> "3.000.000đ"
//     3000000.vndNoSymbol() -> "3.000.000"
extension MoneyX on num {
  String vnd({String symbol = "đ"}) {
    final f = NumberFormat("#,##0", "vi_VN");
    return "${f.format(this)}$symbol";
  }

  String vndNoSymbol() {
    final f = NumberFormat("#,##0", "vi_VN");
    return f.format(this);
  }
}

// ===================== AUTH =====================

enum Role { admin, user }

extension RoleX on Role {
  String get db => this == Role.admin ? "admin" : "user";

  static Role fromDb(String? s) {
    final v = (s ?? "").trim().toLowerCase();
    return v == "admin" ? Role.admin : Role.user;
  }
}

class UserAccount {
  final int id;
  final Role role;
  final String name;
  final String email;

  UserAccount({
    required this.id,
    required this.role,
    required this.name,
    required this.email,
  });
}

// ===================== AREA =====================

class AreaModel {
  final int id;
  final String name;
  final String? note;

  AreaModel({
    required this.id,
    required this.name,
    this.note,
  });
}

// ===================== ROOM =====================

enum RoomStatus { EMPTY, RENTED, FIXING }

extension RoomStatusX on RoomStatus {
  String get db {
    switch (this) {
      case RoomStatus.EMPTY:
        return "EMPTY";
      case RoomStatus.RENTED:
        return "RENTED";
      case RoomStatus.FIXING:
        return "FIXING";
    }
  }

  String get label {
    switch (this) {
      case RoomStatus.EMPTY:
        return "Trống";
      case RoomStatus.RENTED:
        return "Đang thuê";
      case RoomStatus.FIXING:
        return "Đang sửa";
    }
  }

  static RoomStatus fromDb(String? s) {
    final v = (s ?? "").trim().toUpperCase();
    switch (v) {
      case "RENTED":
        return RoomStatus.RENTED;
      case "FIXING":
        return RoomStatus.FIXING;
      default:
        return RoomStatus.EMPTY;
    }
  }

  Color badgeColor(ColorScheme cs) {
    switch (this) {
      case RoomStatus.EMPTY:
        return cs.tertiary;
      case RoomStatus.RENTED:
        return cs.primary;
      case RoomStatus.FIXING:
        return cs.error;
    }
  }
}

class RoomModel {
  final int id;
  final int? areaId;
  final String name;
  final int price;
  final double? areaSize;
  final RoomStatus status;

  RoomModel({
    required this.id,
    required this.areaId,
    required this.name,
    required this.price,
    required this.areaSize,
    required this.status,
  });
}

// ===================== TENANT =====================

class TenantModel {
  final int id;
  final int? userId;
  final String fullName;
  final String? phone;
  final String? cccd;
  final String? note;

  TenantModel({
    required this.id,
    required this.userId,
    required this.fullName,
    this.phone,
    this.cccd,
    this.note,
  });
}

// ===================== CONTRACT =====================

class ContractModel {
  final int id;
  final int tenantId;
  final int roomId;
  final DateTime startAt;
  final DateTime? endAt;
  final int deposit;
  final int rentPrice;
  final bool isActive;

  ContractModel({
    required this.id,
    required this.tenantId,
    required this.roomId,
    required this.startAt,
    required this.endAt,
    required this.deposit,
    required this.rentPrice,
    required this.isActive,
  });
}

// ===================== BILL =====================

class BillModel {
  final int id;
  final int contractId;
  final String billMonth; // YYYY-MM
  final int roomFee;
  final int electric;
  final int water;
  final int internet;
  final int other;
  final int total;
  final bool isPaid;
  final DateTime? paidAt;

  BillModel({
    required this.id,
    required this.contractId,
    required this.billMonth,
    required this.roomFee,
    required this.electric,
    required this.water,
    required this.internet,
    required this.other,
    required this.total,
    required this.isPaid,
    required this.paidAt,
  });
}

// ===================== VIEW (JOIN) =====================

class ContractView {
  final int id;
  final int tenantId;
  final String tenantName;
  final int roomId;
  final String roomName;
  final DateTime startAt;
  final DateTime? endAt;
  final int deposit;
  final int rentPrice;
  final bool isActive;

  ContractView({
    required this.id,
    required this.tenantId,
    required this.tenantName,
    required this.roomId,
    required this.roomName,
    required this.startAt,
    required this.endAt,
    required this.deposit,
    required this.rentPrice,
    required this.isActive,
  });
}

class BillView {
  final int id;
  final int contractId;
  final int tenantId;
  final String tenantName;
  final int roomId;
  final String roomName;
  final String billMonth;
  final int roomFee;
  final int electric;
  final int water;
  final int internet;
  final int other;
  final int total;
  final bool isPaid;
  final DateTime? paidAt;

  BillView({
    required this.id,
    required this.contractId,
    required this.tenantId,
    required this.tenantName,
    required this.roomId,
    required this.roomName,
    required this.billMonth,
    required this.roomFee,
    required this.electric,
    required this.water,
    required this.internet,
    required this.other,
    required this.total,
    required this.isPaid,
    required this.paidAt,
  });
}

// ===================== REPAIR REQUEST =====================

enum RequestStatus { OPEN, DOING, DONE }

extension RequestStatusX on RequestStatus {
  String get db => name; // OPEN / DOING / DONE

  static RequestStatus fromDb(String? s) {
    final v = (s ?? "").trim().toUpperCase();
    switch (v) {
      case "DOING":
        return RequestStatus.DOING;
      case "DONE":
        return RequestStatus.DONE;
      case "OPEN":
      default:
        return RequestStatus.OPEN;
    }
  }

  String get label {
    switch (this) {
      case RequestStatus.OPEN:
        return "Chưa xử lý";
      case RequestStatus.DOING:
        return "Đang xử lý";
      case RequestStatus.DONE:
        return "Hoàn thành";
    }
  }
}

class RepairRequestModel {
  final int id;
  final int tenantId;
  final String title;
  final String detail;
  final RequestStatus status;
  final String? adminNote;
  final DateTime createdAt;
  final DateTime updatedAt;

  RepairRequestModel({
    required this.id,
    required this.tenantId,
    required this.title,
    required this.detail,
    required this.status,
    required this.adminNote,
    required this.createdAt,
    required this.updatedAt,
  });
}
