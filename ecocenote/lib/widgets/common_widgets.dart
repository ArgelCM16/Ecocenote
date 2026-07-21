import 'package:flutter/material.dart';

class AppSpinner extends StatelessWidget {
  final String label;
  const AppSpinner({super.key, this.label = 'Cargando...'});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 64),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(
            width: 32,
            height: 32,
            child: CircularProgressIndicator(strokeWidth: 3, color: Color(0xFF0D9488)),
          ),
          const SizedBox(height: 12),
          Text(label, style: const TextStyle(fontSize: 13, color: Colors.grey)),
        ],
      ),
    );
  }
}

class ErrorBanner extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;
  const ErrorBanner({super.key, required this.message, this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF2F2),
        border: Border.all(color: const Color(0xFFFECACA)),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline, color: Color(0xFFEF4444), size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Error al conectar con el servidor. Por favor, reintenta más tarde.',
                  style: TextStyle(fontSize: 13, color: Color(0xFFB91C1C), fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(message, style: const TextStyle(fontSize: 11, color: Color(0xFFEF4444))),
              ],
            ),
          ),
          if (onRetry != null)
            IconButton(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh, size: 18, color: Color(0xFFEF4444)),
            ),
        ],
      ),
    );
  }
}

class EmptyStateView extends StatelessWidget {
  final VoidCallback onReset;
  const EmptyStateView({super.key, required this.onReset});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 56, horizontal: 24),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(color: Color(0xFFECFDF5), shape: BoxShape.circle),
            child: const Icon(Icons.water_outlined, color: Color(0xFF34D399), size: 32),
          ),
          const SizedBox(height: 12),
          const Text(
            'Ningún cenote coincide con todos tus filtros',
            textAlign: TextAlign.center,
            style: TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF374151)),
          ),
          const SizedBox(height: 4),
          const Text(
            'Prueba ampliando la distancia o quitando alguna condición.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: Colors.grey),
          ),
          const SizedBox(height: 14),
          ElevatedButton(
            onPressed: onReset,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0D9488),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            ),
            child: const Text('Restablecer filtros', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}

class TypeBadge extends StatelessWidget {
  final String type;
  const TypeBadge({super.key, required this.type});

  @override
  Widget build(BuildContext context) {
    final isCave = type == 'Caverna';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isCave ? const Color(0xFFF1F5F9) : const Color(0xFFF0F9FF),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        type,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: isCave ? const Color(0xFF475569) : const Color(0xFF0284C7),
        ),
      ),
    );
  }
}

class SectionTopBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final VoidCallback? onBack;
  const SectionTopBar({super.key, required this.title, this.onBack});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      leading: onBack != null
          ? IconButton(icon: const Icon(Icons.arrow_back, color: Colors.grey), onPressed: onBack)
          : null,
      automaticallyImplyLeading: false,
      title: Text(title, style: const TextStyle(color: Color(0xFF1F2937), fontWeight: FontWeight.bold, fontSize: 18)),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(56);
}
