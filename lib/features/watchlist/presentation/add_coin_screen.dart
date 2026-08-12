import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import 'dart:async';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/coin_logo.dart';
import '../providers/watchlist_provider.dart';
import '../../../core/network/api_service.dart';

class AddCoinScreen extends ConsumerStatefulWidget {
  const AddCoinScreen({super.key});

  @override
  ConsumerState<AddCoinScreen> createState() => _AddCoinScreenState();
}

class _AddCoinScreenState extends ConsumerState<AddCoinScreen> {
  final _searchController = TextEditingController();
  String _selectedExchange = 'Binance Spot';
  bool _isLoading = false;

  List<Map<String, dynamic>> _searchResults = [];
  bool _isSearching = false;
  Timer? _debounce;

  // Popular coins for quick add
  static const _popularCoins = [
    {'symbol': 'BTC', 'name': 'Bitcoin', 'pair': 'BTCUSDT'},
    {'symbol': 'ETH', 'name': 'Ethereum', 'pair': 'ETHUSDT'},
    {'symbol': 'SOL', 'name': 'Solana', 'pair': 'SOLUSDT'},
    {'symbol': 'DOGE', 'name': 'Dogecoin', 'pair': 'DOGEUSDT'},
    {'symbol': 'PEPE', 'name': 'Pepe', 'pair': 'PEPEUSDT'},
    {'symbol': 'XRP', 'name': 'Ripple', 'pair': 'XRPUSDT'},
    {'symbol': 'ADA', 'name': 'Cardano', 'pair': 'ADAUSDT'},
    {'symbol': 'AVAX', 'name': 'Avalanche', 'pair': 'AVAXUSDT'},
    {'symbol': 'LINK', 'name': 'Chainlink', 'pair': 'LINKUSDT'},
    {'symbol': 'DOT', 'name': 'Polkadot', 'pair': 'DOTUSDT'},
  ];

