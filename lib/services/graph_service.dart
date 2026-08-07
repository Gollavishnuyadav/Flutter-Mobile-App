import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

class GraphService {
  final String accessToken;

  static const String siteId = 'katpro.sharepoint.com,ebffe0f6-6557-469e-8e5e-e5a0a4011edf,4023b0de-1207-419b-863b-1723e81e96d2';
  static const String listId = '257f25bd-f2a0-43c5-8657-ed69e9766011'; 

  static const String formDetailsListId = '6e829c22-223d-45d5-ae87-7658dd0f5f94';
  static const String formSectionsListId = '85559e81-1187-4291-96a9-18f4bb2ad5c7';
  static const String formTemplateListId = '8ff009c9-f55d-4af2-841b-5258e11e08ff';
  
  static const String employeeListId = '51af1dea-4d57-43e4-b622-3f5590d95996';
  static const String onDemandTargetListId = '257f25bd-f2a0-43c5-8657-ed69e9766011';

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
      
      try {
        final error = jsonDecode(response.body);
        String message = 'Bad Request';
        if (error['error'] != null) {
          message = error['error']['message'] ?? 'Bad Request';
        }
        throw Exception('Graph API Error (${response.statusCode}): $message');
      } catch (e) {
        throw Exception('Graph API Error (${response.statusCode}): ${response.reasonPhrase}');
      }
    }
  }

  Future<String> getSiteId() async => siteId;
  Future<String> getListId(String siteId) async => listId;

  Future<List<dynamic>> fetchListItems(String sId, String lId, {String? filter}) async {
    List<dynamic> allItems = [];
    String url = 'https://graph.microsoft.com/v1.0/sites/$sId/lists/$lId/items?expand=fields';
    if (filter != null) {
      url += '&$filter';
    }

    String? nextUrl = url;

    while (nextUrl != null) {
      final response = await http.get(Uri.parse(nextUrl), headers: _headers)
          .timeout(const Duration(seconds: 30));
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
    
    debugPrint('Submitting to List: $listId');
    debugPrint('Payload: $body');

    final response = await http.post(
      url,
      headers: _headers,
      body: body,
    ).timeout(const Duration(seconds: 30));
    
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
    ).timeout(const Duration(seconds: 30));
    _handleError(response, context: 'Updating list item $itemId');
  }
}
