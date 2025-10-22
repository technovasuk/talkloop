import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../domain/contact_entity.dart';
import '../../infrastructure/contact_service.dart';
import '../../../chat/domain/chat_entity.dart';
import '../../../sms/presentation/pages/sms_dialog.dart';
import '../../../sms/domain/sms_entity.dart';

class ContactsPage extends ConsumerStatefulWidget {
  const ContactsPage({super.key});

  @override
  ConsumerState<ContactsPage> createState() => _ContactsPageState();
}

class _ContactsPageState extends ConsumerState<ContactsPage> {
  final ContactService _contactService = ContactService();
  final TextEditingController _searchController = TextEditingController();

  List<ContactEntity> _contacts = [];
  List<ContactEntity> _filteredContacts = [];
  bool _isLoading = false;
  bool _hasImported = false;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() {
      _filteredContacts = _contactService.searchContacts(
        _contacts,
        _searchController.text,
      );
    });
  }

  Future<void> _importContacts() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final contacts = await _contactService.importAllContacts();
      setState(() {
        _contacts = contacts;
        _filteredContacts = contacts;
        _hasImported = true;
        _isLoading = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Successfully imported ${contacts.length} contacts'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to import contacts: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _makeCall(String phoneNumber) {
    context.push('/dial?number=$phoneNumber');
  }

  void _startChat(String phoneNumber, String name) {
    // Create a chat entity for the contact
    final chat = ChatEntity(
      id: phoneNumber,
      name: name,
      lastMessage: 'Start a conversation',
      lastMessageTime: DateTime.now(),
      unreadCount: 0,
      isGroup: false,
      participants: [phoneNumber],
    );

    context.push('/chat', extra: {'chat': chat});
  }

  void _sendSms(String phoneNumber, String name) {
    showDialog(
      context: context,
      builder: (context) => SmsDialog(
        recipientNumber: phoneNumber,
        recipientName: name,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (!_hasImported) {
      _importContacts();
    }
    return Scaffold(
      backgroundColor:
          isDark ? const Color(0xFF0D1117) : const Color(0xFFF0F2F5),
      appBar: AppBar(
        title: Row(
          children: [
            Image.asset(
              'assets/images/talkloop.png',
              color:
                  Theme.of(context).brightness == Brightness.dark
                      ? null
                      : Colors.white,
              height: 40,
              width: 60,
            ),
            const Text(
              'Contacts',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
            ),
          ],
        ),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_ic_call),
            onPressed: () => context.push('/dial'),
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: Column(
        children: [
          // Import button and search bar
          Container(
            padding: const EdgeInsets.all(16),
            color: isDark ? const Color(0xFF1F1F1F) : Colors.white,
            child: Column(
              children: [
                /*
                if (!_hasImported)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _isLoading ? null : _importContacts,
                      icon: _isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.import_contacts),
                      label: Text(_isLoading ? 'Importing...' : 'Import All Contacts'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(context).primaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),*/
                if (_hasImported) ...[
                  const SizedBox(height: 8),
                  TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search contacts...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                      filled: true,
                      fillColor:
                          isDark
                              ? const Color(0xFF2F2F2F)
                              : const Color(0xFFF5F5F5),
                    ),
                  ),
                ],
              ],
            ),
          ),

          // Contacts list
          Expanded(child: _buildContactsList(isDark)),
        ],
      ),
    );
  }

  Widget _buildContactsList(bool isDark) {
    if (!_hasImported) {
      return _buildEmptyState(isDark);
    }

    if (_filteredContacts.isEmpty) {
      return _buildNoResultsState(isDark);
    }

    return ListView.builder(
      itemCount: _filteredContacts.length,
      itemBuilder: (context, index) {
        final contact = _filteredContacts[index];
        return _buildContactItem(contact, isDark);
      },
    );
  }

  Widget _buildContactItem(ContactEntity contact, bool isDark) {
    return Container(
      color: isDark ? const Color(0xFF1F1F1F) : Colors.white,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          radius: 24,
          backgroundColor:
              isDark ? const Color(0xFF2F2F2F) : const Color(0xFFE0E0E0),
          backgroundImage:
              contact.avatar != null ? NetworkImage(contact.avatar!) : null,
          child:
              contact.avatar == null
                  ? Text(
                    contact.name.isNotEmpty
                        ? contact.name[0].toUpperCase()
                        : '?',
                    style: TextStyle(
                      color: isDark ? Colors.white : Colors.black,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  )
                  : null,
        ),
        title: Text(
          contact.name,
          style: TextStyle(
            color: isDark ? Colors.white : const Color(0xFF424242),
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              contact.phoneNumber,
              style: TextStyle(
                color: isDark ? const Color(0xFF9E9E9E) : const Color(0xFF757575),
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: NumberType.detectNumberType(contact.phoneNumber) == SmsType.sip 
                    ? Colors.blue.withOpacity(0.1)
                    : Colors.green.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                NumberType.detectNumberType(contact.phoneNumber) == SmsType.sip ? 'SIP' : 'GSM',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  color: NumberType.detectNumberType(contact.phoneNumber) == SmsType.sip 
                      ? Colors.blue 
                      : Colors.green,
                ),
              ),
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.phone, color: Colors.green),
              onPressed: () => _makeCall(contact.phoneNumber),
              tooltip: 'Call',
            ),
            IconButton(
              icon: const Icon(Icons.message, color: Colors.orange),
              onPressed: () => _sendSms(contact.phoneNumber, contact.name),
              tooltip: 'Send SMS',
            ),
            IconButton(
              icon: const Icon(Icons.chat, color: Colors.blue),
              onPressed: () => _startChat(contact.phoneNumber, contact.name),
              tooltip: 'Chat',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.contacts,
            size: 64,
            color: isDark ? const Color(0xFF424242) : const Color(0xFF9E9E9E),
          ),
          const SizedBox(height: 16),
          Text(
            'No contacts imported yet',
            style: TextStyle(
              color: isDark ? const Color(0xFF9E9E9E) : const Color(0xFF757575),
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap "Import All Contacts" to get started',
            style: TextStyle(
              color: isDark ? const Color(0xFF757575) : const Color(0xFF9E9E9E),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoResultsState(bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off,
            size: 64,
            color: isDark ? const Color(0xFF424242) : const Color(0xFF9E9E9E),
          ),
          const SizedBox(height: 16),
          Text(
            'No contacts found',
            style: TextStyle(
              color: isDark ? const Color(0xFF9E9E9E) : const Color(0xFF757575),
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Try a different search term',
            style: TextStyle(
              color: isDark ? const Color(0xFF757575) : const Color(0xFF9E9E9E),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}
