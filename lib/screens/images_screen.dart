import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../services/api_service.dart';

class ImagesScreen extends StatefulWidget {
  const ImagesScreen({super.key});

  @override
  State<ImagesScreen> createState() => _ImagesScreenState();
}

class _ImagesScreenState extends State<ImagesScreen> {
  final _queryCtrl = TextEditingController();
  List<Map<String, dynamic>>? _images;
  bool _loading = false;
  String _lastQuery = '';

  Future<void> _search() async {
    final query = _queryCtrl.text.trim();
    if (query.isEmpty) return;
    _lastQuery = query;
    setState(() => _loading = true);
    try {
      final images = await ApiService.searchImages(query: query, count: 12);
      if (mounted) setState(() => _images = images);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$e')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showImagePreview(Map<String, dynamic> img) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _ImagePreviewScreen(img: img),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Images'),
        actions: _images != null && _images!.isNotEmpty
            ? [
                IconButton(
                  icon: const Icon(Icons.refresh_rounded),
                  tooltip: 'Shuffle',
                  onPressed: _lastQuery.isNotEmpty ? _search : null,
                ),
              ]
            : null,
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            child: Material(
              elevation: 0,
              borderRadius: BorderRadius.circular(16),
              color: cs.surfaceContainerLow,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Row(
                  children: [
                    Icon(Icons.search_rounded, color: cs.onSurfaceVariant),
                    const SizedBox(width: 4),
                    Expanded(
                      child: TextField(
                        controller: _queryCtrl,
                        decoration: const InputDecoration(
                          hintText: 'Search photos...',
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 14),
                        ),
                        onSubmitted: (_) => _search(),
                      ),
                    ),
                    if (_queryCtrl.text.isNotEmpty)
                      IconButton(
                        icon: const Icon(Icons.clear_rounded, size: 20),
                        onPressed: () { _queryCtrl.clear(); setState(() {}); },
                      ),
                    FilledButton(
                      onPressed: _loading ? null : _search,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(48, 44),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: _loading
                          ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Icon(Icons.search_rounded, size: 22),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: _buildBody(theme, cs),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(ThemeData theme, ColorScheme cs) {
    if (_loading && _images == null) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_images == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80, height: 80,
              decoration: BoxDecoration(
                color: cs.primaryContainer,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(Icons.image_search_rounded, size: 40, color: cs.primary),
            ),
            const SizedBox(height: 16),
            Text('Search for images', style: theme.textTheme.titleMedium?.copyWith(
              color: cs.onSurfaceVariant,
            )),
            const SizedBox(height: 4),
            Text('Try "nature", "technology", "travel"', style: theme.textTheme.bodySmall?.copyWith(
              color: cs.onSurfaceVariant,
            )),
          ],
        ),
      );
    }

    if (_images!.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off_rounded, size: 64, color: cs.onSurfaceVariant),
            const SizedBox(height: 16),
            Text('No images found', style: theme.textTheme.titleMedium),
          ],
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 0.8,
      ),
      itemCount: _images!.length,
      itemBuilder: (ctx, i) {
        final img = _images![i];
        return _ImageGridItem(
          img: img,
          onTap: () => _showImagePreview(img),
        );
      },
    );
  }

  @override
  void dispose() {
    _queryCtrl.dispose();
    super.dispose();
  }
}

class _ImageGridItem extends StatelessWidget {
  final Map<String, dynamic> img;
  final VoidCallback onTap;

  const _ImageGridItem({required this.img, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Material(
        child: InkWell(
          onTap: onTap,
          child: Stack(
            children: [
              CachedNetworkImage(
                imageUrl: img['thumb'] as String,
                width: double.infinity,
                height: double.infinity,
                fit: BoxFit.cover,
                placeholder: (a, b) => Container(
                  color: cs.surfaceContainerHighest,
                  child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                ),
                errorWidget: (a, b, c) => Container(
                  color: cs.surfaceContainerHighest,
                  child: Icon(Icons.broken_image_rounded, color: cs.onSurfaceVariant),
                ),
              ),
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [Colors.black.withValues(alpha: 0.6), Colors.transparent],
                    ),
                  ),
                  child: Text(
                    img['author'] as String? ?? 'Unknown',
                    style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w500),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ImagePreviewScreen extends StatelessWidget {
  final Map<String, dynamic> img;

  const _ImagePreviewScreen({required this.img});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(img['alt'] as String? ?? 'Photo'),
        actions: [
          IconButton(
            icon: const Icon(Icons.open_in_new_rounded),
            tooltip: 'Open in browser',
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: InteractiveViewer(
              child: Center(
                child: CachedNetworkImage(
                  imageUrl: img['url'] as String,
                  fit: BoxFit.contain,
                  placeholder: (a, b) => const Center(child: CircularProgressIndicator()),
                  errorWidget: (a, b, c) => const Icon(Icons.broken_image_rounded, size: 64),
                ),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Row(
              children: [
                Icon(Icons.person_rounded, color: theme.colorScheme.onSurfaceVariant),
                const SizedBox(width: 8),
                Text('Photo by', style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                )),
                const SizedBox(width: 4),
                Text(img['author'] as String? ?? 'Unknown', style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                )),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
