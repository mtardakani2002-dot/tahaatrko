import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gen_l10n/app_localizations.dart';

import '../../config/constants/app_constants.dart';
import '../../config/theme/app_theme.dart';
import '../../config/ui/app_widgets.dart';
import '../../models/models.dart';
import '../../providers/app_providers.dart';

class SwapHistoryScreen extends ConsumerStatefulWidget {
  const SwapHistoryScreen({super.key});

  @override
  ConsumerState<SwapHistoryScreen> createState() => _SwapHistoryScreenState();
}

class _SwapHistoryScreenState extends ConsumerState<SwapHistoryScreen> {
  late ScrollController _scrollController;
  late TextEditingController _searchController;
  
  String? _selectedStatus;
  String? _selectedType;
  String? _selectedSort = 'newest';
  int _currentPage = 1;
  bool _isLoadingMore = false;
  final List<Swap> _allSwaps = [];

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _searchController = TextEditingController();
    _scrollController.addListener(_onScroll);
    
    // Load initial history
    Future.microtask(() {
      ref.read(swapHistoryProvider.notifier).loadHistory();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels ==
        _scrollController.position.maxScrollExtent) {
      _loadMore();
    }
  }

  Future<void> _loadMore() async {
    if (_isLoadingMore) return;

    setState(() => _isLoadingMore = true);
    
    await ref.read(swapHistoryProvider.notifier).loadHistory(
      page: _currentPage + 1,
      pageSize: 20,
      status: _selectedStatus,
      type: _selectedType,
      sort: _selectedSort,
      search: _searchController.text.isNotEmpty ? _searchController.text : null,
    );
    
    setState(() {
      _currentPage++;
      _isLoadingMore = false;
    });
  }

