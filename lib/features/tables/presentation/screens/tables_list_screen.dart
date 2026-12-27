import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/providers/user_provider.dart';
import '../../../../core/shared_widgets/math_background.dart';
import '../../../../core/shared_widgets/neumorphic_3d_card.dart';

class TablesListScreen extends ConsumerStatefulWidget {
  const TablesListScreen({super.key});

  @override
  ConsumerState<TablesListScreen> createState() => _TablesListScreenState();
}

class _TablesListScreenState extends ConsumerState<TablesListScreen> {
  bool _isSearching = false;
  String _searchQuery = '';
  int _selectedRange = 0; // 0: All, 1: 1-10, 2: 11-20, 3: 21-50, 4: 51-100

  static const List<(int, int)> _ranges = [
    (1, 100),
    (1, 10),
    (11, 20),
    (21, 50),
    (51, 100),
  ];

  List<int> get _filteredTables {
    final (int min, int max) = _ranges[_selectedRange];
    final query = _searchQuery.trim();

    return List.generate(100, (index) => index + 1)
        .where((n) => n >= min && n <= max)
        .where((n) => query.isEmpty || n.toString().contains(query))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final tables = _filteredTables;
    final user = ref.watch(userProvider);
    final notifier = ref.read(userProvider.notifier);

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
            icon: Icon(
              _isSearching ? Icons.close_rounded : Icons.search_rounded,
            ),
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

              // Range filter chips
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

              // 3D table grid
              Expanded(
                child: tables.isEmpty
                    ? const Center(child: Text('No table found.'))
                    : GridView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 10,
                  ),
                  gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    childAspectRatio: 0.95,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                  ),
                  itemCount: tables.length,
                  itemBuilder: (context, index) {
                    final number = tables[index];
                    return Neumorphic3DCard(
                      baseColor: AppColors.getTable3DColor(number - 1),
                      borderRadius: 26,
                      onTap: () => context.push('/tables/detail', extra: number),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            '$number',
                            style: TextStyle(
                              fontSize: 44,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              height: 1.0,
                              shadows: [
                                Shadow(
                                  color: Colors.black.withOpacity(0.25),
                                  offset: const Offset(0, 2),
                                  blurRadius: 4,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Table $number',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.white.withOpacity(0.95),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    );
                  },                ),
              ),
            ],
          ),
        ),
      ),
    );
  }


  Widget _buildRangeChip(int index, String label) {
    final isSelected = _selectedRange == index;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5),
      child: GestureDetector(
        onTap: () => setState(() => _selectedRange = index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(
            horizontal: 17,
            vertical: 11,
          ),
          decoration: BoxDecoration(
            gradient: isSelected
                ? const LinearGradient(
              colors: [
                Color(0xFF3978F6),
                Color(0xFF2455D8),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            )
                : null,
            color: isSelected
                ? null
                : isDark
                ? AppColors.darkCardSurface
                : Colors.white,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: isSelected
                  ? Colors.white.withOpacity(0.35)
                  : isDark
                  ? AppColors.darkBorder
                  : const Color(0xFFE7E7EC),
              width: 1,
            ),
            boxShadow: [
              if (isSelected)
                BoxShadow(
                  color: const Color(0xFF2563EB).withOpacity(0.25),
                  blurRadius: 9,
                  offset: const Offset(0, 4),
                )
              else
                BoxShadow(
                  color: Colors.black.withOpacity(isDark ? 0.12 : 0.045),
                  blurRadius: 5,
                  offset: const Offset(0, 2),
                ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [

              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.1,
                  color: isSelected
                      ? Colors.white
                      : isDark
                      ? Colors.white
                      : AppColors.darkNavy,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

}