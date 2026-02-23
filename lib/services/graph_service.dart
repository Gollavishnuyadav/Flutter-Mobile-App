import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/constants.dart';

class GraphService {
  final String accessToken;

  GraphService(this.accessToken);

  Map<String, String> get _headers => {
        'Authorization': 'Bearer $accessToken',
        'Accept': 'application/json',
      };

  /// Throws an exception if the HTTP request failed.
  void _handleError(http.Response response) {
    if (response.statusCode >= 400) {
      final error = jsonDecode(response.body);
      // Provide a more descriptive error message
      throw Exception(
          'Graph API Error (${response.statusCode}): ${error['error']['message']}');
    }
  }

  /// Get Site ID
  Future<String> getSiteId() async {
    final url = Uri.parse(
      'https://graph.microsoft.com/v1.0/sites/${Constants.tenantDomain}:/sites/${Constants.siteName}',
    );

    final response = await http.get(url, headers: _headers);
    _handleError(response); // Add error handling
    final data = jsonDecode(response.body);

    if (data['id'] == null) {
      throw Exception('Site ID not found in response. Check your site name and domain constants.');
    }
    return data['id'];
  }

  Future<void> createFormSubmission({
    required String siteId,
    required String listId,
    required Map<String, dynamic> fields,
  }) async {

    final url = Uri.parse(
      'https://graph.microsoft.com/v1.0/sites/$siteId/lists/$listId/items',
    );

    final response = await http.post(
      url,
      headers: {
        'Authorization': 'Bearer $accessToken',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        "fields": fields,
      }),
    );

    if (response.statusCode != 201) {
      throw Exception("Failed to create item: ${response.body}");
    }
  }


  /// Get List ID
  Future<String> getListId(String siteId) async {
    final url = Uri.parse(
      'https://graph.microsoft.com/v1.0/sites/$siteId/lists',
    );

    final response = await http.get(url, headers: _headers);
    _handleError(response); // Add error handling
    final data = jsonDecode(response.body);

    // FIX 1: Search by 'displayName' instead of 'EmployeeName'
    final list = (data['value'] as List).firstWhere(
      (l) => l['displayName'] == Constants.listName,
      orElse: () => null, // Use orElse to prevent crashing if not found
    );

    if (list == null) {
      throw Exception('List with name "${Constants.listName}" not found on the SharePoint site.');
    }

    // FIX 2: Return the list 'id', not its name
    return list['id'];
  }

  /// Fetch List Items
  Future<List<dynamic>> fetchListItems(
      String siteId, String listId) async {
    final url = Uri.parse(
      'https://graph.microsoft.com/v1.0/sites/$siteId/lists/$listId/items?expand=fields',
    );

    final response = await http.get(url, headers: _headers);
    _handleError(response); // Add error handling
    final data = jsonDecode(response.body);
    print(data);

    return data['value'];
  }
}
