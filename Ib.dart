// File: lib/main.dart
// Dart + Flutter sample app: "Dart AI Assistant"
// Single-file demo app that shows how you could build a tool to help with:
// - Customer service replies
// - Refund approval analysis
// - Approving sample requests
// - Generating replies for negative reviews
// - Reviewing EUKA bot logs for improvement
// - Quick reply helper for Coop chat
//
// This is a *demo* that uses a MockAiService. Replace MockAiService calls
// with real API calls to your AI provider (OpenAI, Anthropic, your internal model, etc.).

import 'package:flutter/material.dart';

void main() {
  runApp(const AiAssistantApp());
}

class AiAssistantApp extends StatelessWidget {
  const AiAssistantApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Dart AI Assistant',
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _index = 0;
  final MockAiService ai = MockAiService();

  final pages = <Widget>[];

  @override
  void initState() {
    super.initState();
    pages.addAll([
      CustomerServicePage(ai: ai),
      RefundAnalyzerPage(ai: ai),
      SampleRequestsPage(ai: ai),
      NegativeReviewsPage(ai: ai),
      EukaBotTrainerPage(ai: ai),
      CoopChatHelperPage(ai: ai),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dart AI Assistant'),
      ),
      body: pages[_index],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (v) => setState(() => _index = v),
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.chat_bubble_outline), label: 'Customer'),
          BottomNavigationBarItem(icon: Icon(Icons.receipt_long), label: 'Refunds'),
          BottomNavigationBarItem(icon: Icon(Icons.inbox), label: 'Samples'),
          BottomNavigationBarItem(icon: Icon(Icons.thumb_down), label: 'Reviews'),
          BottomNavigationBarItem(icon: Icon(Icons.smart_toy), label: 'EUKA Bots'),
          BottomNavigationBarItem(icon: Icon(Icons.group), label: 'Coop Chat'),
        ],
      ),
    );
  }
}

// ---------------------- Pages ----------------------

class CustomerServicePage extends StatefulWidget {
  final MockAiService ai;
  const CustomerServicePage({Key? key, required this.ai}) : super(key: key);

  @override
  _CustomerServicePageState createState() => _CustomerServicePageState();
}

