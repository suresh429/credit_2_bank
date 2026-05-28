import 'package:flutter/material.dart';
import 'dart:async';
import 'package:get/get.dart';
import '../app/config/constants.dart';
import '../controllers/contact_controller.dart';
import '../widgets/primary_button.dart';
import '../widgets/icon_circle.dart';
import '../widgets/map_card.dart';
import 'package:url_launcher/url_launcher_string.dart';
import 'package:url_launcher/url_launcher.dart';

class HomePage extends GetView<ContactController> {
  const HomePage({super.key});

  @override
  ContactController get controller => Get.put(ContactController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title:  SizedBox(height:120,child: Image.asset('assets/web_logo.png')),
        actions: [
          TextButton(
            onPressed: _openWhatsApp,
            child: const Text('Talk to us'),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: PrimaryButton(
              label: 'Start Transfer',
              onPressed: () => _openTransferDialog(context),
            ),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 900;
          final padding = EdgeInsets.symmetric(horizontal: isWide ? 80 : 24, vertical: 48);
          return SingleChildScrollView(
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 60),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF0088CC),
                        Color(0xFF005F99),
                        Colors.black87,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(0),
                  ),
                  child: _HeroSection(
                    onGetStarted: () => _openTransferDialog(context),
                    onContact: _openWhatsApp,
                  ),
                ),
                Padding(
                  padding: padding,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 32),
                      _SectionTitle(title: 'Plans'),
                      const SizedBox(height: 16),
                      _PricingSection(onSelect: () => _openTransferDialog(context)),
                      const SizedBox(height: 48),
                      Divider(color: Theme.of(context).colorScheme.surfaceContainerHighest),
                      const SizedBox(height: 32),
                      _SectionTitle(title: 'Why Choose Us'),
                      const SizedBox(height: 16),
                      _FeaturesGrid(),
                      const SizedBox(height: 48),
                      Divider(color: Theme.of(context).colorScheme.surfaceContainerHighest),
                     const SizedBox(height: 32),
                      _SectionTitle(title: 'FAQ'),
                      const SizedBox(height: 16),
                      const _FaqSection(),
                      const SizedBox(height: 48),
                      Divider(color: Theme.of(context).colorScheme.surfaceContainerHighest),
                      const SizedBox(height: 32),
                      _SectionTitle(title: 'Address & Contact'),
                      const SizedBox(height: 16),
                      const _ContactSection(),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _openTransferDialog(BuildContext context) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Text('Start Your Transfer'),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: SingleChildScrollView(
            child: Form(
              key: controller.formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  _Field(label: 'Full Name', controller: controller.nameCtrl, validator: (v) => v == null || v.trim().isEmpty ? 'Enter your name' : null),
                  const SizedBox(height: 12),
                  _Field(
                    label: 'Phone Number',
                    controller: controller.phoneCtrl,
                    keyboardType: TextInputType.phone,
                    validator: (v) {
                      final digits = (v ?? '').replaceAll(RegExp(r'\\D'), '');
                      return digits.length >= 10 ? null : 'Enter a valid phone (10+ digits)';
                    },
                  ),
                  const SizedBox(height: 12),
                  _Field(
                    label: 'Email (optional)',
                    controller: controller.emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return null;
                      final ok = controller.isValidEmail(v.trim());
                      return ok ? null : 'Enter a valid email';
                    },
                  ),
                  const SizedBox(height: 12),
                  _Field(label: 'Amount (optional)', controller: controller.amountCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true)),
                  const SizedBox(height: 12),
                  _Field(label: 'Message', controller: controller.messageCtrl, maxLines: 3),
                ],
              ),
            ),
          ),
        ),
        actions: [
          OutlinedButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          Obx(() => PrimaryButton(
                label: controller.sending.value ? 'Sending...' : 'Send To WhatsApp',
                loading: controller.sending.value,
                onPressed: controller.canSubmit.value && !controller.sending.value ? () async {
                  await controller.submit();
                  Get.back();
                } : null,
              )),
        ],
      ),
      barrierDismissible: true,
    );
  }

  Future<void> _openWhatsApp() async {
    final phone = AppConfig.whatsappPhone;
    final deep = Uri.parse('whatsapp://send?phone=$phone');
    final web = 'https://wa.me/$phone';
    if (await canLaunchUrl(deep)) {
      await launchUrl(deep);
    } else {
      await launchUrlString(web, webOnlyWindowName: '_blank');
    }
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});
  @override
  Widget build(BuildContext context) {
    return Text(title, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700));
  }
}

