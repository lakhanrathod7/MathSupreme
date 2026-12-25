import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/shared_widgets/math_background.dart';
import '../../../../core/theme/app_theme.dart';

class SquaresListScreen extends StatefulWidget {
  const SquaresListScreen({super.key});

  @override
  State<SquaresListScreen> createState() => _SquaresListScreenState();
}

class _SquaresListScreenState extends State<SquaresListScreen> {
  bool _isSearching = false;
  String _searchQuery = '';
  int _squaresRange = 0; // 0: All, 1: 1-25, 2: 26-50, 3: 51-75, 4: 76-100
  int _rootsRange = 0;

  List<int> get _filteredSquares {
    List<int> list = List.generate(100, (index) => index + 1); // 1 to 100

    if (_squaresRange == 1) list = list.where((n) => n >= 1 && n <= 25).toList();
    if (_squaresRange == 2) list = list.where((n) => n >= 26 && n <= 50).toList();
    if (_squaresRange == 3) list = list.where((n) => n >= 51 && n <= 75).toList();
    if (_squaresRange == 4) list = list.where((n) => n >= 76 && n <= 100).toList();

    if (_searchQuery.trim().isNotEmpty) {
      final queryNum = int.tryParse(_searchQuery.trim());
      if (queryNum != null) {
        list = list.where((n) => n == queryNum || (n * n).toString().contains(_searchQuery.trim()) || n.toString().contains(_searchQuery.trim())).toList();
      } else {
        list = list.where((n) => n.toString().contains(_searchQuery.trim())).toList();
      }
    }
    return list;
  }

  List<int> get _filteredRoots {
    List<int> list = List.generate(100, (index) => index + 1); // 1 to 100

    if (_rootsRange == 1) list = list.where((n) => n >= 1 && n <= 25).toList();
    if (_rootsRange == 2) list = list.where((n) => n >= 26 && n <= 50).toList();
    if (_rootsRange == 3) list = list.where((n) => n >= 51 && n <= 75).toList();
    if (_rootsRange == 4) list = list.where((n) => n >= 76 && n <= 100).toList();

    if (_searchQuery.trim().isNotEmpty) {
      final queryNum = int.tryParse(_searchQuery.trim());
      if (queryNum != null) {
        list = list.where((n) => n == queryNum || (n * n).toString().contains(_searchQuery.trim()) || n.toString().contains(_searchQuery.trim())).toList();
      } else {
        list = list.where((n) => n.toString().contains(_searchQuery.trim())).toList();
      }
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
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
                    hintText: 'Search number (1 to 100)...',
                    border: InputBorder.none,
                  ),
                )
              : const Text('Squares & Square Roots'),
          actions: [
            IconButton(
              icon: Icon(_isSearching ? Icons.close_rounded : Icons.search_rounded),
              tooltip: 'Search',
              onPressed: () {
                setState(() {
                  _isSearching = !_isSearching;
                  if (!_isSearching) _searchQuery = '';
                });
              },
            ),
            IconButton(
              icon: const Icon(Icons.quiz_outlined),
              tooltip: 'Practice Quiz',
              onPressed: () {
                context.push('/gameplay', extra: {
                  'topic': 'Squares & Roots',
                  'mode': 'practice',
                });
              },
            ),
            const SizedBox(width: 8),
          ],
          bottom: TabBar(
            indicatorColor: AppColors.accentPurple,
            labelColor: AppColors.accentPurple,
            unselectedLabelColor: AppColors.secondaryText,
            indicatorWeight: 3,
            tabs: const [
              Tab(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('x²', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    SizedBox(width: 8),
                    Text('Squares (1–100)'),
                  ],
                ),
              ),
              Tab(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('√x', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    SizedBox(width: 8),
                    Text('Square Roots'),
                  ],
                ),
              ),
            ],
          ),
        ),
        body: MathBackground(
          child: TabBarView(
            children: [
              _buildSquaresTab(context),
              _buildRootsTab(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSquaresTab(BuildContext context) {
    final numbers = _filteredSquares;

    return SafeArea(
      child: Column(
        children: [
          const SizedBox(height: 8),

          // Filter Chips
          SizedBox(
            height: 38,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                _buildSquaresChip(0, 'All (1–100)'),
                _buildSquaresChip(1, '1–25'),
                _buildSquaresChip(2, '26–50'),
                _buildSquaresChip(3, '51–75'),
                _buildSquaresChip(4, '76–100'),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Ultra Compact 3-Column Grid
          Expanded(
            child: numbers.isEmpty
                ? const Center(child: Text('No match found.'))
                : GridView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      childAspectRatio: 2.2,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                    ),
                    itemCount: numbers.length,
                    itemBuilder: (context, index) {
                      final number = numbers[index];
                      final square = number * number;

                      return Card(
                        margin: EdgeInsets.zero,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () {
                            context.push('/squares/detail', extra: {'type': 'square', 'number': number});
                          },
                          child: Center(
                            child: Text(
                              '$number² = $square',
                              style: AppTheme.numericTextStyle.copyWith(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).textTheme.bodyLarge?.color,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildRootsTab(BuildContext context) {
    final numbers = _filteredRoots;

    return SafeArea(
      child: Column(
        children: [
          const SizedBox(height: 8),

          // Filter Chips
          SizedBox(
            height: 38,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                _buildRootsChip(0, 'All (1–100)'),
                _buildRootsChip(1, '1–25'),
                _buildRootsChip(2, '26–50'),
                _buildRootsChip(3, '51–75'),
                _buildRootsChip(4, '76–100'),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Ultra Compact 3-Column Grid
          Expanded(
            child: numbers.isEmpty
                ? const Center(child: Text('No match found.'))
                : GridView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      childAspectRatio: 2.2,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                    ),
                    itemCount: numbers.length,
                    itemBuilder: (context, index) {
                      final number = numbers[index];
                      final square = number * number;

                      return Card(
                        margin: EdgeInsets.zero,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () {
                            context.push('/squares/detail', extra: {'type': 'root', 'number': number});
                          },
                          child: Center(
                            child: Text(
                              '√$square = $number',
                              style: AppTheme.numericTextStyle.copyWith(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).textTheme.bodyLarge?.color,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildSquaresChip(int index, String label) {
    final isSelected = _squaresRange == index;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: ChoiceChip(
        selected: isSelected,
        label: Text(label, style: const TextStyle(fontSize: 11)),
        selectedColor: AppColors.accentPurple,
        labelStyle: TextStyle(color: isSelected ? Colors.white : null),
        onSelected: (_) => setState(() => _squaresRange = index),
      ),
    );
  }

  Widget _buildRootsChip(int index, String label) {
    final isSelected = _rootsRange == index;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: ChoiceChip(
        selected: isSelected,
        label: Text(label, style: const TextStyle(fontSize: 11)),
        selectedColor: const Color(0xFF0284C7),
        labelStyle: TextStyle(color: isSelected ? Colors.white : null),
        onSelected: (_) => setState(() => _rootsRange = index),
      ),
    );
  }
}
