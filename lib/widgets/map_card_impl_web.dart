import 'dart:html' as html;
import 'dart:ui_web' as ui_web;
import 'package:flutter/material.dart';

Widget buildMapChild(BuildContext context, double height, String url, {bool tint = false, Color? tintColor}) {
  final ua = html.window.navigator.userAgent.toLowerCase();
  final isMobile = ua.contains('iphone') || ua.contains('ipad') || ua.contains('android');

  if (isMobile) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => html.window.open(url, '_blank'),
        child: SizedBox(
          height: height,
          child: Stack(
            children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Theme.of(context).colorScheme.primary.withValues(alpha: 0.06),
                        Theme.of(context).colorScheme.primary.withValues(alpha: 0.02),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                ),
              ),
              if (tint)
                Positioned.fill(
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(color: tintColor ?? Colors.black.withValues(alpha: 0.04)),
                    ),
                  ),
                ),
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.map, size: 40, color: Theme.of(context).colorScheme.primary),
                    const SizedBox(height: 8),
                    Text('Open in Google Maps', style: Theme.of(context).textTheme.titleMedium),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  final viewType = 'map-embed-${url.hashCode}';
  _registerFactory(viewType, url);
  return Card(
    elevation: 0,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    clipBehavior: Clip.antiAlias,
    child: SizedBox(
      height: height,
      child: Stack(
        children: [
          Positioned.fill(child: HtmlElementView(viewType: viewType)),
          if (tint)
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(color: tintColor ?? Colors.black.withValues(alpha: 0.04)),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

final Set<String> _registered = {};
void _registerFactory(String viewType, String url) {
  if (_registered.contains(viewType)) return;
  _registered.add(viewType);
  ui_web.platformViewRegistry.registerViewFactory(viewType, (int viewId) {
    var embed = url;
    if (embed.contains('www.google.com')) {
      embed = embed.replaceFirst('www.google.com', 'maps.google.com');
    }
    embed = '$embed&output=embed';
    final iframe = html.IFrameElement();
    iframe.src = embed;
    iframe.setAttribute('loading', 'lazy');
    iframe.style.border = '0';
    iframe.style.width = '100%';
    iframe.style.height = '100%';
    iframe.allowFullscreen = true;
    iframe.title = 'Map';
    return iframe;
  });
}
