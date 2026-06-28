import 'package:flutter/material.dart';
import '../services/graph_service.dart';
import '../models/sharepoint_item.dart';
import 'process_list_screen.dart';

class SharePointListScreen extends StatefulWidget {
  final String accessToken;
  const SharePointListScreen({super.key, required this.accessToken});

  @override
  State<SharePointListScreen> createState() => _SharePointListScreenState();
}

class _SharePointListScreenState extends State<SharePointListScreen> {
  late GraphService graphService;
  late Future<List<SharePointItem>> itemsFuture;
  List<dynamic> processQuestions = [];
  SharePointItem? employee;
  int processCompleted = 0;
  int processTotal = 5; 
  int processScore = 0;

  @override
  void initState() {
    super.initState();
    graphService = GraphService(widget.accessToken);
    _refreshData();
  }

  void _refreshData() {
    setState(() {
      itemsFuture = loadData();
    });

    itemsFuture.then((items) {
      if (items.isNotEmpty) {
        setState(() {
          employee = items.first; 
        });
      }
    });
  }

  Future<List<SharePointItem>> loadData() async {
    final siteId = await graphService.getSiteId();
    final listId = await graphService.getListId(siteId);
    final rawItems = await graphService.fetchListItems(siteId, listId);
    return rawItems.map((e) => SharePointItem.fromJson(e)).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7F9),
      appBar: AppBar(
        title: const Text('SharePoint Data'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshData,
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Image.asset(
                          'assets/Home_Logo.png',
                          height: 120,
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Checker Lead',
                        style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),

                      /// EMPLOYEE CARD
                      employee == null
                          ? const Center(child: CircularProgressIndicator())
                          : _card(
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(child: _labelValue('Employee Name', employee!.employeeName)),
                                      const SizedBox(width: 12),
                                      Expanded(child: _labelValue('Employee ID', employee!.employeeId)),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  Row(
                                    children: [
                                      Expanded(child: _labelValue('Supervisor Name', employee!.supervisorName)),
                                      const SizedBox(width: 12),
                                      Expanded(child: _labelValue('Supervisor ID', employee!.supervisorId)),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  _labelValue('Observation Date', employee!.observationDate),
                                  const SizedBox(height: 16),
                                  _labelValue('Location', employee!.location),
                                ],
                              ),
                            ),

                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton.icon(
                          onPressed: () {},
                          icon: const Icon(Icons.save_alt),
                          label: const Text('Partially Save Form'),
                        ),
                      ),
                      const SizedBox(height: 16),

                      /// NAVIGATION CARD
                      _card(
                        Column(
                          children: [
                            _navRow(
                              title: 'Process',
                              subtitle: '$processCompleted / $processTotal Completed | Score: $processScore',
                              required: true,
                              onTap: () async {
                                final result = await Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => const ProcessListScreen()),
                                );
                                if (result != null) {
                                  setState(() {
                                    processCompleted = result["completed"];
                                    processTotal = result["total"];
                                    processScore = result["score"];
                                    processQuestions = result["questions"];
                                  });
                                }
                              },
                            ),
                            const Divider(),
                            _navRow(
                              title: 'Safety',
                              subtitle: '0 / 9 Questions Completed',
                              required: true,
                              onTap: () {},
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),
                      const Text(
                        'EMPLOYEE DECLARATION',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey),
                      ),
                      const SizedBox(height: 12),
                      _card(
                        Column(
                          children: [
                            _keyValueRow('Employee Name', employee?.employeeName ?? ''),
                            const Divider(),
                            _keyValueRow('Employee ID', employee?.employeeId ?? ''),
                            const Divider(),
                            _keyValueRow('Supervisor Name', employee?.supervisorName ?? ''),
                            const Divider(),
                            _keyValueRow('Supervisor ID', employee?.supervisorId ?? ''),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      /// FINAL SAVE BUTTON
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: () async {
                            if (processQuestions.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text("Please complete Process section first")),
                              );
                              return;
                            }

                            final siteId = await graphService.getSiteId();
                            final listId = await graphService.getListId(siteId);

                            Map<String, dynamic> fields = {
                              "Title": employee?.observationDate ?? "",
                              "field_2": employee?.employeeName ?? "",
                              "field_3": employee?.employeeId ?? "",
                              "field_4": employee?.supervisorName ?? "",
                              "field_5": employee?.supervisorId ?? "",
                              "field_0": employee?.location ?? "",
                            };

                            for (var question in processQuestions) {
                              switch (question.id) {
                                case 1:
                                  fields["field_10"] = question.answer ?? "";
                                  fields["field_11"] = question.comments ?? "";
                                  break;
                                case 2:
                                  fields["field_12"] = question.answer ?? "";
                                  fields["field_13"] = question.comments ?? "";
                                  break;
                                case 3:
                                  fields["field_14"] = question.answer ?? "";
                                  fields["field_15"] = question.comments ?? "";
                                  break;
                                case 4:
                                  fields["field_16"] = question.answer ?? "";
                                  fields["field_17"] = question.comments ?? "";
                                  break;
                                case 5:
                                  fields["field_18"] = question.answer ?? "";
                                  fields["field_19"] = question.comments ?? "";
                                  break;
                              }
                            }

                            await graphService.createFormSubmission(
                              siteId: siteId,
                              listId: listId,
                              fields: fields,
                            );

                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text("Form Submitted Successfully")),
                            );
                          },
                          child: const Text('Save to SharePoint'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// REUSABLE WIDGETS
Widget _card(Widget child) {
  return Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: const [
        BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4)),
      ],
    ),
    child: child,
  );
}

Widget _labelValue(String label, String value) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.w600)),
      const SizedBox(height: 4),
      Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
    ],
  );
}

Widget _navRow({required String title, required String subtitle, required bool required, required VoidCallback onTap}) {
  return InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Container(
            width: 18, height: 18,
            decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.redAccent, width: 2)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    if (required)
                      Container(
                        margin: const EdgeInsets.only(left: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(color: Colors.redAccent, borderRadius: BorderRadius.circular(8)),
                        child: const Text('Required', style: TextStyle(color: Colors.white, fontSize: 12)),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(subtitle, style: const TextStyle(color: Colors.grey)),
              ],
            ),
          ),
          const Icon(Icons.chevron_right),
        ],
      ),
    ),
  );
}

Widget _keyValueRow(String label, String value) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 8.0),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 14)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
      ],
    ),
  );
}
