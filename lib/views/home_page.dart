import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/country_provider.dart';
import '../services/country_service.dart';
import '../widgets/country_card.dart';
import '../widgets/empty_state.dart';
import '../widgets/error_state.dart';
import '../widgets/shimmer_loading.dart';
import 'country_detail_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<void> _bootstrap;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _bootstrap = Future.microtask(() => context.read<CountryProvider>().initialize());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('LabCountry App'),
      ),
      body: FutureBuilder(
        future: _bootstrap,
        builder: (context, snapshot) {
          return Consumer<CountryProvider>(
            builder: (context, provider, child) {
              if (provider.isLoading && provider.countries.isEmpty) {
                return const ShimmerLoading();
              }

              return RefreshIndicator(
                onRefresh: () => provider.loadCountries(),
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    _buildTopInfo(context, provider),
                    const SizedBox(height: 16),
                    _buildRegionDropdown(context, provider),
                    const SizedBox(height: 16),
                    _buildSearchField(context, provider),
                    const SizedBox(height: 16),
                    if (provider.message.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Text(
                          provider.message,
                          style: TextStyle(
                            color: provider.isOffline ? Colors.orange : Colors.green,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    if (!provider.isLoading &&
                        provider.filteredCountries.isEmpty &&
                        provider.message.contains('Gagal'))
                      ErrorState(
                        title: 'Data gagal dimuat',
                        subtitle: 'Periksa koneksi lalu tekan coba lagi.',
                        onRetry: () => provider.loadCountries(),
                      )
                    else if (!provider.isLoading && provider.filteredCountries.isEmpty)
                      const EmptyState(
                        title: 'Negara tidak ditemukan',
                        subtitle: 'Coba kata kunci lain atau ganti region.',
                      )
                    else
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: provider.filteredCountries.length,
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 0.72,
                        ),
                        itemBuilder: (context, index) {
                          final country = provider.filteredCountries[index];
                          return CountryCard(
                            country: country,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => CountryDetailPage(country: country),
                                ),
                              );
                            },
                          );
                        },
                      ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildTopInfo(BuildContext context, CountryProvider provider) {
    return Card(
      elevation: 0,
      color: Theme.of(context).colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: Theme.of(context).colorScheme.primary,
              child: const Icon(Icons.public, color: Colors.white),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    provider.isOffline ? 'Mode Offline' : 'Mode Online',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    provider.isOffline
                        ? 'Menampilkan data terakhir yang tersimpan'
                        : 'Data negara siap dicari dan difilter',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRegionDropdown(BuildContext context, CountryProvider provider) {
    return DropdownButtonFormField<String>(
      initialValue: provider.selectedRegion,
      decoration: const InputDecoration(
        labelText: 'Pilih region',
      ),
      items: ['All', ...CountryService.regions]
          .map((region) => DropdownMenuItem(
                value: region,
                child: Text(region),
              ))
          .toList(),
      onChanged: (value) {
        if (value != null) {
          context.read<CountryProvider>().changeRegion(value);
          _searchController.clear();
          context.read<CountryProvider>().searchCountries('');
        }
      },
    );
  }

  Widget _buildSearchField(BuildContext context, CountryProvider provider) {
    return TextField(
      controller: _searchController,
      decoration: const InputDecoration(
        labelText: 'Cari negara',
        hintText: 'Nama, ibu kota, region...',
        prefixIcon: Icon(Icons.search),
      ),
      onChanged: (value) {
        context.read<CountryProvider>().searchCountries(value);
      },
    );
  }
}