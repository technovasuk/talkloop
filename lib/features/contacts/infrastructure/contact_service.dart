import 'package:permission_handler/permission_handler.dart';
import 'package:fast_contacts/fast_contacts.dart';
import '../domain/contact_entity.dart';

class ContactService {
  static const String _permissionDeniedMessage = 'Contacts permission denied. Please enable it in settings.';
  static const String _importErrorMessage = 'Failed to import contacts. Please try again.';

  /// Check if contacts permission is granted
  Future<bool> hasContactsPermission() async {
    final status = await Permission.contacts.status;
    return status.isGranted;
  }

  /// Request contacts permission
  Future<bool> requestContactsPermission() async {
    final status = await Permission.contacts.request();
    return status.isGranted;
  }

  /// Import all contacts from device
  Future<List<ContactEntity>> importAllContacts() async {
    try {
      // Check permission first
      if (!await hasContactsPermission()) {
        final granted = await requestContactsPermission();
        if (!granted) {
          throw Exception(_permissionDeniedMessage);
        }
      }

      // Get all contacts from device
      final deviceContacts = await FastContacts.getAllContacts();

      // Convert to our ContactEntity format
      final contacts = <ContactEntity>[];
      
      for (final deviceContact in deviceContacts) {
        // Get the first phone number if available
        String? phoneNumber;
        if (deviceContact.phones.isNotEmpty) {
          phoneNumber = deviceContact.phones.first.number;
        }

        // Skip contacts without phone numbers
        if (phoneNumber == null || phoneNumber.isEmpty) continue;

        // Clean phone number (remove spaces, dashes, etc.)
        phoneNumber = _cleanPhoneNumber(phoneNumber);

        final contact = ContactEntity(
          id: deviceContact.id,
          name: deviceContact.displayName.isNotEmpty ? deviceContact.displayName : 'Unknown',
          phoneNumber: phoneNumber,
          email: deviceContact.emails.isNotEmpty 
              ? deviceContact.emails.first.address 
              : null,
          avatar: null, // Avatar handling can be added later if needed
        );

        contacts.add(contact);
      }

      return contacts;
    } catch (e) {
      throw Exception('$_importErrorMessage: ${e.toString()}');
    }
  }

  /// Clean phone number by removing non-digit characters except +
  String _cleanPhoneNumber(String phoneNumber) {
    // Remove all non-digit characters except +
    final cleaned = phoneNumber.replaceAll(RegExp(r'[^\d+]'), '');
    
    // If it starts with +, keep it, otherwise ensure it's a valid number
    if (cleaned.startsWith('+')) {
      return cleaned;
    }
    
    // If it's a 10-digit number, assume it's US format
    if (cleaned.length == 10) {
      return '+1$cleaned';
    }
    
    // If it's an 11-digit number starting with 1, add +
    if (cleaned.length == 11 && cleaned.startsWith('1')) {
      return '+$cleaned';
    }
    
    return cleaned;
  }

  /// Search contacts by name or phone number
  List<ContactEntity> searchContacts(List<ContactEntity> contacts, String query) {
    if (query.isEmpty) return contacts;
    
    final lowercaseQuery = query.toLowerCase();
    return contacts.where((contact) {
      return contact.name.toLowerCase().contains(lowercaseQuery) ||
             contact.phoneNumber.contains(query);
    }).toList();
  }
}