class _CustomerServicePageState extends State<CustomerServicePage> {
  final TextEditingController _controller = TextEditingController();
  String suggestion = '';

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Column(
        children: [
          const Text('Customer message (paste here):'),
          const SizedBox(height: 8),
          TextField(
            controller: _controller,
            minLines: 3,
            maxLines: 6,
            decoration: const InputDecoration(border: OutlineInputBorder()),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              ElevatedButton(
                onPressed: () async {
                  final msg = _controller.text.trim();
                  if (msg.isEmpty) return;
                  final res = await widget.ai.suggestCustomerReply(msg);
                  setState(() => suggestion = res);
                },
                child: const Text('Suggest reply'),
              ),
              const SizedBox(width: 12),
              ElevatedButton(
                onPressed: () async {
                  final msg = _controller.text.trim();
                  if (msg.isEmpty) return;
                  final tags = await widget.ai.categorizeMessage(msg);
                  showDialog(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text('Message categories'),
                      content: Text(tags.join(', ')),
                    ),
                  );
                },
                child: const Text('Categorize'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Align(alignment: Alignment.centerLeft, child: Text('AI suggestion:')),
          const SizedBox(height: 8),
          Expanded(
            child: SingleChildScrollView(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300)),
                child: Text(suggestion.isEmpty ? '(no suggestion yet)' : suggestion),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class RefundAnalyzerPage extends StatefulWidget {
  final MockAiService ai;
  const RefundAnalyzerPage({Key? key, required this.ai}) : super(key: key);

  @override
  _RefundAnalyzerPageState createState() => _RefundAnalyzerPageState();
}

class _RefundAnalyzerPageState extends State<RefundAnalyzerPage> {
  final TextEditingController _controller = TextEditingController();
  String decision = '';

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Column(
        children: [
          const Text('Refund request / chat log:'),
          const SizedBox(height: 8),
          TextField(controller: _controller, minLines: 4, maxLines: 8, decoration: const InputDecoration(border: OutlineInputBorder())),
          const SizedBox(height: 12),
          Row(
            children: [
              ElevatedButton(
                onPressed: () async {
                  final text = _controller.text.trim();
                  if (text.isEmpty) return;
                  final res = await widget.ai.analyzeRefundRequest(text);
                  setState(() => decision = res);
                },
                child: const Text('Analyze'),
              ),
              const SizedBox(width: 12),
              ElevatedButton(
                onPressed: decision.isEmpty
                    ? null
                    : () {
                        showDialog(
                          context: context,
                          builder: (_) => AlertDialog(
                            title: const Text('Auto Message'),
                            content: Text(widget.ai.generateRefundMessage(decision)),
                            actions: [
                              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
                            ],
                          ),
                        );
                      },
                child: const Text('Show message'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300)),
              child: Text(decision.isEmpty ? '(no analysis yet)' : decision),
            ),
          ),
        ],
      ),
    );
  }
}

class SampleRequestsPage extends StatefulWidget {
  final MockAiService ai;
  const SampleRequestsPage({Key? key, required this.ai}) : super(key: key);

  @override
  _SampleRequestsPageState createState() => _SampleRequestsPageState();
}

class _SampleRequestsPageState extends State<SampleRequestsPage> {
  final TextEditingController _controller = TextEditingController();
  String result = '';

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Column(
        children: [
          const Text('Sample request details:'),
          const SizedBox(height: 8),
          TextField(controller: _controller, minLines: 3, maxLines: 6, decoration: const InputDecoration(border: OutlineInputBorder())),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () async {
              final text = _controller.text.trim();
              if (text.isEmpty) return;
              final res = await widget.ai.evaluateSampleRequest(text);
              setState(() => result = res);
            },
            child: const Text('Evaluate & Suggest'),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300)),
              child: Text(result.isEmpty ? '(no evaluation yet)' : result),
            ),
          ),
        ],
      ),
    );
  }
}

class NegativeReviewsPage extends StatefulWidget {
  final MockAiService ai;
  const NegativeReviewsPage({Key? key, required this.ai}) : super(key: key);

  @override
  _NegativeReviewsPageState createState() => _NegativeReviewsPageState();
}

class _NegativeReviewsPageState extends State<NegativeReviewsPage> {
  final TextEditingController _controller = TextEditingController();
  String reply = '';
  String tone = 'Apologetic';

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Column(
        children: [
          const Text('Negative review (paste):'),
          const SizedBox(height: 8),
          TextField(controller: _controller, minLines: 3, maxLines: 6, decoration: const InputDecoration(border: OutlineInputBorder())),
          const SizedBox(height: 8),
          Row(
            children: [
              const Text('Tone:'),
              const SizedBox(width: 8),
              DropdownButton<String>(value: tone, items: const [DropdownMenuItem(value: 'Apologetic', child: Text('Apologetic')), DropdownMenuItem(value: 'Reassuring', child: Text('Reassuring')), DropdownMenuItem(value: 'Helpful', child: Text('Helpful'))], onChanged: (v) => setState(() => tone = v!)),
              const SizedBox(width: 12),
              ElevatedButton(
                onPressed: () async {
                  final text = _controller.text.trim();
                  if (text.isEmpty) return;
                  final r = await widget.ai.replyToNegativeReview(text, tone);
                  setState(() => reply = r);
                },
                child: const Text('Generate Reply'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300)),
              child: Text(reply.isEmpty ? '(no reply yet)' : reply),
            ),
          ),
        ],
      ),
    );
  }
}

class EukaBotTrainerPage extends StatefulWidget {
  final MockAiService ai;
  const EukaBotTrainerPage({Key? key, required this.ai}) : super(key: key);

  @override
  _EukaBotTrainerPageState createState() => _EukaBotTrainerPageState();
}

