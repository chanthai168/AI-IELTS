import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

class ModeActionCard extends StatelessWidget {
  final String title;
  final Color color;
  final String? route;
  final String? routeName;
  final Map<String, String> pathParameters;
  final Map<String, dynamic> queryParameters;
  final VoidCallback? onTap;

  const ModeActionCard({
    super.key,
    required this.title,
    required this.color,
    this.route,
    this.routeName,
    this.pathParameters = const {},
    this.queryParameters = const {},
    this.onTap,
  }) : assert(
          route != null || routeName != null || onTap != null,
          'Provide either route, routeName, or onTap',
        );

  void _handleTap(BuildContext context) {
    if (onTap != null) {
      onTap!();
      return;
    }
    if (routeName != null) {
      context.goNamed(
        routeName!,
        pathParameters: pathParameters,
        queryParameters: queryParameters,
      );
      return;
    }
    if (route != null) {
      context.push(route!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _handleTap(context),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 34),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const Icon(
                Icons.arrow_forward,
                color: Colors.white,
                size: 24,
              ),
            ],
          ),
        ),
      ),
    );
  }
}