  List<Map<String, dynamic>> get _displayCoins {
    if (_searchController.text.isEmpty) return _popularCoins;
    return _searchResults;
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    if (query.isEmpty) {
      setState(() {
        _searchResults = [];
        _isSearching = false;
      });
      return;
    }

    setState(() => _isSearching = true);
    _debounce = Timer(const Duration(milliseconds: 500), () async {
      try {
        final results = await ApiService().searchCoins(query, exchange: _selectedExchange);
        if (mounted) {
          setState(() {
            _searchResults = List<Map<String, dynamic>>.from(results);
            _isSearching = false;
          });
        }
      } catch (e) {
        if (mounted) {
          setState(() => _isSearching = false);
        }
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _handleAdd(String symbol) {
    final existing = ref.read(watchlistProvider).coins;
    if (existing.any((c) => c.symbol == symbol)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('$symbol is already on your watchlist'),
            backgroundColor: AppColors.yellow,
            behavior: SnackBarBehavior.floating),
      );
      return;
    }
    _showRuleSelectionSheet(symbol);
  }

  Future<void> _showRuleSelectionSheet(String symbol) async {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return _RuleSelectionSheet(
          symbol: symbol,
          exchange: _selectedExchange,
          onAdd: (criteriaIds, invalidationIds) async {
            Navigator.pop(ctx);
            setState(() => _isLoading = true);
            
            await ref.read(watchlistProvider.notifier).addCoin(
                  symbol,
                  exchange: _selectedExchange,
                  criteriaIds: criteriaIds,
                  invalidationIds: invalidationIds,
                );
                
            if (mounted) {
              setState(() => _isLoading = false);
              context.pop(); // Pop the add coin screen
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Row(children: [
                    const Icon(Icons.check_circle, color: Colors.white, size: 18),
                    const SizedBox(width: 8),
                    Text('$symbol added to watchlist'),
                  ]),
                  backgroundColor: AppColors.green,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
              );
            }
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Coin',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, size: 20, color: context.text),
          onPressed: () => context.pop(),
        ),
      ),
      body: Column(
        children: [
          // ─── Search Bar ───
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              autofocus: true,
              style: const TextStyle(fontWeight: FontWeight.w600),
              decoration: InputDecoration(
                hintText: 'Search by name or symbol...',
                hintStyle: TextStyle(
                    color: context.text3, fontWeight: FontWeight.w500),
                prefixIcon: Icon(Icons.search, color: context.text2, size: 20),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: Icon(Icons.clear, size: 18, color: context.text3),
                        onPressed: () {
                          _searchController.clear();
                          _onSearchChanged('');
                        },
                      )
                    : null,
                filled: true,
                fillColor: context.surface,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: context.border)),
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: context.border)),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide:
                        const BorderSide(color: AppColors.yellow, width: 1.5)),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              ),
            ),
          ),
          // ─── Exchange Picker ───
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _buildExchangeChip('Binance Spot'),
                const SizedBox(width: 8),
                _buildExchangeChip('Binance Alpha'),
                const SizedBox(width: 8),
                _buildExchangeChip('BSC'),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // ─── Section Header ───
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(
              children: [
                Text(
                  _searchController.text.isEmpty
                      ? 'POPULAR COINS'
                      : 'SEARCH RESULTS',
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: context.text3,
                      letterSpacing: 0.3),
                ),
                if (_isSearching)
                  const Padding(
                    padding: EdgeInsets.only(left: 8.0),
                    child: SizedBox(
                        width: 12,
                        height: 12,
                        child: CircularProgressIndicator(strokeWidth: 2)),
                  ),
                const Spacer(),
                Text('${_displayCoins.length} results',
                    style: TextStyle(fontSize: 11, color: context.text3)),
              ],
            ),
          ),
          const SizedBox(height: 8),
          // ─── Coin List ───
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: AppColors.yellow))
                : ListView.builder(
                    itemCount: _displayCoins.length,
                    itemBuilder: (ctx, i) => _buildCoinItem(_displayCoins[i]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildExchangeChip(String name) {
    final isSelected = _selectedExchange == name;
    return GestureDetector(
      onTap: () {
        setState(() => _selectedExchange = name);
        if (_searchController.text.isNotEmpty) {
          _onSearchChanged(_searchController.text);
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.yellow.withValues(alpha: 0.12)
              : context.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: isSelected
                  ? AppColors.yellow.withValues(alpha: 0.4)
                  : context.border),
        ),
        child: Text(
          name,
          style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isSelected ? AppColors.yellow : context.text2),
        ),
      ),
    );
  }

  Widget _buildCoinItem(Map<String, dynamic> coin) {
    final existingCoins = ref.watch(watchlistCoinsProvider);
    final symbol = coin['symbol'] as String;
    final pair = coin['pair'] as String;
    final name =
        coin['name'] as String? ?? coin['base_asset'] as String? ?? symbol;
    final isAdded = existingCoins.any((c) => c.symbol == symbol);

    return GestureDetector(
      onTap: () => context.push('/coin/$symbol'),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
            border:
                Border(bottom: BorderSide(color: context.border, width: 0.5))),
        child: Row(
          children: [
            CoinLogo(symbol: symbol, size: 36),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(pair,
                      style: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w700)),
                  Text(name,
                      style: TextStyle(fontSize: 12, color: context.text3)),
                ],
              ),
            ),
            isAdded
                ? Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                        color: context.surface2,
                        borderRadius: BorderRadius.circular(8)),
                    child: Text('Added',
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: context.text3)),
                  )
                : GestureDetector(
                    onTap: () => _handleAdd(symbol),
                    child: Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                          color: AppColors.yellow,
                          borderRadius: BorderRadius.circular(8)),
                      child: const Text('+ Add',
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1E2329))),
                    ),
                  ),
          ],
        ),
      ),
    );
  }

  Color _getColor(String s) {
    const m = {
      'BTC': Color(0xFFF7931A),
      'ETH': Color(0xFF627EEA),
      'SOL': Color(0xFF9945FF),
      'DOGE': Color(0xFFC3A634),
      'PEPE': AppColors.green,
      'XRP': Color(0xFF23292F),
      'ADA': Color(0xFF0033AD),
      'AVAX': Color(0xFFE84142),
      'LINK': Color(0xFF2A5ADA)
    };
    return m[s] ?? AppColors.ci1;
  }
}

