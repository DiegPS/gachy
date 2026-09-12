import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../tokens/app_tokens.dart';

class AppTableColumn {
  final String title;
  final double? width;
  final bool isSortable;
  final TextAlign textAlign;

  const AppTableColumn({
    required this.title,
    this.width,
    this.isSortable = false,
    this.textAlign = TextAlign.left,
  });
}

class AppTable extends StatelessWidget {
  final List<AppTableColumn> columns;
  final int itemCount;
  final Widget Function(
    BuildContext context,
    int index,
    bool isHovered,
    bool isSelected,
  )
  rowBuilder;
  final ValueChanged<int>? onRowTap;
  final Function(int index, Offset position)? onRowSecondaryTap;
  final Set<int> selectedIndices;
  final int? sortColumnIndex;
  final bool isSortAscending;
  final ValueChanged<int>? onSort;
  final ScrollController? scrollController;
  final VoidCallback? onLoadMore;
  final bool isLoadingMore;
  final double? minimumWidth;

  const AppTable({
    super.key,
    required this.columns,
    required this.itemCount,
    required this.rowBuilder,
    this.onRowTap,
    this.onRowSecondaryTap,
    this.selectedIndices = const {},
    this.sortColumnIndex,
    this.isSortAscending = true,
    this.onSort,
    this.scrollController,
    this.onLoadMore,
    this.isLoadingMore = false,
    this.minimumWidth,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final table = Container(
          decoration: BoxDecoration(
            color: context.appColors.surface,
            borderRadius: AppRadius.border12,
            border: Border.all(color: context.appColors.borderCard),
          ),
          child: Column(
            children: [
              // Header
              Container(
                height: 38,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.spacing16,
                ),
                decoration: BoxDecoration(
                  color: context.appColors.backgroundElevated,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(AppRadius.r12),
                    topRight: Radius.circular(AppRadius.r12),
                  ),
                  border: Border(
                    bottom: BorderSide(
                      color: context.appColors.borderCard,
                      width: 1,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    for (int i = 0; i < columns.length; i++) ...[
                      if (columns[i].width != null)
                        SizedBox(
                          width: columns[i].width,
                          child: _buildHeaderCell(context, columns[i], i),
                        )
                      else
                        Expanded(
                          child: _buildHeaderCell(context, columns[i], i),
                        ),
                    ],
                  ],
                ),
              ),

              // Rows
              Expanded(
                child: itemCount == 0
                    ? const SizedBox.shrink()
                    : Stack(
                        children: [
                          NotificationListener<ScrollNotification>(
                            onNotification: (notification) {
                              if (notification.metrics.extentAfter < 440) {
                                onLoadMore?.call();
                              }
                              return false;
                            },
                            child: ListView.builder(
                              controller: scrollController,
                              itemCount: itemCount,
                              itemExtent: 44,
                              itemBuilder: (context, index) {
                                final isSelected = selectedIndices.contains(
                                  index,
                                );
                                return _TableRowWrapper(
                                  index: index,
                                  isSelected: isSelected,
                                  onTap: () => onRowTap?.call(index),
                                  onSecondaryTap: (pos) =>
                                      onRowSecondaryTap?.call(index, pos),
                                  child: rowBuilder(
                                    context,
                                    index,
                                    false,
                                    isSelected,
                                  ),
                                );
                              },
                            ),
                          ),
                          if (isLoadingMore)
                            const Positioned(
                              left: 0,
                              right: 0,
                              bottom: 0,
                              child: LinearProgressIndicator(minHeight: 2),
                            ),
                        ],
                      ),
              ),
            ],
          ),
        );

        if (minimumWidth == null || constraints.maxWidth >= minimumWidth!) {
          return table;
        }

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: math.max(constraints.maxWidth, minimumWidth!),
            height: constraints.maxHeight,
            child: table,
          ),
        );
      },
    );
  }

  Widget _buildHeaderCell(
    BuildContext context,
    AppTableColumn column,
    int index,
  ) {
    final isCurrentSort = sortColumnIndex == index;
    final child = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: column.textAlign == TextAlign.right
          ? MainAxisAlignment.end
          : (column.textAlign == TextAlign.center
                ? MainAxisAlignment.center
                : MainAxisAlignment.start),
      children: [
        Flexible(
          child: Text(
            column.title,
            style: AppTypography.labelSmall.copyWith(
              color: isCurrentSort
                  ? context.appColors.goldAccent
                  : context.appColors.textSecondary,
              fontWeight: FontWeight.w700,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (column.isSortable) ...[
          const SizedBox(width: AppSpacing.spacing4),
          Icon(
            isCurrentSort
                ? (isSortAscending ? Icons.arrow_upward : Icons.arrow_downward)
                : Icons.unfold_more,
            size: 13,
            color: isCurrentSort
                ? context.appColors.goldAccent
                : context.appColors.textMuted,
          ),
        ],
      ],
    );

    if (column.isSortable && onSort != null) {
      return MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(onTap: () => onSort!(index), child: child),
      );
    }
    return child;
  }
}

class _TableRowWrapper extends StatefulWidget {
  final int index;
  final bool isSelected;
  final VoidCallback? onTap;
  final Function(Offset position)? onSecondaryTap;
  final Widget child;

  const _TableRowWrapper({
    required this.index,
    required this.isSelected,
    this.onTap,
    this.onSecondaryTap,
    required this.child,
  });

  @override
  State<_TableRowWrapper> createState() => _TableRowWrapperState();
}

class _TableRowWrapperState extends State<_TableRowWrapper> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    Color bg = Colors.transparent;
    if (widget.isSelected) {
      bg = context.appColors.goldAccent.withOpacity(0.12);
    } else if (_isHovered) {
      bg = context.appColors.surfaceCardHover.withOpacity(0.6);
    } else if (widget.index.isOdd) {
      bg = context.appColors.surfaceCard.withOpacity(0.2);
    }

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        onSecondaryTapUp: (details) {
          widget.onSecondaryTap?.call(details.globalPosition);
        },
        child: Container(
          decoration: BoxDecoration(
            color: bg,
            border: Border(
              bottom: BorderSide(
                color: context.appColors.borderSubtle.withOpacity(0.5),
                width: 0.8,
              ),
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.spacing16),
          alignment: Alignment.centerLeft,
          child: widget.child,
        ),
      ),
    );
  }
}