  Future<void> _applyFilters() async {
    _currentPage = 1;
    _allSwaps.clear();
    
    await ref.read(swapHistoryProvider.notifier).loadHistory(
      page: 1,
      pageSize: 20,
      status: _selectedStatus,
      type: _selectedType,
      sort: _selectedSort,
      search: _searchController.text.isNotEmpty ? _searchController.text : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final historyAsync = ref.watch(swapHistoryProvider);
    
    if (historyAsync.hasValue) {
      final response = historyAsync.value!;
      
      return Scaffold(
        appBar: AppBar(
          title: Text(l10n.swapHistory),
          elevation: 0,
        ),
        body: SingleChildScrollView(
          child: Column(
            children: [
              // Search Bar
              Padding(
                padding: const EdgeInsets.all(16),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: l10n.searchBySkillName,
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                  onChanged: (_) => _applyFilters(),
                ),
              ),

              // Filters
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      // Status Filter
                      _buildFilterChip(
                        label: l10n.status,
                        value: _selectedStatus,
                        onChanged: (value) {
                          setState(() => _selectedStatus = value);
                          _applyFilters();
                        },
                        options: {
                          'pending': l10n.pending,
                          'active': l10n.active,
                          'completed': l10n.completed,
                          'rejected': l10n.rejected,
                          'cancelled': l10n.cancelled,
                        },
                      ),
                      const SizedBox(width: 12),

                      // Type Filter
                      _buildFilterChip(
                        label: l10n.type,
                        value: _selectedType,
                        onChanged: (value) {
                          setState(() => _selectedType = value);
                          _applyFilters();
                        },
                        options: {
                          'given': l10n.given,
                          'received': l10n.received,
                        },
                      ),
                      const SizedBox(width: 12),

                      // Sort
                      _buildFilterChip(
                        label: l10n.sort,
                        value: _selectedSort,
                        onChanged: (value) {
                          setState(() => _selectedSort = value);
                          _applyFilters();
                        },
                        options: {
                          'newest': l10n.newest,
                          'oldest': l10n.oldest,
                        },
                      ),

                      // Clear Filters Button
                      if (_selectedStatus != null ||
                          _selectedType != null ||
                          _searchController.text.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(left: 12),
                          child: OutlinedButton.icon(
                            onPressed: () {
                              setState(() {
                                _selectedStatus = null;
                                _selectedType = null;
                                _selectedSort = 'newest';
                                _searchController.clear();
                              });
                              _applyFilters();
                            },
                            icon: const Icon(Icons.clear, size: 16),
                            label: Text(l10n.clearFilters),
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // History List
              if (response.items.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 100),
                  child: AppEmptyState(
                    icon: Icons.history,
                    title: l10n.noSwapsFound,
                    subtitle: l10n.noSwapsFoundSubtitle,
                  ),
                )
              else
                ListView.builder(
                  controller: _scrollController,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: response.items.length +
                      (_isLoadingMore ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index == response.items.length) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: const Center(
                          child: SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                      );
                    }

                    final swap = response.items[index];
                    return _buildSwapHistoryCard(context, swap, l10n);
                  },
                ),

              // Load More Button (alternative to infinite scroll)
              if (!_isLoadingMore &&
                  response.items.isNotEmpty &&
                  response.items.length < response.total)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: AppElevatedButton(
                    onPressed: _loadMore,
                    child: Text(l10n.loadMore),
                  ),
                ),
            ],
          ),
        ),
      );
    }

    if (historyAsync.hasError) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.swapHistory)),
        body: Center(
          child: AppErrorWidget(
            error: historyAsync.error.toString(),
            onRetry: _applyFilters,
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.swapHistory)),
      body: const Center(child: AppLoader()),
    );
  }

  Widget _buildSwapHistoryCard(
    BuildContext context,
    Swap swap,
    AppLocalizations l10n,
  ) {
    final isGiven = swap.requester_id == ref.read(authProvider).user?.id;
    final otherUser = isGiven ? swap.provider_id : swap.requester_id;
    final otherUserName = isGiven
        ? swap.provider_name ?? 'Unknown'
        : swap.requester_name ?? 'Unknown';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: AppCard(
        onTap: () => context.push('/swaps/${swap.id}'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: Skill Name & Status
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          swap.skill_name_fa ?? 'Unknown Skill',
                          style: Theme.of(context).textTheme.titleMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          isGiven ? l10n.given : l10n.received,
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                      ],
                    ),
                  ),
                  _buildStatusBadge(swap.status, l10n),
                ],
              ),

              const SizedBox(height: 12),

              // Participant Info
              Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundImage: swap.provider_avatar != null
                        ? NetworkImage(swap.provider_avatar!)
                        : null,
                    child: swap.provider_avatar == null
                        ? const Icon(Icons.person)
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          otherUserName,
                          style: Theme.of(context).textTheme.bodyMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          '${swap.hours} ساعت',
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${swap.total_coins} سکه',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: isGiven ? Colors.red : Colors.green,
                            ),
                      ),
                      Text(
                        _formatDate(swap.created_at),
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Timeline (compact)
              _buildCompactTimeline(swap, l10n),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status, AppLocalizations l10n) {
    final statusMap = {
      'pending': (Colors.orange, l10n.pending),
      'active': (Colors.blue, l10n.active),
      'completed': (Colors.green, l10n.completed),
      'rejected': (Colors.red, l10n.rejected),
      'cancelled': (Colors.grey, l10n.cancelled),
    };

    final (color, label) = statusMap[status] ?? (Colors.grey, status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }

  Widget _buildCompactTimeline(Swap swap, AppLocalizations l10n) {
    final events = [
      if (swap.proposed_at != null)
        '${l10n.proposed}: ${_formatDateTime(swap.proposed_at!)}',
      if (swap.accepted_at != null)
        '${l10n.accepted}: ${_formatDateTime(swap.accepted_at!)}',
      if (swap.completed_at != null)
        '${l10n.completed}: ${_formatDateTime(swap.completed_at!)}',
      if (swap.rejected_at != null)
        '${l10n.rejected}: ${_formatDateTime(swap.rejected_at!)}',
      if (swap.cancelled_at != null)
        '${l10n.cancelled}: ${_formatDateTime(swap.cancelled_at!)}',
    ];

    if (events.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            events.last,
            style: Theme.of(context).textTheme.labelSmall,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChip({
    required String label,
    required String? value,
    required Function(String?) onChanged,
    required Map<String, String> options,
  }) {
    return PopupMenuButton<String>(
      onSelected: onChanged,
      itemBuilder: (context) => [
        PopupMenuItem(
          value: null,
          child: Text('تمام ${label}ها'),
        ),
        ...options.entries.map((entry) => PopupMenuItem(
              value: entry.key,
              child: Text(entry.value),
            )),
      ],
      child: InputChip(
        label: Text(value != null ? options[value] ?? value : label),
        onDeleted: value != null ? () => onChanged(null) : null,
      ),
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '';
    return '${date.year}/${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')}';
  }

  String _formatDateTime(DateTime date) {
    return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}
