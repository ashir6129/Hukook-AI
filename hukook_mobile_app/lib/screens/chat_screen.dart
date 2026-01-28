import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hukook_mobile_app/models/message.dart';
import 'package:hukook_mobile_app/models/conversation.dart';
import 'package:hukook_mobile_app/services/api_service.dart';
import 'package:hukook_mobile_app/services/chat_storage_service.dart';
import 'package:hukook_mobile_app/theme/app_theme.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'dart:async';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final ApiService _apiService = ApiService();
  
  List<Conversation> _conversations = [];
  Conversation? _currentConversation;
  bool _isLoading = false;
  int _secondsElapsed = 0;
  
  String _selectedModel = "Groq";
  final List<String> _models = ["Groq", "Gemini", "Hugging Face", "OpenRouter"];

  @override
  void initState() {
    super.initState();
    _loadConversations();
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadConversations() async {
    final conversations = await ChatStorageService.getAllConversations();
    setState(() => _conversations = conversations);
  }

  void _startNewChat() {
    setState(() {
      _currentConversation = null;
    });
  }

  void _selectConversation(Conversation conversation) {
    setState(() {
      _currentConversation = conversation;
    });
    Navigator.pop(context); // Close drawer
    _scrollToBottom();
  }

  Future<void> _deleteConversation(String id) async {
    await ChatStorageService.deleteConversation(id);
    await _loadConversations();
    if (_currentConversation?.id == id) {
      setState(() => _currentConversation = null);
    }
  }

  void _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    final userMessage = Message(text: text, isUser: true, timestamp: DateTime.now());
    
    // Create new conversation if needed
    if (_currentConversation == null) {
      final newConv = await ChatStorageService.createConversation(text);
      setState(() {
        _currentConversation = newConv;
        _conversations.insert(0, newConv);
      });
    }

    setState(() {
      _currentConversation!.messages.add(userMessage);
      _isLoading = true;
      _secondsElapsed = 0;
      _controller.clear();
    });

    final timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!_isLoading) {
        timer.cancel();
      } else {
        setState(() {
          _secondsElapsed++;
        });
      }
    });

    _scrollToBottom();
    await ChatStorageService.updateConversation(_currentConversation!);

    try {
      // Send last 6 messages for context to save tokens
      final chatHistory = ChatStorageService.toApiFormat(
        _currentConversation!.messages.take(_currentConversation!.messages.length - 1).toList()
      );
      final response = await _apiService.askQuestion(text, chatHistory: chatHistory, model: _selectedModel);
      
      final aiMessage = Message(
        text: response['answer'],
        isUser: false,
        timestamp: DateTime.now(),
        sources: response['sources'] != null ? List<String>.from(response['sources']) : null,
      );

      setState(() {
        _currentConversation!.messages.add(aiMessage);
        _isLoading = false;
      });
      await ChatStorageService.updateConversation(_currentConversation!);
    } catch (e) {
      setState(() {
        _currentConversation!.messages.add(Message(
          text: "Connection error. Check if server is running.",
          isUser: false,
          timestamp: DateTime.now(),
        ));
        _isLoading = false;
      });
    }
    _scrollToBottom();
    await _loadConversations();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final messages = _currentConversation?.messages ?? [];
    
    return Scaffold(
      appBar: AppBar(
        title: Text(_currentConversation?.title ?? 'Justice Chat 💬'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            onPressed: _startNewChat,
            tooltip: 'New Chat',
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.psychology_outlined),
            tooltip: 'Choose AI Brain',
            onSelected: (String model) {
              setState(() {
                _selectedModel = model;
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Switched to $model Brain 🧠'), duration: const Duration(seconds: 1)),
              );
            },
            itemBuilder: (BuildContext context) {
              return _models.map((String model) {
                return PopupMenuItem<String>(
                  value: model,
                  child: Row(
                    children: [
                      Icon(
                        model == _selectedModel ? Icons.check_circle : Icons.circle_outlined,
                        color: model == _selectedModel ? HukookTheme.emeraldGreen : Colors.grey,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Text(model),
                    ],
                  ),
                );
              }).toList();
            },
          ),
        ],
      ),
      drawer: _buildSidebar(),
      body: Column(
        children: [
          if (messages.isEmpty)
            Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.chat_bubble_outline, size: 60, color: Colors.grey.shade300),
                    const SizedBox(height: 20),
                    Text('Ask anything about Human Rights!', style: TextStyle(color: Colors.grey.shade500, fontSize: 16)),
                    const SizedBox(height: 8),
                    Text('e.g., "What are my rights upon arrest?"', style: TextStyle(color: Colors.grey.shade400, fontSize: 14)),
                  ],
                ),
              ),
            )
          else
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(15),
                itemCount: messages.length,
                itemBuilder: (context, index) => _ChatBubble(message: messages[index]),
              ),
            ),
          if (_isLoading)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
              child: Column(
                children: [
                  const SpinKitThreeBounce(color: HukookTheme.emeraldGreen, size: 20),
                  const SizedBox(height: 8),
                  Text(
                    _secondsElapsed > 5 
                      ? "Hang tight! Fetching legal data... (${_secondsElapsed}s)" 
                      : "Justice AI is thinking... (${_secondsElapsed}s)",
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),
          _buildInputArea(),
        ],
      ),
    );
  }

  Widget _buildSidebar() {
    return Drawer(
      child: Column(
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(color: HukookTheme.emeraldGreen),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const Text('Chat History', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text('${_conversations.length} conversations', style: TextStyle(color: Colors.white.withOpacity(0.8))),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.add_circle, color: HukookTheme.emeraldGreen),
            title: const Text('New Chat'),
            onTap: () {
              _startNewChat();
              Navigator.pop(context);
            },
          ),
          const Divider(),
          Expanded(
            child: _conversations.isEmpty
                ? const Center(child: Text('No conversations yet', style: TextStyle(color: Colors.grey)))
                : ListView.builder(
                    itemCount: _conversations.length,
                    itemBuilder: (context, index) {
                      final conv = _conversations[index];
                      final isSelected = conv.id == _currentConversation?.id;
                      return ListTile(
                        selected: isSelected,
                        selectedTileColor: HukookTheme.emeraldGreen.withOpacity(0.1),
                        leading: const Icon(Icons.chat_bubble_outline),
                        title: Text(conv.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                        subtitle: Text('${conv.messages.length} messages', style: const TextStyle(fontSize: 12)),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline, size: 20),
                          onPressed: () => _deleteConversation(conv.id),
                        ),
                        onTap: () => _selectConversation(conv),
                      );
                    },
                  ),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.delete_forever, color: Colors.red),
            title: const Text('Clear All History', style: TextStyle(color: Colors.red)),
            onTap: () async {
              await ChatStorageService.clearAllHistory();
              await _loadConversations();
              setState(() => _currentConversation = null);
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 5, offset: const Offset(0, -2))],
      ),
      child: SafeArea(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: _controller,
                maxLines: null,
                minLines: 1,
                style: const TextStyle(color: Colors.black, fontSize: 16),
                decoration: InputDecoration(
                  hintText: 'Type your question...',
                  hintStyle: TextStyle(color: Colors.grey.shade400),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(25),
                    borderSide: BorderSide.none,
                  ),
                  fillColor: Colors.grey.shade100,
                  filled: true,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                ),
                onSubmitted: (_) => _sendMessage(),
              ),
            ),
            const SizedBox(width: 8),
            FloatingActionButton(
              mini: true,
              elevation: 0,
              backgroundColor: HukookTheme.emeraldGreen,
              onPressed: _sendMessage,
              child: const Icon(Icons.send, color: Colors.white, size: 20),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  final Message message;
  const _ChatBubble({required this.message});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPress: () {
        Clipboard.setData(ClipboardData(text: message.text));
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Copied!'), duration: Duration(seconds: 1)),
        );
      },
      child: Align(
        alignment: message.isUser ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          margin: const EdgeInsets.only(bottom: 15),
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: message.isUser ? HukookTheme.emeraldGreen : Colors.grey.shade100,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(20),
              topRight: const Radius.circular(20),
              bottomLeft: Radius.circular(message.isUser ? 20 : 0),
              bottomRight: Radius.circular(message.isUser ? 0 : 20),
            ),
          ),
          constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.85),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SelectableText(
                message.text,
                style: TextStyle(color: message.isUser ? Colors.white : Colors.black, fontSize: 15),
              ),
              if (message.sources != null && message.sources!.isNotEmpty) ...[
                const Divider(height: 20, color: Colors.black12),
                const Text('Sources:', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.black54)),
                for (var s in message.sources!)
                  Text('• $s', style: const TextStyle(fontSize: 10, color: HukookTheme.emeraldGreen, fontWeight: FontWeight.bold)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
