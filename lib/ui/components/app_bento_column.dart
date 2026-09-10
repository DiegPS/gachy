import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// A two-cell vertical bento track that preserves its gap and distributes any
/// height imposed by a surrounding bento row between both visible cells.
class AppBentoColumn extends MultiChildRenderObjectWidget {
  final int topFlex;
  final int bottomFlex;
  final double gap;

  AppBentoColumn({
    super.key,
    required Widget top,
    required Widget bottom,
    this.topFlex = 1,
    this.bottomFlex = 1,
    this.gap = 16,
  }) : super(children: [top, bottom]);

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _BentoColumn(topFlex, bottomFlex, gap);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant RenderBox renderObject,
  ) {
    (renderObject as _BentoColumn).update(topFlex, bottomFlex, gap);
  }
}

class _BentoColumnParentData extends ContainerBoxParentData<RenderBox> {}

class _BentoColumn extends RenderBox
    with
        ContainerRenderObjectMixin<
          RenderBox,
          ContainerBoxParentData<RenderBox>
        >,
        RenderBoxContainerDefaultsMixin<
          RenderBox,
          ContainerBoxParentData<RenderBox>
        > {
  _BentoColumn(this.topFlex, this.bottomFlex, this.gap);

  int topFlex;
  int bottomFlex;
  double gap;

  void update(int top, int bottom, double spacing) {
    if (topFlex == top && bottomFlex == bottom && gap == spacing) return;
    topFlex = top;
    bottomFlex = bottom;
    gap = spacing;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _BentoColumnParentData) {
      child.parentData = _BentoColumnParentData();
    }
  }

  @override
  void performLayout() {
    final top = firstChild!;
    final bottom = lastChild!;
    final width = constraints.maxWidth;
    final measurementConstraints = BoxConstraints.tightFor(width: width);

    top.layout(measurementConstraints, parentUsesSize: true);
    bottom.layout(measurementConstraints, parentUsesSize: true);

    final totalFlex = topFlex + bottomFlex;
    final trackUnit = math.max(
      top.size.height / topFlex,
      bottom.size.height / bottomFlex,
    );
    final naturalHeight = trackUnit * totalFlex + gap;
    final height = constraints.constrainHeight(naturalHeight);
    final availableHeight = math.max(0.0, height - gap);
    final topHeight = availableHeight * topFlex / totalFlex;
    final bottomHeight = availableHeight - topHeight;

    top.layout(
      BoxConstraints.tightFor(width: width, height: topHeight),
      parentUsesSize: true,
    );
    bottom.layout(
      BoxConstraints.tightFor(width: width, height: bottomHeight),
      parentUsesSize: true,
    );

    (top.parentData! as ContainerBoxParentData<RenderBox>).offset = Offset.zero;
    (bottom.parentData! as ContainerBoxParentData<RenderBox>).offset = Offset(
      0,
      topHeight + gap,
    );
    size = Size(width, height);
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