class _EukaBotTrainerPageState extends State<EukaBotTrainerPage> {
  final TextEditingController _controller = TextEditingController();
  String analysis = '';

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Column(
        children: [
          const Text('Paste bot conversation or transcript:'),
          const SizedBox(height: 8),
          TextField(controller: _controller, minLines: 6, maxLines: 14, decoration: const InputDecoration(border: OutlineInputBorder())),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () async {
              final text = _controller.text.trim();
              if (text.isEmpty) return;
              final res = await widget.ai.analyzeBotTranscript(text);
              setState(() => analysis = res);
            },
            child: const Text('Analyze & Suggest Improvements'),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300)),
              child: Text(analysis.isEmpty ? '(no analysis yet)' : analysis),
            ),
          ),
        ],
      ),
    );
  }
}

class CoopChatHelperPage extends StatefulWidget {
  final MockAiService ai;
  const CoopChatHelperPage({Key? key, required this.ai}) : super(key: key);

  @override
  _CoopChatHelperPageState createState() => _CoopChatHelperPageState();
}

class _CoopChatHelperPageState extends State<CoopChatHelperPage> {
  final TextEditingController _controller = TextEditingController();
  String suggestion = '';

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Column(
        children: [
          const Text('Paste Coop chat thread or message:'),
          const SizedBox(height: 8),
          TextField(controller: _controller, minLines: 3, maxLines: 6, decoration: const InputDecoration(border: OutlineInputBorder())),
          const SizedBox(height: 12),
          Row(
            children: [
              ElevatedButton(
                onPressed: () async {
                  final text = _controller.text.trim();
                  if (text.isEmpty) return;
                  final s = await widget.ai.suggestCoopReply(text);
                  setState(() => suggestion = s);
                },
                child: const Text('Suggest Reply'),
              ),
              const SizedBox(width: 12),
              ElevatedButton(
                onPressed: () async {
                  final text = _controller.text.trim();
                  if (text.isEmpty) return;
                  final sum = await widget.ai.summarizeThread(text);
                  showDialog(context: context, builder: (_) => AlertDialog(title: const Text('Thread summary'), content: Text(sum), actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))]));
                },
                child: const Text('Summarize'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300)),
              child: Text(suggestion.isEmpty ? '(no suggestion yet)' : suggestion),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------- Mock AI Service ----------------------

/// Replace this with real API calls. This class is intentionally simple
/// and deterministic so you can test UI and logic without network calls.
class MockAiService {
  Future<String> suggestCustomerReply(String message) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final cat = _quickCategory(message);
    if (cat.contains('refund')) {
      return 'Hi! I\'m sorry for the trouble. I see you\'re requesting a refund — could you please provide your order number so I can check this for you?';
    }
    if (cat.contains('shipping')) {
      return 'Thanks for reaching out — your order is on the way. Can you confirm your shipping address so I can verify the tracking?';
    }
    return 'Thanks for contacting us! Can you share a bit more detail about the issue so I can help?';
  }

  Future<List<String>> categorizeMessage(String message) async {
    await Future.delayed(const Duration(milliseconds: 150));
    final cats = <String>{};
    final l = message.toLowerCase();
    if (l.contains('refund') || l.contains('return')) cats.add('refund');
    if (l.contains('late') || l.contains('shipping') || l.contains('tracking')) cats.add('shipping');
    if (l.contains('sample')) cats.add('sample request');
    if (l.contains('broken') || l.contains('damage') || l.contains('not working')) cats.add('product issue');
    if (cats.isEmpty) cats.add('general');
    return cats.toList();
  }

  Future<String> analyzeRefundRequest(String text) async {
    await Future.delayed(const Duration(milliseconds: 350));
    final l = text.toLowerCase();
    final reasons = <String>[];
    if (l.contains('wrong item')) reasons.add('Wrong item shipped');
    if (l.contains('not delivered') || l.contains('never arrived') || l.contains('late')) reasons.add('Delivery issue');
    if (l.contains('damaged') || l.contains('broken')) reasons.add('Damaged item');
    if (l.contains('changed my mind') || l.contains('dont want')) reasons.add('Customer remorse');

    if (reasons.isEmpty) return 'Needs manual review: not enough evidence to auto-approve.\nSuggested checks: order date, shipping status, photos of the item.';

    // simple rule set
    if (reasons.contains('Damaged item') || reasons.contains('Wrong item shipped') || reasons.contains('Delivery issue')) {
      return 'Auto-approve recommended: Reason(s) detected: ${reasons.join(', ')}.';
    }

    return 'Manual review recommended: Reason(s) detected: ${reasons.join(', ')}.';
  }

  String generateRefundMessage(String analysis) {
    if (analysis.startsWith('Auto-approve')) {
      return 'We\'re sorry for the issue. We have approved your refund and it will be processed within 5-7 business days. If you have further questions, reply to this message.';
    }
    return 'Thanks for contacting us. We need a couple more details to process your request: please send a photo of the item and your order number.';
  }

  Future<String> evaluateSampleRequest(String text) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final l = text.toLowerCase();
    final highValue = l.contains('retailer') || l.contains('large order') || l.contains('partnership') || l.contains('distributor');
    final urgent = l.contains('urgent') || l.contains('asap');
    return 'Recommendation: ${highValue ? 'High priority' : 'Standard priority'}${urgent ? ' — mark as urgent' : ''}.\nSuggested reply: ${highValue ? 'Thank you — we\'d love to discuss partnership. Can we schedule a quick call?' : 'Thanks for your interest — we\'ll review and send next steps.'}';
  }

  Future<String> replyToNegativeReview(String review, String tone) async {
    await Future.delayed(const Duration(milliseconds: 250));
    final base = 'Hi — we\'re really sorry to hear about your experience. We take this seriously and would like to make it right.';
    if (tone == 'Apologetic') return '$base Could you DM us your order number so we can investigate and issue a refund if appropriate?';
    if (tone == 'Reassuring') return 'We\'re sorry to hear this. We value your experience and will investigate immediately. Please DM us your order number and we\'ll follow up quickly.';
    return 'Thanks for the feedback. Can you share details (order number, photos) so we can troubleshoot and offer a solution?';
  }

  Future<String> analyzeBotTranscript(String transcript) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final failures = <String>[];
    final l = transcript.toLowerCase();
    if (l.contains('not sure') || l.contains('i dont understand') || l.contains('i\'m not able')) failures.add('Confusing bot turns');
    if (l.contains('escalate') || l.contains('human')) failures.add('Too many escalations');
    if (l.contains('loop') || l.contains('repeated')) failures.add('Repeating answers');

    if (failures.isEmpty) return 'Transcript looks ok. Suggestions: add clearer fallback messages and quick paths to refunds or human handoff.';
    return 'Detected issues: ${failures.join(', ')}. Suggestions:\n- Improve fallback message to request specific info (order #).\n- Add one-click escalations only when needed.\n- Shorten multi-step dialogs.';
  }

  Future<String> suggestCoopReply(String thread) async {
    await Future.delayed(const Duration(milliseconds: 180));
    // very small heuristic
    if (thread.toLowerCase().contains('who will')) return 'I can take this — assigning to myself. I\'ll update in 30 minutes.';
    return 'Thanks for the update — noted. I\'ll follow up with the customer and post results here.';
  }

  Future<String> summarizeThread(String thread) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final lines = thread.split('\n').where((s) => s.trim().isNotEmpty).toList();
    if (lines.isEmpty) return '(empty thread)';
    final sample = lines.take(3).join(' • ');
    return 'Summary (top lines): $sample \nTotal messages: ${lines.length}';
  }

  String _quickCategory(String message) {
    final l = message.toLowerCase();
    if (l.contains('refund') || l.contains('return')) return 'refund';
    if (l.contains('shipping') || l.contains('tracking') || l.contains('late')) return 'shipping';
    return 'general';
  }
}

// End of file
