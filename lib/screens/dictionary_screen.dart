import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../features/language/domain/entities/app_language.dart';
import '../features/dictionary/domain/entities/dictionary_word.dart';
import '../features/dictionary/presentation/providers/dictionary_providers.dart';
import '../features/dictionary/domain/usecases/search_dictionary.dart';

class DictionaryScreen extends ConsumerStatefulWidget {
  final AppLanguage language;

  const DictionaryScreen({super.key, required this.language});

  @override
  ConsumerState<DictionaryScreen> createState() => _DictionaryScreenState();
}

class _DictionaryScreenState extends ConsumerState<DictionaryScreen> {
  String _selectedCategory = 'all';
  String _searchQuery = '';
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<DictionaryWord> get _filteredWords {
    return ref.read(dictionaryWordsProvider(
      SearchDictionaryParams(query: _searchQuery, category: _selectedCategory),
    ));
  }

  String _getLangCode() {
    return widget.language.code;
  }

  String _getLocalizedText(String ko, String uz, String ru, String vi) {
    switch (widget.language) {
      case AppLanguage.korean:
        return ko;
      case AppLanguage.uzbek:
        return uz;
      case AppLanguage.russian:
        return ru;
      case AppLanguage.vietnamese:
        return vi;
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredWords;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: Text(_getLocalizedText(
          '운전면허 용어사전',
          'Haydovchilik lug\'ati',
          'Словарь водителя',
          'Từ điển lái xe',
        )),
        backgroundColor: const Color(0xFF0047A0),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Search bar
          Container(
            color: const Color(0xFF0047A0),
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: TextField(
              controller: _searchController,
              onChanged: (v) => setState(() => _searchQuery = v),
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: _getLocalizedText(
                  '검색...',
                  'Qidirish...',
                  'Поиск...',
                  'Tìm kiếm...',
                ),
                hintStyle: const TextStyle(color: Colors.white54),
                prefixIcon: const Icon(Icons.search, color: Colors.white70),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, color: Colors.white70),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
                filled: true,
                fillColor: Colors.white.withValues(alpha: 0.15),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
            ),
          ),

          // Category chips
          Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  _buildCategoryChip('all', _getLocalizedText(
                      '전체', 'Barchasi', 'Все', 'Tất cả'), Icons.list),
                  _buildCategoryChip('signs', _getLocalizedText(
                      '표지판', 'Belgilar', 'Знаки', 'Biển báo'), Icons.signpost),
                  _buildCategoryChip('rules', _getLocalizedText(
                      '규칙', 'Qoidalar', 'Правила', 'Luật'), Icons.gavel),
                  _buildCategoryChip('vehicle', _getLocalizedText(
                      '차량', 'Transport', 'Транспорт', 'Xe cộ'), Icons.directions_car),
                  _buildCategoryChip('road', _getLocalizedText(
                      '도로', 'Yo\'l', 'Дорога', 'Đường'), Icons.add_road),
                  _buildCategoryChip('safety', _getLocalizedText(
                      '안전', 'Xavfsizlik', 'Безопасность', 'An toàn'), Icons.health_and_safety),
                  _buildCategoryChip('parking', _getLocalizedText(
                      '주차', 'Parking', 'Парковка', 'Đỗ xe'), Icons.local_parking),
                ],
              ),
            ),
          ),

          // Word count
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: [
                Text(
                  '${filtered.length} ${_getLocalizedText('단어', 'so\'z', 'слов', 'từ')}',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),

          // Words list
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.search_off, size: 60, color: Colors.grey[300]),
                        const SizedBox(height: 12),
                        Text(
                          _getLocalizedText(
                            '결과 없음',
                            'Natija topilmadi',
                            'Ничего не найдено',
                            'Không tìm thấy',
                          ),
                          style: TextStyle(color: Colors.grey[400], fontSize: 16),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: filtered.length,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    itemBuilder: (context, index) {
                      return _buildWordCard(filtered[index]);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChip(String category, String label, IconData icon) {
    final isSelected = _selectedCategory == category;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: GestureDetector(
        onTap: () => setState(() => _selectedCategory = category),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF0047A0) : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected ? const Color(0xFF0047A0) : Colors.grey.shade300,
            ),
            boxShadow: isSelected
                ? [BoxShadow(color: const Color(0xFF0047A0).withValues(alpha: 0.3), blurRadius: 6, offset: const Offset(0, 2))]
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: isSelected ? Colors.white : Colors.grey[600]),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? Colors.white : Colors.grey[700],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWordCard(DictionaryWord word) {
    final categoryColor = _getCategoryColor(word.category);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _showWordDetail(word),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              // Category icon
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: categoryColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: Text(word.emoji, style: const TextStyle(fontSize: 20)),
                ),
              ),
              const SizedBox(width: 12),
              // Text
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Korean (main)
                    Text(
                      word.ko,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1A1A2E),
                      ),
                    ),
                    const SizedBox(height: 3),
                    // Translation
                    Text(
                      word.getText(_getLangCode()),
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: Colors.grey[400], size: 20),
            ],
          ),
        ),
      ),
    );
  }

  void _showWordDetail(DictionaryWord word) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle
            Center(
              child: Container(
                width: 40, height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Emoji + Korean
            Row(
              children: [
                Text(word.emoji, style: const TextStyle(fontSize: 36)),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        word.ko,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1A1A2E),
                        ),
                      ),
                      if (word.pronunciation != null)
                        Text(
                          word.pronunciation!,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[500],
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 12),

            // Translations
            _buildTranslationRow('🇺🇿', 'O\'zbekcha', word.uz),
            const SizedBox(height: 10),
            _buildTranslationRow('🇷🇺', 'Русский', word.ru),
            const SizedBox(height: 10),
            _buildTranslationRow('🇻🇳', 'Tiếng Việt', word.vi),

            if (word.example != null) ...[
              const SizedBox(height: 20),
              const Divider(),
              const SizedBox(height: 12),
              Text(
                _getLocalizedText('예문', 'Misol', 'Пример', 'Ví dụ'),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[500],
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF0047A0).withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  word.example!,
                  style: const TextStyle(fontSize: 14, height: 1.5),
                ),
              ),
            ],

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildTranslationRow(String flag, String lang, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(flag, style: const TextStyle(fontSize: 20)),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(lang, style: TextStyle(fontSize: 11, color: Colors.grey[400])),
              const SizedBox(height: 2),
              Text(
                text,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'signs':
        return Colors.red;
      case 'rules':
        return Colors.indigo;
      case 'vehicle':
        return Colors.teal;
      case 'road':
        return Colors.orange;
      case 'safety':
        return Colors.green;
      case 'parking':
        return Colors.purple;
      default:
        return Colors.blue;
    }
  }

}
