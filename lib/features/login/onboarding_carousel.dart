import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

class _Slide {
  const _Slide(this.icon, this.titleKey, this.descKey);

  final IconData icon;
  final String titleKey;
  final String descKey;
}

const _slides = [
  _Slide(Icons.send_rounded, 'slide1_title', 'slide1_desc'),
  _Slide(Icons.receipt_long_rounded, 'slide2_title', 'slide2_desc'),
  _Slide(Icons.storefront_rounded, 'slide3_title', 'slide3_desc'),
];

/// Carrousel d'onboarding : 3 slides avec indicateurs à points.
class OnboardingCarousel extends StatefulWidget {
  const OnboardingCarousel({super.key, required this.t});

  final String Function(String) t;

  @override
  State<OnboardingCarousel> createState() => _OnboardingCarouselState();
}

class _OnboardingCarouselState extends State<OnboardingCarousel> {
  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: PageView.builder(
            controller: _controller,
            itemCount: _slides.length,
            onPageChanged: (index) => setState(() => _page = index),
            itemBuilder: (context, index) {
              final slide = _slides[index];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        color: AppColors.orange.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(slide.icon, size: 48, color: AppColors.orange),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      widget.t(slide.titleKey),
                      textAlign: TextAlign.center,
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.t(slide.descKey),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(_slides.length, (index) {
            final isActive = index == _page;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: isActive ? 20 : 8,
              height: 8,
              decoration: BoxDecoration(
                color: isActive ? AppColors.orange : AppColors.orange.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(4),
              ),
            );
          }),
        ),
      ],
    );
  }
}
