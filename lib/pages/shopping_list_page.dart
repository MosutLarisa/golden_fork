import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../common/app_theme.dart';
import '../common/app_strings.dart';

class ShoppingListPage extends StatefulWidget {
  const ShoppingListPage({super.key});

  @override
  State<ShoppingListPage> createState() => _ShoppingListPageState();
}

class _ShoppingListPageState extends State<ShoppingListPage> {
  List<String> _shoppingList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadShoppingList();
  }

  Future<void> _loadShoppingList() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _shoppingList = prefs.getStringList('shopping_list') ?? [];
      _isLoading = false;
    });
  }

  Future<void> _removeItem(int index) async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _shoppingList.removeAt(index);
    });
    await prefs.setStringList('shopping_list', _shoppingList);
  }

  Future<void> _clearAll() async {
    bool confirm =
        await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text(AppStrings.clearListDialogTitle),
            content: const Text(AppStrings.clearListDialogContent),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text(AppStrings.cancel),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text(
                  AppStrings.deleteAll,
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ],
          ),
        ) ??
        false;

    if (confirm) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('shopping_list');
      setState(() {
        _shoppingList.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          AppStrings.shoppingTitle,
          style: TextStyle(
            color: AppTheme.textDark,
            fontWeight: FontWeight.bold,
          ),
        ),
        elevation: 0,
        centerTitle: true,
        actions: [
          if (_shoppingList.isNotEmpty)
            IconButton(
              icon: const Icon(
                Icons.delete_sweep_rounded,
                color: Colors.redAccent,
                size: 28,
              ),
              onPressed: _clearAll,
              tooltip: AppStrings.clearListTooltip,
            ),
        ],
      ),
      body: _shoppingList.isEmpty
          ? const _EmptyShoppingState()
          : ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              itemCount: _shoppingList.length,
              itemBuilder: (context, index) {
                final item = _shoppingList[index];
                return _ShoppingListItem(
                  item: item,
                  index: index,
                  onDismissed: () {
                    _removeItem(index);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Ați cumpărat: $item'),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  },
                  onCheckPressed: () => _removeItem(index),
                );
              },
            ),
    );
  }
}

// ============================================================================
// WIDGET-URI EXTRASE CA CLASE PRIVATE
// ============================================================================

class _EmptyShoppingState extends StatelessWidget {
  const _EmptyShoppingState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.shopping_cart_outlined,
            size: 80,
            // ignore: deprecated_member_use
            color: AppTheme.textLight.withOpacity(0.3),
          ),
          const SizedBox(height: 20),
          const Text(
            AppStrings.emptyShoppingList,
            style: TextStyle(
              fontSize: 20,
              color: AppTheme.textDark,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            AppStrings.emptyShoppingSub,
            style: TextStyle(color: AppTheme.textLight),
          ),
        ],
      ),
    );
  }
}

class _ShoppingListItem extends StatelessWidget {
  final String item;
  final int index;
  final VoidCallback onDismissed;
  final VoidCallback onCheckPressed;

  const _ShoppingListItem({
    required this.item,
    required this.index,
    required this.onDismissed,
    required this.onCheckPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(item + index.toString()),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.redAccent,
          borderRadius: BorderRadius.circular(15),
        ),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (direction) => onDismissed(),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            // ignore: deprecated_member_use
            BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10),
          ],
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 5,
          ),
          leading: const Icon(
            Icons.shopping_basket_outlined,
            color: AppTheme.primary,
          ),
          title: Text(
            item,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          ),
          trailing: IconButton(
            icon: const Icon(
              Icons.check_circle_outline,
              color: AppTheme.secondary,
            ),
            onPressed: onCheckPressed,
          ),
        ),
      ),
    );
  }
}
