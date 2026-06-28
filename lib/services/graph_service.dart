import 'dart:convert';
import 'package:http/http.dart' as http;

class GraphService {
  final String accessToken;

  // Hardcoded SharePoint IDs as requested
  static const String siteId = 'katpro.sharepoint.com,ebffe0f6-6557-469e-8e5e-e5a0a4011edf,4023b0de-1207-419b-863b-1723e81e96d2';
  static const String listId = '257f25bd-f2a0-43c5-8657-ed69e9766011';

  GraphService(this.accessToken);

  Map<String, String> get _headers => {
        'Authorization': 'Bearer $accessToken',
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      };

  void _handleError(http.Response response) {
    if (response.statusCode >= 400) {
      final error = jsonDecode(response.body);
      throw Exception('Graph API Error (${response.statusCode}): ${error['error']['message']}');
    }
  }

  Future<String> getSiteId() async {
    return siteId;
  }

  Future<String> getListId(String siteId) async {
    return listId;
  }

  Future<List<dynamic>> fetchListItems(String sId, String lId) async {
    final url = Uri.parse('https://graph.microsoft.com/v1.0/sites/$siteId/lists/$listId/items?expand=fields');
    final response = await http.get(url, headers: _headers);
    _handleError(response);
    return jsonDecode(response.body)['value'];
  }

  Future<void> createFormSubmission({
    required String siteId,
    required String listId,
    required Map<String, dynamic> fields,
  }) async {
    final url = Uri.parse('https://graph.microsoft.com/v1.0/sites/${GraphService.siteId}/lists/${GraphService.listId}/items');
    final response = await http.post(
      url,
      headers: _headers,
      body: jsonEncode({"fields": fields}),
    );
    _handleError(response);
  }

  /// 🔹 Method to update an existing item in SharePoint
  Future<void> updateListItem({
    required String siteId,
    required String listId,
    required String itemId,
    required Map<String, dynamic> fields,
  }) async {
    final url = Uri.parse('https://graph.microsoft.com/v1.0/sites/${GraphService.siteId}/lists/${GraphService.listId}/items/$itemId/fields');
    final response = await http.patch(
      url,
      headers: _headers,
      body: jsonEncode(fields),
    );
    _handleError(response);
  }
}
