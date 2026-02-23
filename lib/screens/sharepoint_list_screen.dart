import 'package:flutter/material.dart';
import '../services/graph_service.dart';
import '../models/sharepoint_item.dart';
import 'process_list_screen.dart';
import 'safety_screen.dart';
import 'goals_screen.dart';
import 'feedback_screen.dart';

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
  int processTotal = 15; // default
  int processScore = 0;


  @override
  void initState() {
    super.initState();
    graphService = GraphService(widget.accessToken);

    loadData().then((items) {
      if (items.isNotEmpty) {
        setState(() {
          employee = items.first; // take first record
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
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      /// HEADER IMAGE
                      Center(
                        child: Image.asset(
                          'assets/Home_Logo.png',
                          height: 120,
                          fit: BoxFit.contain,
                        ),
                      ),

                      const SizedBox(height: 16),

                      /// TITLE
                      const Text(
                        'Checker Lead',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 16),

                      /// EMPLOYEE CARD
                      employee == null
                          ? const Center(child: CircularProgressIndicator())
                          : _card(
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [

                            // Row 1
                            Row(
                              children: [
                                Expanded(
                                  child: _labelValue(
                                    'Employee Name',
                                    employee!.employeeName,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _labelValue(
                                    'Employee ID',
                                    employee!.employeeId,
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 16),

                            // Row 2
                            Row(
                              children: [
                                Expanded(
                                  child: _labelValue(
                                    'Supervisor Name',
                                    employee!.supervisorName,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _labelValue(
                                    'Supervisor ID',
                                    employee!.supervisorId,
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 16),

                            _labelValue(
                              'Observation Date',
                              employee!.observationDate,
                            ),

                            const SizedBox(height: 16),

                            _labelValue(
                              'Location',
                              employee!.location,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      /// PARTIAL SAVE BUTTON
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

                      /// PROCESS / SAFETY / GOALS / FEEDBACK
                      _card(
                        Column(
                          children: [
                            _navRow(
                              title: 'Process',
                              subtitle: '$processCompleted / $processTotal Completed  |  Score: $processScore',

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
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) => const SafetyScreen()),
                                );
                              },
                            ),
                            const Divider(),
                            _navRow(
                              title: 'Goals and Results',
                              subtitle: '0 / 4 Questions Completed',
                              required: false,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) => const GoalsScreen()),
                                );
                              },
                            ),
                            const Divider(),
                            _navRow(
                              title: 'Employee Feedback',
                              subtitle: '0 / 5 Questions Completed',
                              required: false,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) =>
                                      const FeedbackScreen()),
                                );
                              },
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      /// DECLARATION TITLE
                      const Text(
                        'EMPLOYEE DECLARATION',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey,
                          letterSpacing: 0.8,
                        ),
                      ),

                      const SizedBox(height: 12),

                      /// DECLARATION CARD
                      _card(
                        Column(
                          children: const [
                            _keyValueRow('Employee Name', 'Peter Jack'),
                            Divider(),
                            _keyValueRow('Employee ID', 'FL001094'),
                            Divider(),
                            _keyValueRow('Supervisor Name', 'Golla Yadav'),
                            Divider(),
                            _keyValueRow('Supervisor ID', 'FT019505'),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      /// SAVE BUTTON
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

                            final graphService = GraphService(widget.accessToken);

                            final siteId = await graphService.getSiteId();
                            const listId = "ba6c213f-53b2-45fe-bea1-cc150613ff8b";

                            Map<String, dynamic> fields = {

                              /// Observation Date
                              "Title": employee?.observationDate ?? "",

                              /// Employee Details
                              "field_2": employee?.employeeName ?? "",
                              "field_3": employee?.employeeId ?? "",
                              "field_4": employee?.supervisorName ?? "",
                              "field_5": employee?.supervisorId ?? "",
                              "field_0": employee?.location ?? "",
                            };

                            /// Map Questions Dynamically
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

/// =======================
/// REUSABLE WIDGETS
/// =======================

Widget _card(Widget child) {
  return Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: const [
        BoxShadow(
          color: Colors.black12,
          blurRadius: 8,
          offset: Offset(0, 4),
        ),
      ],
    ),
    child: child,
  );
}

class _labelValue extends StatelessWidget {
  final String label;
  final String value;
  const _labelValue(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

class _navRow extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool required;
  final VoidCallback onTap;

  const _navRow({
    required this.title,
    required this.subtitle,
    required this.required,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.redAccent, width: 2),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (required)
                        Container(
                          margin: const EdgeInsets.only(left: 8),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.redAccent,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'Required',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right),
          ],
        ),
      ),
    );
  }
}

class _keyValueRow extends StatelessWidget {
  final String label;
  final String value;
  const _keyValueRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Text(
            value,
            style: const TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
