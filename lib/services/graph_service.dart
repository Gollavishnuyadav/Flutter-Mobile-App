import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

class GraphService {
  final String accessToken;

  static const String siteId = 'katpro.sharepoint.com,ebffe0f6-6557-469e-8e5e-e5a0a4011edf,4023b0de-1207-419b-863b-1723e81e96d2';
  static const String listId = '257f25bd-f2a0-43c5-8657-ed69e9766011'; // Default Fallback

  static const String formDetailsListId = '6e829c22-223d-45d5-ae87-7658dd0f5f94';
  static const String formSectionsListId = '85559e81-1187-4291-96a9-18f4bb2ad5c7';
  static const String formTemplateListId = '8ff009c9-f55d-4af2-841b-5258e11e08ff';

  GraphService(this.accessToken);

  Map<String, String> get _headers => {
        'Authorization': 'Bearer $accessToken',
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      };

  void _handleError(http.Response response, {String? context}) {
    if (response.statusCode >= 400) {
      debugPrint('--- Graph API Error ---');
      if (context != null) debugPrint('Context: $context');
      debugPrint('Status: ${response.statusCode}');
      debugPrint('Body: ${response.body}');
      
      if (response.statusCode == 500) {
        debugPrint('TIP: A 500 General Exception is a server-side crash.');
        debugPrint('Since your columns are "Single line of text", check these common causes:');
        debugPrint('1. INTERNAL NAMES: Columns like "1a. Properly logs into KIOSK" have internal names like "_x0031_a_x002e__x0020_Properly_x002".');
        debugPrint('   Go to List Settings -> Click the Column -> Check the URL for "&Field=XXXX". Use THAT XXXX value in your Template List.');
        debugPrint('2. NO BOOLEANS: Ensure you are sending "Yes" (string) not true (bool). I updated the screen to handle this.');
      }
      
      try {
        final error = jsonDecode(response.body);
        String message = 'Bad Request';
        if (error['error'] != null) {
          message = error['error']['message'] ?? 'Bad Request';
          if (error['error']['innerError'] != null && error['error']['innerError']['message'] != null) {
            message = error['error']['innerError']['message'];
          }
        }
        throw Exception('Graph API Error (${response.statusCode}): $message');
      } catch (e) {
        if (e is Exception && e.toString().contains('Graph API Error')) rethrow;
        throw Exception('Graph API Error (${response.statusCode}): ${response.reasonPhrase}');
      }
    }
  }

  Future<String> getSiteId() async => siteId;
  Future<String> getListId(String siteId) async => listId;

  Future<List<dynamic>> fetchListItems(String sId, String lId) async {
    List<dynamic> allItems = [];
    String? nextUrl = 'https://graph.microsoft.com/v1.0/sites/$sId/lists/$lId/items?expand=fields';

    while (nextUrl != null) {
      final response = await http.get(Uri.parse(nextUrl), headers: _headers);
      _handleError(response, context: 'Fetching items from $lId');
      final data = jsonDecode(response.body);
      if (data['value'] != null) {
        allItems.addAll(data['value']);
      }
      nextUrl = data['@odata.nextLink'];
    }
    return allItems;
  }

  Future<List<dynamic>> fetchFormDetails() async => fetchListItems(siteId, formDetailsListId);

  Future<void> createFormSubmission({
    required String siteId,
    required String listId,
    required Map<String, dynamic> fields,
  }) async {
    final url = Uri.parse('https://graph.microsoft.com/v1.0/sites/$siteId/lists/$listId/items');
    final body = jsonEncode({"fields": fields});
    
    // Log the submission attempt for debugging
    debugPrint('Submitting to List: $listId');
    debugPrint('Payload JSON: $body');
    
    final response = await http.post(
      url,
      headers: _headers,
      body: body,
    );
    
    _handleError(response, context: 'Form Submission ($listId)');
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
    _handleError(response, context: 'Updating list item $itemId');
  }
}
