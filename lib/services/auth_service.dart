import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_appauth/flutter_appauth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class AuthService with ChangeNotifier {
  final FlutterAppAuth _appAuth = const FlutterAppAuth();
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  final String _clientId = 'fe0d87fd-6596-4daa-b145-27bccc67e3f3';
  final String _redirectUrl = 'msauth://com.katprotech.digitalcoachingtool/auth';
  final String _tenantId = '4de11101-eb40-4e9a-a9d2-93ea123b50bc';

  // Helper for service configuration to bypass discovery document issues
  AuthorizationServiceConfiguration get _serviceConfiguration => AuthorizationServiceConfiguration(
        authorizationEndpoint: 'https://login.microsoftonline.com/$_tenantId/oauth2/v2.0/authorize',
        tokenEndpoint: 'https://login.microsoftonline.com/$_tenantId/oauth2/v2.0/token',
        endSessionEndpoint: 'https://login.microsoftonline.com/$_tenantId/oauth2/v2.0/logout',
      );

  final List<String> _scopes = [
    'openid',
    'profile',
    'email',
    'offline_access',
    'User.Read',
    'Sites.Read.All',
    'Sites.ReadWrite.All'
  ];

  bool _isLoggedIn = false;
  Map<String, dynamic>? _userProfile;
  Uint8List? _userPhotoBytes;
  String? accessToken;
  String? lastErrorMessage;

  bool get isLoggedIn => _isLoggedIn;
  Map<String, dynamic>? get userProfile => _userProfile;
  Uint8List? get userPhotoBytes => _userPhotoBytes;

  // Reliable getters for user info
  String? get userEmail => _userProfile?['mail'] ?? _userProfile?['userPrincipalName'];
  String? get userName => _userProfile?['displayName'];

  final String _refreshTokenKey = 'refresh_token';

  AuthService() {
    _initAuth();
  }

  Future<void> _initAuth() async {
    final storedRefreshToken = await _secureStorage.read(key: _refreshTokenKey);
    if (storedRefreshToken != null) {
      try {
        await _refresh(storedRefreshToken);
        _isLoggedIn = true;
      } catch (e) {
        await _clearTokens();
        _isLoggedIn = false;
      }
    }
    notifyListeners();
  }

  Future<bool> login() async {
    lastErrorMessage = null;
    try {
      final authResult = await _appAuth.authorizeAndExchangeCode(
        AuthorizationTokenRequest(
          _clientId,
          _redirectUrl,
          serviceConfiguration: _serviceConfiguration,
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
    } catch (e) {
      lastErrorMessage = e.toString();
      debugPrint("Login error: $e");
      return false;
    }
  }

  Future<void> logout() async {
    await _clearTokens();
    _isLoggedIn = false;
    _userProfile = null;
    _userPhotoBytes = null;
    accessToken = null;
    notifyListeners();
  }

  Future<void> _processAuthResult(TokenResponse result) async {
    if (result.refreshToken != null) {
      await _secureStorage.write(key: _refreshTokenKey, value: result.refreshToken);
    }
    accessToken = result.accessToken;
    if (accessToken != null) {
      await _fetchUserProfile(accessToken!);
      await _fetchUserPhoto(accessToken!);
    }
  }

  Future<void> _refresh(String refreshToken) async {
    final tokenResult = await _appAuth.token(
      TokenRequest(
        _clientId,
        _redirectUrl,
        serviceConfiguration: _serviceConfiguration,
        refreshToken: refreshToken,
        scopes: _scopes,
      ),
    );
    if (tokenResult != null) {
      await _processAuthResult(tokenResult);
    }
  }

  Future<void> _fetchUserProfile(String accessToken) async {
    final response = await http.get(
      Uri.parse('https://graph.microsoft.com/v1.0/me'),
      headers: {'Authorization': 'Bearer $accessToken'},
    );
    if (response.statusCode == 200) {
      _userProfile = json.decode(response.body);
    }
  }

  Future<void> _fetchUserPhoto(String accessToken) async {
    try {
      final response = await http.get(
        Uri.parse('https://graph.microsoft.com/v1.0/me/photo/\$value'),
        headers: {'Authorization': 'Bearer $accessToken'},
      );
      if (response.statusCode == 200) {
        _userPhotoBytes = response.bodyBytes;
      }
    } catch (e) {
      debugPrint("Error fetching user photo: $e");
    }
  }
  
  Future<void> _clearTokens() async {
    await _secureStorage.delete(key: _refreshTokenKey);
  }
}
