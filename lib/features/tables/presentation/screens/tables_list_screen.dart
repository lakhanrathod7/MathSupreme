import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/shared_widgets/math_background.dart';
import '../../../../core/theme/app_theme.dart';

class TablesListScreen extends StatefulWidget {
  const TablesListScreen({super.key});

  @override
  State<TablesListScreen> createState() => _TablesListScreenState();
}

class _TablesListScreenState extends State<TablesListScreen> {
  bool _isSearching = false;
  String _searchQuery = '';
  int _selectedRange = 0; // 0: All, 1: 1-10, 2: 11-20, 3: 21-50, 4: 51-100

  List<int> get _filteredTables {
    List<int> list = List.generate(100, (index) => index + 1);

    if (_selectedRange == 1) list = list.where((n) => n >= 1 && n <= 10).toList();
    if (_selectedRange == 2) list = list.where((n) => n >= 11 && n <= 20).toList();
    if (_selectedRange == 3) list = list.where((n) => n >= 21 && n <= 50).toList();
    if (_selectedRange == 4) list = list.where((n) => n >= 51 && n <= 100).toList();

    if (_searchQuery.trim().isNotEmpty) {
      final queryNum = int.tryParse(_searchQuery.trim());
      if (queryNum != null) {
        list = list.where((n) => n == queryNum || n.toString().contains(_searchQuery.trim())).toList();
      } else {
        list = list.where((n) => n.toString().contains(_searchQuery.trim())).toList();
      }
    }

    return list;
  }

  @override
  Widget build(BuildContext context) {
    final tables = _filteredTables;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.pop(),
        ),
        title: _isSearching
            ? TextField(
                autofocus: true,
                keyboardType: TextInputType.number,
                onChanged: (val) => setState(() => _searchQuery = val),
                decoration: const InputDecoration(
                  hintText: 'Search table (1 to 100)...',
                  border: InputBorder.none,
                ),
              )
            : const Text('Math Tables (1–100)'),
        actions: [
          IconButton(
            icon: Icon(_isSearching ? Icons.close_rounded : Icons.search_rounded),
            tooltip: 'Search Table',
            onPressed: () {
              setState(() {
                _isSearching = !_isSearching;
                if (!_isSearching) _searchQuery = '';
              });
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: MathBackground(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),

              // Filter Chips
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    _buildRangeChip(0, 'All (1–100)'),
                    _buildRangeChip(1, 'Tables 1–10'),
                    _buildRangeChip(2, 'Tables 11–20'),
                    _buildRangeChip(3, 'Tables 21–50'),
                    _buildRangeChip(4, 'Tables 51–100'),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Minimal Grid
              Expanded(
                child: tables.isEmpty
                    ? const Center(child: Text('No table found.'))
                    : GridView.builder(
                        padding: const EdgeInsets.all(20),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          childAspectRatio: 1.1,
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 14,
                        ),
                        itemCount: tables.length,
                        itemBuilder: (context, index) {
                          final number = tables[index];
                          return Card(
                            child: InkWell(
                              borderRadius: BorderRadius.circular(16),
                              onTap: () {
                                context.push('/tables/detail', extra: number);
                              },
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    '$number',
                                    style: AppTheme.numericTextStyle.copyWith(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 24,
                                      color: AppColors.primaryBlue,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Table $number',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: AppColors.secondaryText,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRangeChip(int index, String label) {
    final isSelected = _selectedRange == index;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: ChoiceChip(
        selected: isSelected,
        label: Text(label, style: const TextStyle(fontSize: 12)),
        selectedColor: AppColors.primaryBlue,
        labelStyle: TextStyle(color: isSelected ? Colors.white : null),
        onSelected: (_) => setState(() => _selectedRange = index),
      ),
    );
  }
}
