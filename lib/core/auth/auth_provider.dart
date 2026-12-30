import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../network/api_client.dart';

enum MemberStatus {
  pending,
  approved,
  rejected,
  correctionRequested,
  blocked,
  inactive,
  deceased;

  static MemberStatus fromInt(int value) => switch (value) {
        1 => MemberStatus.approved,
        2 => MemberStatus.rejected,
        3 => MemberStatus.correctionRequested,
        4 => MemberStatus.blocked,
        5 => MemberStatus.inactive,
        6 => MemberStatus.deceased,
        _ => MemberStatus.pending,
      };
}

class AuthState {
  final bool isAuthenticated;
  final bool isLoading;
  final String? userId;
  final String tenantId;
  final MemberStatus status;
  final String? statusReason;
  final String highestRole;
  final List<String> permissions;
  final String? errorMessage;

  const AuthState({
    this.isAuthenticated = false,
    this.isLoading = false,
    this.userId,
    this.tenantId = ApiClient.defaultTenantId,
    this.status = MemberStatus.pending,
    this.statusReason,
    this.highestRole = 'Member',
    this.permissions = const [],
    this.errorMessage,
  });

  bool get isApproved => status == MemberStatus.approved;
  bool get isAdmin =>
      highestRole == 'SuperAdmin' ||
      highestRole == 'SamajAdmin' ||
      highestRole == 'CityAdmin' ||
      highestRole == 'SubAdmin';

  bool hasPermission(String code) =>
      highestRole == 'SuperAdmin' || permissions.contains(code);

  AuthState copyWith({
    bool? isAuthenticated,
    bool? isLoading,
    String? userId,
    String? tenantId,
    MemberStatus? status,
    String? statusReason,
    String? highestRole,
    List<String>? permissions,
    String? errorMessage,
  }) {
    return AuthState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      isLoading: isLoading ?? this.isLoading,
      userId: userId ?? this.userId,
      tenantId: tenantId ?? this.tenantId,
      status: status ?? this.status,
      statusReason: statusReason ?? this.statusReason,
      highestRole: highestRole ?? this.highestRole,
      permissions: permissions ?? this.permissions,
      errorMessage: errorMessage,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final ApiClient _api;

  AuthNotifier(this._api) : super(const AuthState());

  Future<String?> sendOtp(String identifier, {String channel = 'Email'}) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final resp = await _api.dio.post(
        '/api/auth/send-otp',
        data: {
          'tenantId': state.tenantId,
          'identifier': identifier,
          'channel': channel,
        },
      );
      state = state.copyWith(isLoading: false);
      return (resp.data as Map<String, dynamic>)['devOtpPreview'] as String?;
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      return null;
    }
  }

  Future<bool> verifyOtp(String identifier, String otp, {String? cityId}) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final resp = await _api.dio.post(
        '/api/auth/verify-otp',
        data: {
          'tenantId': state.tenantId,
          'identifier': identifier,
          'otp': otp,
          'cityId': cityId,
        },
      );
      final data = resp.data as Map<String, dynamic>;
      await _api.tokenStorage.saveTokens(
        accessToken: data['accessToken'] as String,
        refreshToken: data['refreshToken'] as String,
        tenantId: data['tenantId'] as String,
      );

      final roleRaw = data['highestRole'];
      final roleStr = roleRaw is int
          ? switch (roleRaw) {
              1 => 'SuperAdmin',
              2 => 'SamajAdmin',
              3 => 'CityAdmin',
              4 => 'SubAdmin',
              _ => 'Member',
            }
          : roleRaw.toString();

      state = state.copyWith(
        isAuthenticated: true,
        isLoading: false,
        userId: data['userId'] as String,
        tenantId: data['tenantId'] as String,
        status: MemberStatus.fromInt(data['status'] as int),
        statusReason: data['statusReason'] as String?,
        highestRole: roleStr,
        permissions: List<String>.from(data['permissions'] as List),
      );
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      return false;
    }
  }

  Future<void> acceptConsent(String languageCode) async {
    await _api.dio.post(
      '/api/auth/consent',
      data: {'policyVersion': '1.0', 'languageCode': languageCode},
    );
  }

  Future<void> requestAccountDeletion(String? reason) async {
    await _api.dio.post(
      '/api/auth/account-deletion',
      data: {'reason': reason},
    );
    await logoutAll();
  }

  Future<void> logoutAll() async {
    try {
      await _api.dio.post('/api/auth/logout-all');
    } catch (_) {}
    await _api.tokenStorage.clear();
    state = const AuthState();
  }
}

final apiClientProvider = Provider<ApiClient>((ref) => ApiClient());

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>(
  (ref) => AuthNotifier(ref.watch(apiClientProvider)),
);