class _HeroSection extends StatelessWidget {
  final VoidCallback onGetStarted;
  final VoidCallback onContact;

  const _HeroSection({
    required this.onGetStarted,
    required this.onContact,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final isWide = c.maxWidth >= 900;

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1000),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: isWide
                  ? Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // LEFT CONTENT (smaller)
                  Flexible(
                    flex: 4, // 🔽 smaller
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 320),
                        child: _leftContent(context),
                      ),
                    ),
                  ),

                  const Spacer(flex: 3), // ✅ flexible gap

                  // CARD STACK (larger)
                  Flexible(
                    flex: 8, // 🔼 larger
                    child: Align(
                      alignment: Alignment.topRight,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 620),
                        child: Padding(
                          padding: const EdgeInsets.only(top: 50.0),
                          child: _cardStack(),
                        ),
                      ),
                    ),
                  ),
                ],
              )
                : Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  _leftContent(context),
                  const SizedBox(height: 32),
                  Padding(
                    padding: const EdgeInsets.only(top: 50.0),
                    child: _cardStack(),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _leftContent(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Smart Financial Solutions for Everyone',
          style: Theme.of(context).textTheme.displaySmall?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Transfer from card to bank in minutes. Secure, transparent, and supported by our team.',
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(color: Colors.white70),
        ),
        const SizedBox(height: 24),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            PrimaryButton(
              label: 'Start Transfer',
              key: const Key('cta_start_transfer'),
              onPressed: onGetStarted,
            ),
            OutlinedButton(
              onPressed: onContact,
              style: ButtonStyle(
                foregroundColor:
                WidgetStateProperty.all(Colors.white),
                side: WidgetStateProperty.all(
                  const BorderSide(color: Colors.white, width: 1.5),
                ),
                shape: WidgetStateProperty.all(
                  RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
              ),
              child: const Text('Talk to us'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _cardStack() {
    return const _CarouselCards();
  }
}

class _CarouselCards extends StatefulWidget {
  const _CarouselCards();
  @override
  State<_CarouselCards> createState() => _CarouselCardsState();
}

  class _CarouselCardsState extends State<_CarouselCards> {
    late final PageController _controller;
    Timer? _timer;
    int _index = 0;

  @override
  void initState() {
    super.initState();
    _controller = PageController(viewportFraction: 0.88);
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      _index = (_index + 1) % 3;
      _controller.animateToPage(_index, duration: const Duration(milliseconds: 400), curve: Curves.easeInOut);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final builders = <Widget Function()>[
      () => Image.asset('assets/image3.png', fit: BoxFit.cover),
      () => Image.asset('assets/image1.jpg', fit: BoxFit.cover),
      () => Image.asset('assets/image2.jpg', fit: BoxFit.cover),
    ];

    return AspectRatio(
      aspectRatio: 4 / 3,
      child: Stack(
        children: [
          PageView.builder(
            controller: _controller,
            physics: const BouncingScrollPhysics(),
            itemCount: builders.length,
            onPageChanged: (i) => setState(() => _index = i),
            itemBuilder: (context, index) {
              return AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  final page = _controller.hasClients && _controller.page != null ? _controller.page! : _index.toDouble();
                  final delta = (index - page);
                  final scale = (1.0 - (delta.abs() * 0.08)).clamp(0.90, 1.0);
                  final dx = delta * 16.0;
                  return Transform.translate(
                    offset: Offset(dx, 0),
                    child: Transform.scale(
                      scale: scale,
                      child: _slide(builders[index]()),
                    ),
                  );
                },
              );
            },
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(builders.length, (i) {
                  final active = i == _index;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: active ? 10 : 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: active ? Theme.of(context).colorScheme.primary : Colors.white70,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _slide(Widget child) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: child,
      ),
    );
  }
}

class _FeaturesGrid extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final items = [
      {'icon': Icons.lock_outline, 'title': 'Secure', 'desc': 'Compliance-first, encrypted processing.'},
      {'icon': Icons.speed, 'title': 'Fast', 'desc': 'Near-instant settlement and status updates.'},
      {'icon': Icons.receipt_long, 'title': 'Transparent', 'desc': 'Clear fees and simple steps.'},
      {'icon': Icons.support_agent, 'title': 'Support', 'desc': 'Human help whenever you need it.'},
    ];
    return Wrap(
      spacing: 16,
      runSpacing: 16,
      children: items.map((e) => _FeatureCard(icon: e['icon'] as IconData, title: e['title'] as String, desc: e['desc'] as String)).toList(),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String desc;
  const _FeatureCard({required this.icon, required this.title, required this.desc});
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 260,
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 180),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconCircle(icon: icon),
                const SizedBox(height: 12),
                Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Text(desc),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PricingSection extends StatelessWidget {
  final VoidCallback onSelect;
  const _PricingSection({required this.onSelect});
  @override
  Widget build(BuildContext context) {
    final cards = [
      {'name': 'Starter', 'price': '₹25', 'desc': 'Pay-as-you-go transfers', 'primary': false},
      {'name': 'Business', 'price': '₹39', 'desc': 'Lower fees at scale', 'primary': true},
      {'name': 'Premium', 'price': '₹54', 'desc': 'Priority support & SLAs', 'primary': false},
    ];
    return Wrap(
      spacing: 16,
      runSpacing: 16,
      children: cards.map((c) => _PricingCard(name: c['name'] as String, price: c['price'] as String, desc: c['desc'] as String, highlight: c['primary'] as bool, onSelect: onSelect)).toList(),
    );
  }
}

class _PricingCard extends StatelessWidget {
  final String name;
  final String price;
  final String desc;
  final bool highlight;
  final VoidCallback onSelect;
  const _PricingCard({required this.name, required this.price, required this.desc, required this.highlight, required this.onSelect});
  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return SizedBox(
      width: 300,
      child: Card(
        elevation: highlight ? 1 : 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: highlight ? color : Colors.transparent)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(name, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text('$price per transfer', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(desc),
            const SizedBox(height: 16),
            PrimaryButton(label: 'Select', onPressed: onSelect),
          ]),
        ),
      ),
    );
  }
}

class _FaqSection extends StatelessWidget {
  const _FaqSection();
  @override
  Widget build(BuildContext context) {
    final items = [
      {'q': 'How fast is settlement?', 'a': 'Most transfers settle within minutes after confirmation.'},
      {'q': 'Are there hidden fees?', 'a': 'No hidden charges. All fees are shown upfront.'},
      {'q': 'Is support available?', 'a': 'Yes, WhatsApp and phone support are available during business hours.'},
    ];
    return Column(children: items.map((e) => ExpansionTile(title: Text(e['q'] as String), children: [Padding(padding: const EdgeInsets.all(12), child: Align(alignment: Alignment.centerLeft, child: Text(e['a'] as String)))] )).toList());
  }
}


class _ContactSection extends StatelessWidget {
  const _ContactSection();
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final isWide = c.maxWidth >= 900;
      final address = '${AppConfig.addressLine1},\n${AppConfig.addressLine2}';
      final mapHeight = isWide ? 250.0 : 250.0;

      final addressCard = Card(
        elevation: 0,
        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.04),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  const IconCircle(icon: Icons.location_on_outlined, size: 32),
                  Text(address),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  const IconCircle(icon: Icons.phone_outlined, size: 32),
                  Text(AppConfig.phoneDisplay),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  const IconCircle(icon: Icons.email_outlined, size: 32),
                  Text(AppConfig.email),
                ],
              ),
            ],
          ),
        ),
      );

      final mapCard = MapCard(query: address, height: mapHeight, tint: true);

      const spacing = 24.0;
      final pairWidth = isWide ? (c.maxWidth - spacing) / 2 : c.maxWidth;

      return isWide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: pairWidth, height: mapHeight, child: addressCard),
                const SizedBox(width: spacing),
                SizedBox(width: pairWidth, height: mapHeight, child: mapCard),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: pairWidth, height: mapHeight, child: addressCard),
                const SizedBox(height: 16),
                SizedBox(width: pairWidth, height: mapHeight, child: mapCard),
              ],
            );
    });
  }
}

class _Field extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final TextInputType? keyboardType;
  final int maxLines;
  final String? Function(String?)? validator;

  const _Field({
    required this.label,
    required this.controller,
    this.keyboardType,
    this.maxLines = 1,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      decoration: InputDecoration(labelText: label),
      validator: validator,
    );
  }
}
