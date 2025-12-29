import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:language_detector/language_detector.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';

void main() => runApp(SupplyChainChatbotApp());

class SupplyChainChatbotApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Supply Chain Chatbot',
      theme: ThemeData(
        primarySwatch: Colors.cyan,
        scaffoldBackgroundColor: Colors.cyan.shade50,
      ),
      home: ChatPage(),
    );
  }
}

class Message {
  final String text;
  final bool isUser;
  Message({required this.text, required this.isUser});
}

class ChatPage extends StatefulWidget {
  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final _messages = <Message>[];
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  bool _isLoading = false;

  late stt.SpeechToText _speech;
  bool _isListening = false;
  final FlutterTts _flutterTts = FlutterTts();
  bool _isSpeaking = false;

  final _apiKey =
      "AIzaSyDIxSsi8U9ZWFtyskQxabv5gpN0umBUCsc"; // 🔑 Replace with your Gemini API key
  final _endpoint =
      "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent";

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
    _initTTS();
    _messages.add(
      Message(
        text:
            "👋 Hello! I’m your multilingual Supply Chain Assistant.How can I you help you?",
        isUser: false,
      ),
    );
  }

  void _initTTS() async {
    await _flutterTts.setLanguage("en-US");
    await _flutterTts.setPitch(1.0);
    _flutterTts.setStartHandler(() => setState(() => _isSpeaking = true));
    _flutterTts.setCompletionHandler(() => setState(() => _isSpeaking = false));
    _flutterTts.setErrorHandler((msg) => setState(() => _isSpeaking = false));
  }

  Future<void> _speak(String text, String lang) async {
    await _flutterTts.stop();
    switch (lang) {
      case "hi":
        await _flutterTts.setLanguage("hi-IN");
        break;
      case "mr":
        await _flutterTts.setLanguage("mr-IN");
        break;
      default:
        await _flutterTts.setLanguage("en-US");
    }
    await _flutterTts.speak(text);
  }

  Future<void> _stopSpeaking() async {
    await _flutterTts.stop();
    setState(() => _isSpeaking = false);
  }

  /// ✅ Language Detection (works for v1.0.1)
  Future<String> _detectLanguage(String text) async {
    try {
      final code = await LanguageDetector.getLanguageCode(content: text);
      if (code.startsWith('hi')) return 'hi';
      if (code.startsWith('mr')) return 'mr';
      return 'en';
    } catch (e) {
      return 'en';
    }
  }

  Future<String> _askGemini(String userText, String targetLang) async {
    final systemPrompt = """
You are a multilingual Supply Chain Assistant.
Always reply in the same language as the user’s message.
Supported: English, Hindi, Marathi.
If unrelated to supply chain, reply exactly:
"I am trained only for supply chain questions. Ask me about supply chain"
Keep tone simple and conversational.
""";

    final body = jsonEncode({
      "contents": [
        {
          "role": "user",
          "parts": [
            {"text": "$systemPrompt\n\nUser ($targetLang): $userText"},
          ],
        },
      ],
    });

    try {
      final response = await http.post(
        Uri.parse("$_endpoint?key=$_apiKey"),
        headers: {"Content-Type": "application/json"},
        body: body,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final text =
            data["candidates"]?[0]?["content"]?["parts"]?[0]?["text"] ?? "";
        return text.isEmpty ? "No response from Gemini." : text.trim();
      } else {
        return "Error ${response.statusCode}: ${response.body}";
      }
    } catch (e) {
      return "Error contacting Gemini: $e";
    }
  }

  Future<void> _send() async {
    final userText = _controller.text.trim();
    if (userText.isEmpty || _isLoading) return;

    await _stopSpeaking();

    setState(() {
      _messages.add(Message(text: userText, isUser: true));
      _controller.clear();
      _isLoading = true;
    });

    await Future.delayed(const Duration(milliseconds: 100));
    _scrollToBottom();

    final lang = await _detectLanguage(userText);
    final reply = await _askGemini(userText, lang);

    setState(() {
      _messages.add(Message(text: reply, isUser: false));
      _isLoading = false;
    });

    _scrollToBottom();
    await _speak(reply, lang);
  }

  Future<void> _listen() async {
    if (!_isListening) {
      bool available = await _speech.initialize(
        onStatus: (val) {
          if (val == "done") setState(() => _isListening = false);
        },
        onError: (val) => setState(() => _isListening = false),
      );
      if (available) {
        setState(() => _isListening = true);
        _speech.listen(
          onResult: (val) {
            setState(() {
              _controller.text = val.recognizedWords;
            });
          },
        );
      }
    } else {
      setState(() => _isListening = false);
      _speech.stop();
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 80,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  // 🌈 --- UI START ---

  Widget _userBubble(String text) => Container(
    padding: const EdgeInsets.all(14),
    margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
    decoration: BoxDecoration(
      gradient: LinearGradient(
        colors: [Colors.cyan.shade400, Colors.teal.shade600],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(18),
      boxShadow: [
        BoxShadow(
          color: Colors.cyan.withOpacity(0.3),
          blurRadius: 8,
          offset: const Offset(2, 4),
        ),
      ],
    ),
    child: Text(
      text,
      style: const TextStyle(color: Colors.white, fontSize: 15, height: 1.4),
    ),
  );

  Widget _botBubble(String text) => Container(
    padding: const EdgeInsets.all(14),
    margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
    decoration: BoxDecoration(
      color: Colors.cyan.shade50,
      borderRadius: BorderRadius.circular(18),
      boxShadow: [
        BoxShadow(
          color: Colors.teal.withOpacity(0.15),
          blurRadius: 6,
          offset: const Offset(2, 4),
        ),
      ],
    ),
    child: Text(
      text,
      style: TextStyle(color: Colors.grey.shade800, fontSize: 15, height: 1.4),
    ),
  );

  Widget _inputBar() => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    decoration: BoxDecoration(
      gradient: LinearGradient(
        colors: [Colors.cyan.shade100, Colors.teal.shade100],
      ),
      borderRadius: const BorderRadius.only(
        topLeft: Radius.circular(18),
        topRight: Radius.circular(18),
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.teal.withOpacity(0.2),
          blurRadius: 10,
          offset: const Offset(0, -3),
        ),
      ],
    ),
    child: SafeArea(
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _send(),
              decoration: InputDecoration(
                hintText: "Ask in English, Hindi, or Marathi...",
                hintStyle: TextStyle(color: Colors.teal.shade700),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          CircleAvatar(
            radius: 24,
            backgroundColor:
                _isListening ? Colors.redAccent : Colors.cyan.shade600,
            child: IconButton(
              icon: Icon(
                _isListening ? Icons.mic : Icons.mic_none,
                color: Colors.white,
              ),
              onPressed: _listen,
            ),
          ),
          const SizedBox(width: 8),
          _isSpeaking
              ? CircleAvatar(
                radius: 24,
                backgroundColor: Colors.redAccent,
                child: IconButton(
                  icon: const Icon(Icons.stop, color: Colors.white),
                  onPressed: _stopSpeaking,
                ),
              )
              : CircleAvatar(
                radius: 24,
                backgroundColor: Colors.teal.shade600,
                child: IconButton(
                  icon: const Icon(Icons.send, color: Colors.white),
                  onPressed: _send,
                ),
              ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.cyan.shade50,
      appBar: AppBar(
        elevation: 4,
        backgroundColor: Colors.cyan.shade600,
        title: Row(
          children: const [
            Icon(Icons.chat_bubble_outline, color: Colors.white),
            SizedBox(width: 8),
            Text(
              "Supply Chain Assistant",
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              itemCount: _messages.length,
              itemBuilder: (_, i) {
                final m = _messages[i];
                return Align(
                  alignment:
                      m.isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: m.isUser ? _userBubble(m.text) : _botBubble(m.text),
                );
              },
            ),
          ),
          _inputBar(),
        ],
      ),
    );
  }
}
