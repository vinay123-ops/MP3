import 'package:flutter/material.dart';

class SleekSearchBar extends StatelessWidget {
  final TextEditingController controller;
  final Function(String) onChanged;
  final VoidCallback onTap;
  final VoidCallback onVaultTap;
  final bool isSearching;

  const SleekSearchBar({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.onTap,
    required this.onVaultTap,
    required this.isSearching,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF18181B),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: const Color(0xFF27272A)),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 10, offset: const Offset(0, 4)),
          ],
        ),
        child: Row(
          children: [
            const Padding(
              padding: EdgeInsets.only(left: 16),
              child: Icon(Icons.search, color: Color(0xFF71717A)),
            ),
            Expanded(
              child: TextField(
                controller: controller,
                style: const TextStyle(color: Colors.white),
                onChanged: onChanged,
                onTap: onTap,
                decoration: const InputDecoration(
                  hintText: 'Search for a vibe...',
                  hintStyle: TextStyle(color: Color(0xFF71717A)),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                ),
              ),
            ),
            if (isSearching)
              const Padding(
                padding: EdgeInsets.only(right: 12),
                child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFFF43F5E))),
              ),
            // The Vault Button
            Container(
              height: 30,
              width: 1,
              color: const Color(0xFF3F3F46),
              margin: const EdgeInsets.symmetric(horizontal: 8),
            ),
            IconButton(
              icon: const Icon(Icons.favorite, color: Color(0xFFF43F5E)),
              onPressed: onVaultTap,
              tooltip: 'Our Vault',
            ),
          ],
        ),
      ),
    );
  }
}