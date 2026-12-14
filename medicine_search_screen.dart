import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/drug_result.dart';
import '../providers/medi_provider.dart';

class MedicineSearchScreen extends StatefulWidget {
  const MedicineSearchScreen({super.key});
  @override
  State<MedicineSearchScreen> createState() => _MedicineSearchScreenState();
}

class _MedicineSearchScreenState extends State<MedicineSearchScreen> {
  final _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MediProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Find a medicine')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: SearchBar(
              controller: _query,
              hintText: 'Search brand or generic name',
              leading: const Icon(Icons.search),
              trailing: [
                IconButton(
                  icon: const Icon(Icons.arrow_forward),
                  onPressed: () => context.read<MediProvider>().searchMedicines(_query.text),
                ),
              ],
              onSubmitted: (v) => context.read<MediProvider>().searchMedicines(v),
            ),
          ),
          Expanded(
            child: Builder(builder: (context) {
              if (provider.isSearching) return const Center(child: CircularProgressIndicator());
              if (provider.searchError != null) {
                return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.wifi_off, size: 44),
                  const SizedBox(height: 8),
                  Text(provider.searchError!),
                  TextButton(onPressed: () => context.read<MediProvider>().searchMedicines(_query.text), child: const Text('Retry')),
                ]));
              }
              if (provider.results.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      provider.hasSearched
                          ? 'No matching FDA labels were found. Try another name.'
                          : 'Search for a medicine to view available FDA label information.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                itemCount: provider.results.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, index) => _DrugCard(drug: provider.results[index]),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _DrugCard extends StatelessWidget {
  const _DrugCard({required this.drug});
  final DrugResult drug;

  @override
  Widget build(BuildContext context) => Card(
    child: ExpansionTile(
      leading: const CircleAvatar(child: Icon(Icons.medication_outlined)),
      title: Text(drug.brandName, maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: Text('Generic: ${drug.genericName}'),
      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      children: [
        _InfoLine(title: 'Manufacturer', value: drug.manufacturer),
        _InfoLine(title: 'Purpose / use', value: drug.purpose),
        _InfoLine(title: 'Warnings', value: drug.warnings),
        const SizedBox(height: 8),
        const Text('FDA label information is not a personal medical recommendation.', style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic)),
      ],
    ),
  );
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({required this.title, required this.value});
  final String title;
  final String value;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      const SizedBox(height: 2),
      Text(value, maxLines: 5, overflow: TextOverflow.ellipsis),
    ]),
  );
}
