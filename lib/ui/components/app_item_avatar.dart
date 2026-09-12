import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/metadata/visual_metadata_service.dart';
import '../../domain/models/wish.dart';
import '../../domain/games/game_id.dart';
import '../theme/color_palette.dart';
import '../tokens/app_typography.dart';

enum AppItemAvatarSize {
  micro(24.0, 4.0, 11.0),
  small(32.0, 6.0, 14.0),
  medium(44.0, 8.0, 18.0),
  large(64.0, 12.0, 24.0);

  final double dimension;
  final double radius;
  final double fontSize;

  const AppItemAvatarSize(this.dimension, this.radius, this.fontSize);
}

class AppItemAvatar extends ConsumerStatefulWidget {
  final String? canonicalItemId;
  final String itemName;
  final int rarity;
  final WishItemType itemType;
  final AppItemAvatarSize size;
  final bool showBorder;
  final GameId gameId;

  const AppItemAvatar({
    super.key,
    this.canonicalItemId,
    required this.itemName,
    this.rarity = 5,
    this.itemType = WishItemType.character,
    this.size = AppItemAvatarSize.small,
    this.showBorder = true,
    this.gameId = GameId.genshinImpact,
  });

  @override
  ConsumerState<AppItemAvatar> createState() => _AppItemAvatarState();
}

class _AppItemAvatarState extends ConsumerState<AppItemAvatar> {
  File? _imageFile;
  int _loadRevision = 0;

  @override
  void initState() {
    super.initState();
    _loadImage();
  }

  @override
  void didUpdateWidget(covariant AppItemAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.canonicalItemId != widget.canonicalItemId ||
        oldWidget.itemName != widget.itemName ||
        oldWidget.gameId != widget.gameId) {
      _imageFile = null;
      _loadImage();
    }
  }

  Future<void> _loadImage() async {
    final revision = ++_loadRevision;
    if (widget.gameId != GameId.genshinImpact) return;
    final service = ref.read(visualMetadataServiceProvider);

    try {
      final file = await service.resolveIconFile(
        canonicalItemId: widget.canonicalItemId,
        fallbackName: widget.itemName,
        itemType: widget.itemType,
        rarity: widget.rarity,
      );
      if (mounted && revision == _loadRevision) {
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
    final dim = widget.size.dimension;
    final radius = BorderRadius.circular(widget.size.radius);
    final borderColor = _getRarityBorder();
    final bgColor = _getRarityBg();
    final mainColor = _getRarityColor();

    return Container(
      width: dim,
      height: dim,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: radius,
        border: widget.showBorder
            ? Border.all(
                color: borderColor,
                width: widget.size == AppItemAvatarSize.large ? 1.5 : 1.0,
              )
            : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: _imageFile != null
          ? Image.file(
              _imageFile!,
              width: dim,
              height: dim,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
                  _buildPlaceholder(mainColor),
            )
          : _buildPlaceholder(mainColor),
    );
  }

  Widget _buildPlaceholder(Color mainColor) {
    // Elegant procedural placeholder
    final initial = widget.itemName.trim().isNotEmpty
        ? widget.itemName.trim().characters.first.toUpperCase()
        : '?';

    return Center(
      child:
          widget.itemType == WishItemType.weapon &&
              widget.size != AppItemAvatarSize.micro
          ? Icon(
              Icons.shield_outlined,
              size: widget.size.fontSize,
              color: mainColor.withOpacity(0.8),
            )
          : Text(
              initial,
              style: AppTypography.titleSmall.copyWith(
                fontSize: widget.size.fontSize,
                fontWeight: FontWeight.w700,
                color: mainColor,
                height: 1.0,
              ),
            ),
    );
  }
}