class _RuleSelectionSheet extends StatefulWidget {
  final String symbol;
  final String exchange;
  final Function(List<String>, List<String>) onAdd;

  const _RuleSelectionSheet({
    required this.symbol,
    required this.exchange,
    required this.onAdd,
  });

  @override
  State<_RuleSelectionSheet> createState() => _RuleSelectionSheetState();
}

class _RuleSelectionSheetState extends State<_RuleSelectionSheet> {
  bool _isLoading = true;
  List<dynamic> _criteria = [];
  List<dynamic> _invalidations = [];
  
  final Set<String> _selectedCriteria = {};
  final Set<String> _selectedInvalidations = {};

  @override
  void initState() {
    super.initState();
    _loadRules();
  }

  Future<void> _loadRules() async {
    final catalog = await ApiService().getRulesCatalog();
    setState(() {
      _criteria = catalog['criteria'] ?? [];
      _invalidations = catalog['invalidations'] ?? [];
      
      // Default selections
      if (_criteria.isNotEmpty) _selectedCriteria.add(_criteria.first['id']);
      for (var inv in _invalidations) {
        _selectedInvalidations.add(inv['id']);
      }
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const SizedBox(
        height: 250,
        child: Center(child: CircularProgressIndicator(color: AppColors.yellow)),
      );
    }

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: context.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CoinLogo(symbol: widget.symbol, size: 32),
              const SizedBox(width: 12),
              Text(
                'Configure Setup',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              IconButton(
                icon: Icon(Icons.close, color: context.text2),
                onPressed: () => Navigator.pop(context),
              )
            ],
          ),
          const SizedBox(height: 24),
          Text('TRADING CRITERIA (Select at least one)',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: context.text3)),
          const SizedBox(height: 12),
          ..._criteria.map((c) => _buildCheckbox(c['id'], c['name'], c['description'], _selectedCriteria, isCriteria: true)),
          
          const SizedBox(height: 24),
          Text('INVALIDATION RULES',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: context.text3)),
          const SizedBox(height: 12),
          ..._invalidations.map((i) => _buildCheckbox(i['id'], i['name'], i['description'], _selectedInvalidations)),
          
          const SizedBox(height: 32),
          ElevatedButton(
            onPressed: _selectedCriteria.isEmpty
                ? null
                : () => widget.onAdd(_selectedCriteria.toList(), _selectedInvalidations.toList()),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.yellow,
              foregroundColor: const Color(0xFF1E2329),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              disabledBackgroundColor: context.surface2,
              disabledForegroundColor: context.text3,
            ),
            child: const Text('Add to Watchlist', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
          ),
          SizedBox(height: MediaQuery.of(context).padding.bottom + 16),
        ],
      ),
    );
  }

  Widget _buildCheckbox(String id, String name, String description, Set<String> selectionSet, {bool isCriteria = false}) {
    final isSelected = selectionSet.contains(id);
    return GestureDetector(
      onTap: () {
        setState(() {
          if (isSelected) {
            selectionSet.remove(id);
          } else {
            selectionSet.add(id);
          }
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.yellow.withValues(alpha: 0.08) : context.surface2,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isSelected ? AppColors.yellow.withValues(alpha: 0.5) : Colors.transparent),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 20,
              height: 20,
              margin: const EdgeInsets.only(top: 2),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.yellow : Colors.transparent,
                border: Border.all(color: isSelected ? AppColors.yellow : context.border),
                borderRadius: BorderRadius.circular(6),
              ),
              child: isSelected ? const Icon(Icons.check, size: 14, color: Color(0xFF1E2329)) : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: context.text)),
                  const SizedBox(height: 4),
                  Text(description, style: TextStyle(fontSize: 12, color: context.text2, height: 1.3)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
