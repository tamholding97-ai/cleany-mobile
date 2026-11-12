import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// CSS `margin-top: -Npx`: the child is pulled up over what's above it and
/// everything after it moves up too, which a `Transform` can't do.
class NegativeTopMargin extends SingleChildRenderObjectWidget {
  const NegativeTopMargin({
    super.key,
    required this.margin,
    required Widget super.child,
  });

  final double margin;

  @override
  RenderPull createRenderObject(BuildContext context) => RenderPull(margin);

  @override
  void updateRenderObject(BuildContext context, RenderPull renderObject) =>
      renderObject.margin = margin;
}

class RenderPull extends RenderShiftedBox {
  RenderPull(this._margin) : super(null);

  double _margin;
  set margin(double value) {
    if (_margin == value) return;
    _margin = value;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    final child = this.child!;
    child.layout(constraints.loosen(), parentUsesSize: true);
    (child.parentData! as BoxParentData).offset = Offset(0, -_margin);
    size = constraints.constrain(
      Size(child.size.width, child.size.height - _margin),
    );
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    final child = this.child!;
    final offset = (child.parentData! as BoxParentData).offset;
    return result.addWithPaintOffset(
      offset: offset,
      position: position,
      hitTest: (result, transformed) =>
          child.hitTest(result, position: transformed),
    );
  }
}
