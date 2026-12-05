import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

class ScaffoldWithNavBar extends StatelessWidget {
  const ScaffoldWithNavBar({required this.navigationShell, super.key});
  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      // StatefulNavigationShell is itself an IndexedStack of branch navigators
      body: navigationShell,
      
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: navigationShell.currentIndex,
        selectedItemColor: theme.colorScheme.secondary,
        unselectedItemColor: const Color(0xFF484848),
        
        onTap: (index) {
          navigationShell.goBranch(
            index,
            
            // Tapping the active tab resets that branch to its root
            initialLocation: index == navigationShell.currentIndex,
          );
        },
        
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.production_quantity_limits), label: 'Product'),
        ],
      ),
    
    );
  }
}