import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

class GraphService {
  final String accessToken;

  // Hardcoded SharePoint IDs
  static const String siteId = 'katpro.sharepoint.com,ebffe0f6-6557-469e-8e5e-e5a0a4011edf,4023b0de-1207-419b-863b-1723e81e96d2';
  static const String listId = '257f25bd-f2a0-43c5-8657-ed69e9766011'; // Submissions List

  static const String formDetailsListId = '6e829c22-223d-45d5-ae87-7658dd0f5f94';
  static const String formSectionsListId = '85559e81-1187-4291-96a9-18f4bb2ad5c7';
  static const String formTemplateListId = '8ff009c9-f55d-4af2-841b-5258e11e08ff';

  GraphService(this.accessToken);

  Map<String, String> get _headers => {
        'Authorization': 'Bearer $accessToken',
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      };

  void _handleError(http.Response response) {
    if (response.statusCode >= 400) {
      try {
        final error = jsonDecode(response.body);
        throw Exception('Graph API Error (${response.statusCode}): ${error['error']['message']}');
      } catch (_) {
        throw Exception('Graph API Error (${response.statusCode}): ${response.reasonPhrase}');
      }
    }
  }

  Future<String> getSiteId() async {
    return siteId;
  }

  Future<String> getListId(String siteId) async {
    return listId;
  }

  /// Fetches all items from a list, handling pagination
  Future<List<dynamic>> fetchListItems(String sId, String lId) async {
    List<dynamic> allItems = [];
    String? nextUrl = 'https://graph.microsoft.com/v1.0/sites/$sId/lists/$lId/items?expand=fields';

    while (nextUrl != null) {
      final response = await http.get(Uri.parse(nextUrl), headers: _headers);
      _handleError(response);
      final data = jsonDecode(response.body);
      if (data['value'] != null) {
        allItems.addAll(data['value']);
      }
      nextUrl = data['@odata.nextLink'];
    }
    return allItems;
  }

  Future<List<dynamic>> fetchFormDetails() async {
    return fetchListItems(siteId, formDetailsListId);
  }

  // Helper method to fetch and filter locally to ensure maximum reliability with SharePoint data types
  Future<List<dynamic>> fetchFormSections(String formId) async {
    return fetchListItems(siteId, formSectionsListId);
  }

  Future<List<dynamic>> fetchFormTemplate(String formId) async {
    return fetchListItems(siteId, formTemplateListId);
  }

  Future<void> createFormSubmission({
    required String siteId,
    required String listId,
    required Map<String, dynamic> fields,
  }) async {
    final url = Uri.parse('https://graph.microsoft.com/v1.0/sites/$siteId/lists/$listId/items');
    final response = await http.post(
      url,
      headers: _headers,
      body: jsonEncode({"fields": fields}),
    );
    _handleError(response);
  }

  Future<void> updateListItem({
    required String siteId,
    required String listId,
    required String itemId,
    required Map<String, dynamic> fields,
  }) async {
    final url = Uri.parse('https://graph.microsoft.com/v1.0/sites/$siteId/lists/$listId/items/$itemId/fields');
    final response = await http.patch(
      url,
      headers: _headers,
      body: jsonEncode(fields),
    );
    _handleError(response);
  }
}
