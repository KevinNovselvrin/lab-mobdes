import 'package:flutter/material.dart';
import '../models/country.dart';

class CountryDetailPage extends StatelessWidget {
  final Country country;

  const CountryDetailPage({super.key, required this.country});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(country.name),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: country.flag.isNotEmpty
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.network(
                        country.flag,
                        height: 200,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return _placeholder();
                        },
                      ),
                    )
                  : _placeholder(),
            ),
            const SizedBox(height: 16),
            Text(
              country.name,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _chip('Code: ${country.code}'),
                _chip('Region: ${country.region}'),
                _chip('Capital: ${country.capital}'),
                _chip('Population: ${country.population}'),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              'Languages',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: country.languages.isEmpty
                  ? [_chip('-')]
                  : country.languages.map(_chip).toList(),
            ),
            const SizedBox(height: 16),
            const Text(
              'Currencies',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: country.currencies.isEmpty
                  ? [_chip('-')]
                  : country.currencies.map(_chip).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip(String text) => Chip(label: Text(text));

  Widget _placeholder() {
    return Container(
      height: 200,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.grey.shade300,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Center(
        child: Icon(Icons.flag, size: 72),
      ),
    );
  }
}