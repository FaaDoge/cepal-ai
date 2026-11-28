import 'package:flutter/material.dart';
import '../../domain/history/sanitary_distribution.dart';
import '../theme/cepal_theme_tokens.dart';

/// Buscador pill-rounded y fila de 5 chips horizontales (`Todas`, `Mildiu`, `Oídio`, `Botrytis`, `Hoja Sana`)
/// fiel a `02-historial-local.html` de Stitch (HU-05).
class HistorySearchAndFiltersBar extends StatefulWidget {
  const HistorySearchAndFiltersBar({
    super.key,
    required this.searchQuery,
    required this.selectedCategory,
    required this.onSearchChanged,
    required this.onSelectCategory,
  });

  final String searchQuery;
  final HistoryFilterCategory selectedCategory;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<HistoryFilterCategory> onSelectCategory;

  @override
  State<HistorySearchAndFiltersBar> createState() =>
      _HistorySearchAndFiltersBarState();
}

class _HistorySearchAndFiltersBarState
    extends State<HistorySearchAndFiltersBar> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.searchQuery);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Buscador Pill Rounded-Full
        TextField(
          key: const Key('history_search_input'),
          controller: _searchController,
          onChanged: widget.onSearchChanged,
          decoration: InputDecoration(
            hintText: 'Buscar por cuartel, lote o patógeno...',
            filled: true,
            fillColor: CepalThemeTokens.surfaceLight,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 20.0,
              vertical: 14.0,
            ),
            border: OutlineInputBorder(
              borderRadius: CepalThemeTokens.pillRadius,
              borderSide: const BorderSide(
                color: CepalThemeTokens.outlineSubtleLight,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: CepalThemeTokens.pillRadius,
              borderSide: const BorderSide(
                color: CepalThemeTokens.outlineSubtleLight,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12.0),

        // Fila de 5 chips de filtro exactos
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: HistoryFilterCategory.values.map((category) {
              final isSelected = category == widget.selectedCategory;
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: SizedBox(
                  height: 40.0,
                  child: OutlinedButton(
                    key: Key('history_filter_chip_${category.key}'),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: isSelected
                          ? CepalThemeTokens.berry
                          : CepalThemeTokens.surfaceLight,
                      foregroundColor: isSelected
                          ? Colors.white
                          : CepalThemeTokens.onSurfaceSecondaryLight,
                      side: BorderSide(
                        color: isSelected
                            ? CepalThemeTokens.berry
                            : CepalThemeTokens.outlineSubtleLight,
                      ),
                      shape: const StadiumBorder(),
                      padding: const EdgeInsets.symmetric(horizontal: 18.0),
                    ),
                    onPressed: () => widget.onSelectCategory(category),
                    child: Text(
                      category.label,
                      style: TextStyle(
                        fontSize: 13.0,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(growable: false),
          ),
        ),
      ],
    );
  }
}
