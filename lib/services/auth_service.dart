import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_appauth/flutter_appauth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class AuthService with ChangeNotifier {
  // Dependencies
  final FlutterAppAuth _appAuth = const FlutterAppAuth();
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  // AppAuth Configuration
  final String _clientId = 'fe0d87fd-6596-4daa-b145-27bccc67e3f3';
  final String _redirectUrl = 'msauth://com.katprotech.digitalcoachingtool/auth';
  final String _tenantId = '4de11101-eb40-4e9a-a9d2-93ea123b50bc';

  // Computed Properties
  String get _issuer => 'https://login.microsoftonline.com/$_tenantId/v2.0';
  final List<String> _scopes = [
    'openid',
    'profile',
    'email',
    'offline_access', // Required for refresh token
    'User.Read',
  ];

  // State
  bool _isLoggedIn = false;
  Map<String, dynamic>? _userProfile;

  bool get isLoggedIn => _isLoggedIn;
  Map<String, dynamic>? get userProfile => _userProfile;

  // Key for secure storage
  final String _refreshTokenKey = 'refresh_token';

  AuthService() {
    _initAuth();
  }

  Future<void> _initAuth() async {
    final storedRefreshToken = await _secureStorage.read(key: _refreshTokenKey);

    if (storedRefreshToken != null) {
      debugPrint("Found refresh token, attempting to refresh session...");
      try {
        await _refresh(storedRefreshToken);
        _isLoggedIn = true;
      } catch (e) {
        debugPrint("Failed to refresh session: $e. Clearing tokens.");
        await _clearTokens();
        _isLoggedIn = false;
      }
    } else {
      _isLoggedIn = false;
    }
    notifyListeners();
  }

  Future<bool> login() async {
    try {
      final authResult = await _appAuth.authorizeAndExchangeCode(
        AuthorizationTokenRequest(
          _clientId,
          _redirectUrl,
          issuer: _issuer,
          scopes: _scopes,
        ),
      );

      if (authResult != null) {
        await _processAuthResult(authResult);
        _isLoggedIn = true;
        notifyListeners();
        return true;
      }
      return false;
    } catch (e, s) {
      debugPrint('Login Error: $e');
      debugPrint('Stacktrace: $s');
      return false;
    }
  }

  Future<void> logout() async {
    final storedToken = await _secureStorage.read(key: _refreshTokenKey);
    if (storedToken != null) {
      // Best-effort attempt to end session on the server.
      try {
        await _appAuth.endSession(EndSessionRequest(
          idTokenHint: null, // Usually retrieved from the initial auth result
          postLogoutRedirectUrl: _redirectUrl,
        ));
      } catch (e) {
        debugPrint("Error ending server session: $e. Proceeding with local logout.");
      }
    }
    
    await _clearTokens();
    _isLoggedIn = false;
    _userProfile = null;
    notifyListeners();
  }

  // THIS IS THE FIX: The parameter is now TokenResponse
  Future<void> _processAuthResult(TokenResponse result) async {
    if (result.refreshToken != null) {
      await _secureStorage.write(
        key: _refreshTokenKey,
        value: result.refreshToken,
      );
    }
    // accessToken is available on both TokenResponse and AuthorizationTokenResponse
    await _fetchUserProfile(result.accessToken!);
  }

  Future<void> _refresh(String refreshToken) async {
    final tokenResult = await _appAuth.token(
      TokenRequest(
        _clientId,
        _redirectUrl,
        issuer: _issuer,
        refreshToken: refreshToken,
        scopes: _scopes,
      ),
    );

    if (tokenResult != null) {
      // This call is now valid
      await _processAuthResult(tokenResult);
    } else {
      throw Exception('Failed to refresh token.');
    }
  }

  Future<void> _fetchUserProfile(String accessToken) async {
    try {
      final response = await http.get(
        Uri.parse('https://graph.microsoft.com/v1.0/me'),
        headers: {'Authorization': 'Bearer $accessToken'},
      );

      if (response.statusCode == 200) {
        _userProfile = json.decode(response.body);
        debugPrint("User Profile loaded: ${_userProfile?['displayName']}");
      } else {
        throw Exception('Failed to get user profile: ${response.body}');
      }
    } catch (e) {
      debugPrint("Error fetching user profile: $e");
      // Decide if this should trigger a full logout
    }
  }
  
  Future<void> _clearTokens() async {
    await _secureStorage.delete(key: _refreshTokenKey);
  }
}
