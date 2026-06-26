import 'package:flutter/material.dart';
import '../data/models/word.dart';
import '../services/progress_service.dart';

class WordCard extends StatefulWidget {
  final Word word;
  final VoidCallback? onTap;

  const WordCard({super.key, required this.word, this.onTap});

  @override
  State<WordCard> createState() => _WordCardState();
}

class _WordCardState extends State<WordCard> {
  final _progress = ProgressService();
  bool _isFavorite = false;

  @override
  void initState() {
    super.initState();
    _isFavorite = _progress.wordScores[widget.word.id] != null &&
        _progress.getWordScore(widget.word.id) >= 5;
  }

  Color _masteryColor(int score) {
    if (score >= 4) return Colors.green;
    if (score >= 2) return Colors.orange;
    return Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final score = _progress.getWordScore(widget.word.id);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: widget.onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header row: English word, mastery dot, favorite
              Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _masteryColor(score),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      widget.word.english,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      _isFavorite ? Icons.favorite : Icons.favorite_border,
                      color: _isFavorite ? Colors.redAccent : colorScheme.onSurfaceVariant,
                    ),
                    onPressed: () {
                      setState(() => _isFavorite = !_isFavorite);
                    },
                  ),
                ],
              ),

              // Bangla + pronunciation
              Text(
                widget.word.bangla,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: colorScheme.primary,
                ),
              ),
              if (widget.word.pronunciation.isNotEmpty)
                Text(
                  '(${widget.word.pronunciation})',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontStyle: FontStyle.italic,
                  ),
                ),

              const SizedBox(height: 8),

              // Part of speech chip
              if (widget.word.partOfSpeech.isNotEmpty)
                Chip(
                  label: Text(
                    widget.word.partOfSpeech,
                    style: theme.textTheme.labelSmall,
                  ),
                  backgroundColor: colorScheme.secondaryContainer,
                  side: BorderSide.none,
                  padding: EdgeInsets.zero,
                  visualDensity: VisualDensity.compact,
                ),

              // Definition
              if (widget.word.definition.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  widget.word.definition,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurface,
                  ),
                ),
              ],

              // Example sentences
              if (widget.word.exampleEn.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  'EN: ${widget.word.exampleEn}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              if (widget.word.exampleBn.isNotEmpty)
                Text(
                  'BN: ${widget.word.exampleBn}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),

              // Synonyms
              if (widget.word.synonyms.isNotEmpty) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    Text('Synonyms:', style: theme.textTheme.labelSmall),
                    ...widget.word.synonyms.map((s) => Chip(
                          label: Text(s, style: theme.textTheme.labelSmall),
                          backgroundColor: colorScheme.tertiaryContainer,
                          side: BorderSide.none,
                          visualDensity: VisualDensity.compact,
                          padding: EdgeInsets.zero,
                        )),
                  ],
                ),
              ],

              // Antonyms
              if (widget.word.antonyms.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    Text('Antonyms:', style: theme.textTheme.labelSmall),
                    ...widget.word.antonyms.map((a) => Chip(
                          label: Text(a, style: theme.textTheme.labelSmall),
                          backgroundColor: colorScheme.errorContainer,
                          side: BorderSide.none,
                          visualDensity: VisualDensity.compact,
                          padding: EdgeInsets.zero,
                        )),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
