import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/metadata/models/visual_asset_type.dart';
import '../../data/metadata/visual_metadata_service.dart';
import '../../domain/models/wish.dart';
import '../tokens/app_tokens.dart';

enum AppItemCardSize {
  small(width: 44.0, height: 66.0, radius: 8.0),
  medium(width: 56.0, height: 84.0, radius: 10.0),
  large(width: 80.0, height: 120.0, radius: 12.0);

  final double width;
  final double height;
  final double radius;

  const AppItemCardSize({
    required this.width,
    required this.height,
    required this.radius,
  });
}

/// A collectible vertical card widget showcasing character/weapon Card Art ([VisualAssetType.card]),
/// with seamless failover to icon and procedural monogram fallback.
class AppItemCard extends ConsumerStatefulWidget {
  final String? canonicalItemId;
  final String itemName;
  final int rarity;
  final WishItemType itemType;
  final AppItemCardSize size;
  final bool showBorder;
  final bool hasGlow;

  const AppItemCard({
    super.key,
    this.canonicalItemId,
    required this.itemName,
    this.rarity = 5,
    this.itemType = WishItemType.character,
    this.size = AppItemCardSize.medium,
    this.showBorder = true,
    this.hasGlow = false,
  });

  @override
  ConsumerState<AppItemCard> createState() => _AppItemCardState();
}

class _AppItemCardState extends ConsumerState<AppItemCard> {
  File? _imageFile;

  @override
  void initState() {
    super.initState();
    _loadImage();
  }

  @override
  void didUpdateWidget(covariant AppItemCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.canonicalItemId != widget.canonicalItemId ||
        oldWidget.itemName != widget.itemName) {
      _imageFile = null;
      _loadImage();
    }
  }

  Future<void> _loadImage() async {
    final service = ref.read(visualMetadataServiceProvider);

    try {
      // 1. Try resolving vertical Card Art
      var file = await service.resolveCardFile(
        canonicalItemId: widget.canonicalItemId,
        fallbackName: widget.itemName,
        itemType: widget.itemType,
        rarity: widget.rarity,
      );

      // 2. If card art is unavailable (e.g. for weapons), fall back to standard icon
      file ??= await service.resolveIconFile(
        canonicalItemId: widget.canonicalItemId,
        fallbackName: widget.itemName,
        itemType: widget.itemType,
        rarity: widget.rarity,
      );

      if (mounted) {
        setState(() {
          _imageFile = file;
        });
      }
    } catch (_) {}
  }

  Color _getRarityColor() {
    if (widget.rarity == 5) return context.appColors.rarity5;
    if (widget.rarity == 4) return context.appColors.rarity4;
    return context.appColors.rarity3;
  }

  Color _getRarityBg() {
    if (widget.rarity == 5) return context.appColors.rarity5Bg;
    if (widget.rarity == 4) return context.appColors.rarity4Bg;
    return context.appColors.rarity3Bg;
  }

  Color _getRarityBorder() {
    if (widget.rarity == 5) return context.appColors.rarity5Border;
    if (widget.rarity == 4) return context.appColors.rarity4Border;
    return context.appColors.rarity3Border;
  }

  @override
  Widget build(BuildContext context) {
    final w = widget.size.width;
    final h = widget.size.height;
    final radius = BorderRadius.circular(widget.size.radius);
    final borderColor = _getRarityBorder();
    final bgColor = _getRarityBg();
    final mainColor = _getRarityColor();

    return Container(
      width: w,
      height: h,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: radius,
        border: widget.showBorder
            ? Border.all(
                color: borderColor,
                width: widget.size == AppItemCardSize.large ? 1.5 : 1.0,
              )
            : null,
        boxShadow: widget.hasGlow && widget.rarity == 5
            ? [
                BoxShadow(
                  color: context.appColors.rarity5.withOpacity(0.25),
                  blurRadius: 10,
                  spreadRadius: 1,
                ),
              ]
            : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Background gradient
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [mainColor.withOpacity(0.12), bgColor],
              ),
            ),
          ),

          // Main Card Image
          if (_imageFile != null && _imageFile!.existsSync())
            Image.file(
              _imageFile!,
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              errorBuilder: (context, error, stackTrace) =>
                  _buildFallback(mainColor),
            )
          else
            _buildFallback(mainColor),

          // Subtle bottom vignette for card depth
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: h * 0.35,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black.withOpacity(0.4)],
                ),
              ),
            ),
          ),

          // Rarity star bar at bottom
          Positioned(
            left: 0,
            right: 0,
            bottom: 2,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                widget.rarity,
                (i) => Icon(
                  Icons.star,
                  size: widget.size == AppItemCardSize.small ? 7 : 9,
                  color: mainColor,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFallback(Color mainColor) {
    final initials = widget.itemName.trim().isNotEmpty
        ? widget.itemName
              .trim()
              .split(' ')
              .take(2)
              .map((e) => e.isNotEmpty ? e[0].toUpperCase() : '')
              .join()
        : '?';

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            widget.itemType == WishItemType.weapon
                ? Icons.shield
                : Icons.person,
            size: widget.size == AppItemCardSize.small ? 16 : 22,
            color: mainColor.withOpacity(0.5),
          ),
          const SizedBox(height: 2),
          Text(
            initials,
            style: AppTypography.labelSmall.copyWith(
              color: mainColor,
              fontWeight: FontWeight.w700,
              fontSize: widget.size == AppItemCardSize.small ? 9 : 11,
            ),
          ),
        ],
      ),
    );
  }
}
