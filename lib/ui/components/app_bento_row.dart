import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

class AppBentoRow extends MultiChildRenderObjectWidget {
  final int leftFlex;
  final int rightFlex;
  final double gap;

  AppBentoRow({
    super.key,
    required Widget left,
    required Widget right,
    this.leftFlex = 1,
    this.rightFlex = 1,
    this.gap = 16,
  }) : super(children: [left, right]);

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _BentoRow(leftFlex, rightFlex, gap);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant RenderBox renderObject,
  ) {
    (renderObject as _BentoRow).update(leftFlex, rightFlex, gap);
  }
}

class _BentoParentData extends ContainerBoxParentData<RenderBox> {}

class _BentoRow extends RenderBox
    with
        ContainerRenderObjectMixin<
          RenderBox,
          ContainerBoxParentData<RenderBox>
        >,
        RenderBoxContainerDefaultsMixin<
          RenderBox,
          ContainerBoxParentData<RenderBox>
        > {
  _BentoRow(this.leftFlex, this.rightFlex, this.gap);
  int leftFlex;
  int rightFlex;
  double gap;

  void update(int left, int right, double spacing) {
    if (leftFlex == left && rightFlex == right && gap == spacing) return;
    leftFlex = left;
    rightFlex = right;
    gap = spacing;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    child.parentData = _BentoParentData();
  }

  @override
  void performLayout() {
    final left = firstChild!;
    final right = lastChild!;
    final width = constraints.maxWidth;
    final leftWidth = (width - gap) * leftFlex / (leftFlex + rightFlex);
    final rightWidth = width - gap - leftWidth;
    // Measure real layouts: descendants may contain LayoutBuilder, which
    // cannot answer intrinsic-size queries.
    left.layout(
      BoxConstraints.tightFor(width: leftWidth),
      parentUsesSize: true,
    );
    right.layout(
      BoxConstraints.tightFor(width: rightWidth),
      parentUsesSize: true,
    );
    final height = constraints.constrainHeight(
      math.max(left.size.height, right.size.height),
    );
    left.layout(
      BoxConstraints(
        minWidth: leftWidth,
        maxWidth: leftWidth,
        minHeight: height,
      ),
      parentUsesSize: true,
    );
    right.layout(
      BoxConstraints(
        minWidth: rightWidth,
        maxWidth: rightWidth,
        minHeight: height,
      ),
      parentUsesSize: true,
    );
    (left.parentData! as ContainerBoxParentData<RenderBox>).offset =
        Offset.zero;
    (right.parentData! as ContainerBoxParentData<RenderBox>).offset = Offset(
      leftWidth + gap,
      0,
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
