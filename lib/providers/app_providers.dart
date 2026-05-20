import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/app_user.dart';
import '../services/academic_service.dart';
import '../services/attendance_service.dart';
import '../services/auth_service.dart';
import '../services/campus_geo_service.dart';
import '../services/inbox_service.dart';
import '../services/messaging_service.dart';
import '../services/payment_service.dart';
import '../services/quiz_service.dart';
import '../services/risk_service.dart';
import '../services/storage_service.dart';
import '../services/user_service.dart';

final firestoreProvider = Provider<FirebaseFirestore>((ref) {
  return FirebaseFirestore.instance;
});

final firebaseAuthProvider = Provider<FirebaseAuth>((ref) {
  return FirebaseAuth.instance;
});

final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService(
    ref.watch(firebaseAuthProvider),
    ref.watch(firestoreProvider),
  );
});

final userServiceProvider = Provider<UserService>((ref) {
  return UserService(ref.watch(firestoreProvider));
});

final firebaseStorageProvider = Provider<FirebaseStorage>((ref) {
  return FirebaseStorage.instance;
});

final storageServiceProvider = Provider<StorageService>((ref) {
  return StorageService(ref.watch(firebaseStorageProvider));
});

final qrSessionServiceProvider = Provider<QrSessionService>((ref) {
  return QrSessionService(ref.watch(firestoreProvider));
});

final attendanceServiceProvider = Provider<AttendanceService>((ref) {
  return AttendanceService(ref.watch(firestoreProvider));
});

final quizServiceProvider = Provider<QuizService>((ref) {
  return QuizService(ref.watch(firestoreProvider));
});

final riskServiceProvider = Provider<RiskService>((ref) {
  return RiskService(
    ref.watch(firestoreProvider),
    ref.watch(attendanceServiceProvider),
    ref.watch(quizServiceProvider),
  );
});

final academicServiceProvider = Provider<AcademicService>((ref) {
  return AcademicService(ref.watch(firestoreProvider));
});

final paymentServiceProvider = Provider<PaymentService>((ref) {
  return PaymentService(ref.watch(firestoreProvider));
});

final inboxServiceProvider = Provider<InboxService>((ref) {
  return InboxService(ref.watch(firestoreProvider));
});

final campusGeoServiceProvider = Provider<CampusGeoService>((ref) {
  return CampusGeoService();
});

final messagingServiceProvider = Provider<MessagingService>((ref) {
  return MessagingService(
    FirebaseMessaging.instance,
    ref.watch(authServiceProvider),
  );
});

final authUserProvider = StreamProvider<User?>((ref) {
  return ref.watch(authServiceProvider).authStateChanges();
});

final appUserProvider = StreamProvider<AppUser?>((ref) {
  final authAsync = ref.watch(authUserProvider);
  return authAsync.when(
    data: (user) {
      if (user == null) return Stream.value(null);
      return ref.read(userServiceProvider).watchUser(user.uid);
    },
    loading: () => Stream.value(null),
    error: (_, _) => Stream.value(null),
  );
});
