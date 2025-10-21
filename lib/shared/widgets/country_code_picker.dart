import 'package:flutter/material.dart';

class Country {
  final String name;
  final String code;
  final String dialCode;
  final String flag;

  const Country({
    required this.name,
    required this.code,
    required this.dialCode,
    required this.flag,
  });
}

class CountryCodePicker extends StatefulWidget {
  final Country? selectedCountry;
  final Function(Country) onCountryChanged;
  final bool enabled;

  const CountryCodePicker({
    super.key,
    this.selectedCountry,
    required this.onCountryChanged,
    this.enabled = true,
  });

  @override
  State<CountryCodePicker> createState() => _CountryCodePickerState();
}

class _CountryCodePickerState extends State<CountryCodePicker> {
  Country? _selectedCountry;
  late List<Country> _countries;

  @override
  void initState() {
    super.initState();
    _countries = _getCountries();
    _selectedCountry = widget.selectedCountry ?? _countries.first;
  }

  @override
  void didUpdateWidget(CountryCodePicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedCountry != oldWidget.selectedCountry) {
      _selectedCountry = widget.selectedCountry;
    }
  }

  List<Country> _getCountries() {
    return [
      const Country(name: 'United States', code: 'US', dialCode: '+1', flag: '🇺🇸'),
      const Country(name: 'Canada', code: 'CA', dialCode: '+1', flag: '🇨🇦'),
      const Country(name: 'United Kingdom', code: 'GB', dialCode: '+44', flag: '🇬🇧'),
      const Country(name: 'Australia', code: 'AU', dialCode: '+61', flag: '🇦🇺'),
      const Country(name: 'Germany', code: 'DE', dialCode: '+49', flag: '🇩🇪'),
      const Country(name: 'France', code: 'FR', dialCode: '+33', flag: '🇫🇷'),
      const Country(name: 'Italy', code: 'IT', dialCode: '+39', flag: '🇮🇹'),
      const Country(name: 'Spain', code: 'ES', dialCode: '+34', flag: '🇪🇸'),
      const Country(name: 'Netherlands', code: 'NL', dialCode: '+31', flag: '🇳🇱'),
      const Country(name: 'Belgium', code: 'BE', dialCode: '+32', flag: '🇧🇪'),
      const Country(name: 'Switzerland', code: 'CH', dialCode: '+41', flag: '🇨🇭'),
      const Country(name: 'Austria', code: 'AT', dialCode: '+43', flag: '🇦🇹'),
      const Country(name: 'Sweden', code: 'SE', dialCode: '+46', flag: '🇸🇪'),
      const Country(name: 'Norway', code: 'NO', dialCode: '+47', flag: '🇳🇴'),
      const Country(name: 'Denmark', code: 'DK', dialCode: '+45', flag: '🇩🇰'),
      const Country(name: 'Finland', code: 'FI', dialCode: '+358', flag: '🇫🇮'),
      const Country(name: 'Poland', code: 'PL', dialCode: '+48', flag: '🇵🇱'),
      const Country(name: 'Czech Republic', code: 'CZ', dialCode: '+420', flag: '🇨🇿'),
      const Country(name: 'Hungary', code: 'HU', dialCode: '+36', flag: '🇭🇺'),
      const Country(name: 'Romania', code: 'RO', dialCode: '+40', flag: '🇷🇴'),
      const Country(name: 'Bulgaria', code: 'BG', dialCode: '+359', flag: '🇧🇬'),
      const Country(name: 'Croatia', code: 'HR', dialCode: '+385', flag: '🇭🇷'),
      const Country(name: 'Slovenia', code: 'SI', dialCode: '+386', flag: '🇸🇮'),
      const Country(name: 'Slovakia', code: 'SK', dialCode: '+421', flag: '🇸🇰'),
      const Country(name: 'Lithuania', code: 'LT', dialCode: '+370', flag: '🇱🇹'),
      const Country(name: 'Latvia', code: 'LV', dialCode: '+371', flag: '🇱🇻'),
      const Country(name: 'Estonia', code: 'EE', dialCode: '+372', flag: '🇪🇪'),
      const Country(name: 'Ireland', code: 'IE', dialCode: '+353', flag: '🇮🇪'),
      const Country(name: 'Portugal', code: 'PT', dialCode: '+351', flag: '🇵🇹'),
      const Country(name: 'Greece', code: 'GR', dialCode: '+30', flag: '🇬🇷'),
      const Country(name: 'Cyprus', code: 'CY', dialCode: '+357', flag: '🇨🇾'),
      const Country(name: 'Malta', code: 'MT', dialCode: '+356', flag: '🇲🇹'),
      const Country(name: 'Luxembourg', code: 'LU', dialCode: '+352', flag: '🇱🇺'),
      const Country(name: 'India', code: 'IN', dialCode: '+91', flag: '🇮🇳'),
      const Country(name: 'China', code: 'CN', dialCode: '+86', flag: '🇨🇳'),
      const Country(name: 'Japan', code: 'JP', dialCode: '+81', flag: '🇯🇵'),
      const Country(name: 'South Korea', code: 'KR', dialCode: '+82', flag: '🇰🇷'),
      const Country(name: 'Singapore', code: 'SG', dialCode: '+65', flag: '🇸🇬'),
      const Country(name: 'Hong Kong', code: 'HK', dialCode: '+852', flag: '🇭🇰'),
      const Country(name: 'Taiwan', code: 'TW', dialCode: '+886', flag: '🇹🇼'),
      const Country(name: 'Thailand', code: 'TH', dialCode: '+66', flag: '🇹🇭'),
      const Country(name: 'Malaysia', code: 'MY', dialCode: '+60', flag: '🇲🇾'),
      const Country(name: 'Indonesia', code: 'ID', dialCode: '+62', flag: '🇮🇩'),
      const Country(name: 'Philippines', code: 'PH', dialCode: '+63', flag: '🇵🇭'),
      const Country(name: 'Vietnam', code: 'VN', dialCode: '+84', flag: '🇻🇳'),
      const Country(name: 'Brazil', code: 'BR', dialCode: '+55', flag: '🇧🇷'),
      const Country(name: 'Argentina', code: 'AR', dialCode: '+54', flag: '🇦🇷'),
      const Country(name: 'Chile', code: 'CL', dialCode: '+56', flag: '🇨🇱'),
      const Country(name: 'Colombia', code: 'CO', dialCode: '+57', flag: '🇨🇴'),
      const Country(name: 'Peru', code: 'PE', dialCode: '+51', flag: '🇵🇪'),
      const Country(name: 'Mexico', code: 'MX', dialCode: '+52', flag: '🇲🇽'),
      const Country(name: 'South Africa', code: 'ZA', dialCode: '+27', flag: '🇿🇦'),
      const Country(name: 'Egypt', code: 'EG', dialCode: '+20', flag: '🇪🇬'),
      const Country(name: 'Nigeria', code: 'NG', dialCode: '+234', flag: '🇳🇬'),
      const Country(name: 'Kenya', code: 'KE', dialCode: '+254', flag: '🇰🇪'),
      const Country(name: 'Morocco', code: 'MA', dialCode: '+212', flag: '🇲🇦'),
      const Country(name: 'Tunisia', code: 'TN', dialCode: '+216', flag: '🇹🇳'),
      const Country(name: 'Algeria', code: 'DZ', dialCode: '+213', flag: '🇩🇿'),
      const Country(name: 'Russia', code: 'RU', dialCode: '+7', flag: '🇷🇺'),
      const Country(name: 'Turkey', code: 'TR', dialCode: '+90', flag: '🇹🇷'),
      const Country(name: 'Israel', code: 'IL', dialCode: '+972', flag: '🇮🇱'),
      const Country(name: 'Saudi Arabia', code: 'SA', dialCode: '+966', flag: '🇸🇦'),
      const Country(name: 'United Arab Emirates', code: 'AE', dialCode: '+971', flag: '🇦🇪'),
      const Country(name: 'Qatar', code: 'QA', dialCode: '+974', flag: '🇶🇦'),
      const Country(name: 'Kuwait', code: 'KW', dialCode: '+965', flag: '🇰🇼'),
      const Country(name: 'Bahrain', code: 'BH', dialCode: '+973', flag: '🇧🇭'),
      const Country(name: 'Oman', code: 'OM', dialCode: '+968', flag: '🇴🇲'),
    ];
  }

  void _showCountryPicker() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        minChildSize: 0.5,
        expand: false,
        builder: (context, scrollController) => Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Select Country',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: scrollController,
                itemCount: _countries.length,
                itemBuilder: (context, index) {
                  final country = _countries[index];
                  final isSelected = _selectedCountry?.code == country.code;
                  
                  return ListTile(
                    leading: Text(
                      country.flag,
                      style: const TextStyle(fontSize: 24),
                    ),
                    title: Text(country.name),
                    subtitle: Text(country.dialCode),
                    trailing: isSelected ? const Icon(Icons.check, color: Colors.blue) : null,
                    onTap: () {
                      setState(() {
                        _selectedCountry = country;
                      });
                      widget.onCountryChanged(country);
                      Navigator.pop(context);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.enabled ? _showCountryPicker : null,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[300]!),
          borderRadius: BorderRadius.circular(12),
          color: widget.enabled ? Colors.white : Colors.grey[100],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _selectedCountry?.flag ?? '🇺🇸',
              style: const TextStyle(fontSize: 20),
            ),
            const SizedBox(width: 8),
            Text(
              _selectedCountry?.dialCode ?? '+1',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: widget.enabled ? Colors.black : Colors.grey,
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.arrow_drop_down,
              color: widget.enabled ? Colors.grey[600] : Colors.grey[400],
            ),
          ],
        ),
      ),
    );
  }
}
