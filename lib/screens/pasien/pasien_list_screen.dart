import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:maternalcare/providers/patient_provider.dart';
import 'package:maternalcare/widgets/patient_summary_card.dart';
import 'package:maternalcare/widgets/loading_overlay.dart';
import 'package:maternalcare/routes/app_routes.dart';

class PasienListScreen extends StatefulWidget {
  const PasienListScreen({super.key});

  @override
  State<PasienListScreen> createState() => _PasienListScreenState();
}

class _PasienListScreenState extends State<PasienListScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PatientProvider>().fetchPatients();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Pasien'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Cari pasien...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                isDense: true,
              ),
              onChanged: (q) => context.read<PatientProvider>().setSearchQuery(q),
            ),
          ),
        ),
      ),
      body: LoadingOverlay(
        isLoading: false,
        child: Column(
          children: [
            TabBar(
              controller: _tabController,
              tabs: const [
                Tab(text: 'Semua'),
                Tab(text: 'Aktif'),
                Tab(text: 'Selesai'),
              ],
            ),
            Expanded(
              child: Consumer<PatientProvider>(
                builder: (context, provider, _) {
                  if (provider.isLoading && provider.patients.isEmpty) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (provider.filteredPatients.isEmpty) {
                    return const Center(child: Text('Tidak ada data pasien'));
                  }
                  return RefreshIndicator(
                    onRefresh: () => provider.fetchPatients(),
                    child: ListView.builder(
                      itemCount: provider.filteredPatients.length,
                      itemBuilder: (context, index) {
                        final patient = provider.filteredPatients[index];
                        return PatientSummaryCard(
                          patient: patient,
                          onTap: () {
                            provider.selectPatient(patient.id);
                            Navigator.pushNamed(context, RouteConstants.pasienDetail);
                          },
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, RouteConstants.tambahPasien),
        icon: const Icon(Icons.person_add),
        label: const Text('Tambah'),
      ),
    );
  }
}
