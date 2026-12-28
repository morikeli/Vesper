import 'package:flutter/widgets.dart';

class ShortsScrollPhysics extends PageScrollPhysics {
  const ShortsScrollPhysics({super.parent});

  @override
  ShortsScrollPhysics applyTo(ScrollPhysics? ancestor) {
    return ShortsScrollPhysics(parent: buildParent(ancestor));
  }

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) {
    if (position.viewportDimension <= 0) {
      return super.createBallisticSimulation(position, velocity);
    }

    if ((velocity <= 0 && position.pixels <= position.minScrollExtent) ||
        (velocity >= 0 && position.pixels >= position.maxScrollExtent)) {
      return super.createBallisticSimulation(position, velocity);
    }

    final page = position.pixels / position.viewportDimension;

    final tolerance = toleranceFor(position);

    // Determine how far the user needs to drag before changing videos during a slow swipe.
    // In this case, 8% of screen height
    const swipeThreshold = 0.08;

    double targetPage;

    if (velocity > tolerance.velocity) {
      targetPage = page.floorToDouble() + 1;
    } else if (velocity < -tolerance.velocity) {
      targetPage = page.ceilToDouble() - 1;
    } else {
      final currentPage = page.roundToDouble();
      final displacement = page - currentPage;

      if (displacement >= swipeThreshold) {
        targetPage = currentPage + 1;
      } else if (displacement <= -swipeThreshold) {
        targetPage = currentPage - 1;
      } else {
        targetPage = currentPage;
      }
    }

    final targetPixels = (targetPage * position.viewportDimension)
        .clamp(position.minScrollExtent, position.maxScrollExtent)
        .toDouble();

    if ((targetPixels - position.pixels).abs() < tolerance.distance) {
      return null;
    }

    return ScrollSpringSimulation(
      const SpringDescription(mass: 1, stiffness: 300, damping: 30),
      position.pixels,
      targetPixels,
      velocity,
      tolerance: tolerance,
    );
  }
}
